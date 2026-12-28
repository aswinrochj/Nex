import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../utilities/clock.dart';

enum AuthResult {
  success,

  /// Cancelled, or not recognised.
  failed,

  /// The phone has no PIN, pattern, password or fingerprint to ask for.
  noScreenLock,
}

/// Lets Android check who is holding the phone.
abstract interface class Authenticator {
  Future<AuthResult> authenticate(String reason);

  /// Keeps the contents of the app out of the list of recent apps.
  Future<void> hideInRecents({required bool hide});
}

class DeviceAuthenticator implements Authenticator {
  static const _window = MethodChannel('app.productivity/window');
  final _auth = LocalAuthentication();

  @override
  Future<AuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.noScreenLock;
      return await _auth.authenticate(
            localizedReason: reason,
            persistAcrossBackgrounding: true,
          )
          ? AuthResult.success
          : AuthResult.failed;
    } on LocalAuthException catch (error) {
      return error.code == LocalAuthExceptionCode.noCredentialsSet
          ? AuthResult.noScreenLock
          : AuthResult.failed;
    } on PlatformException {
      return AuthResult.failed;
    }
  }

  @override
  Future<void> hideInRecents({required bool hide}) =>
      _window.invokeMethod<void>('hideInRecents', hide);
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => DeviceAuthenticator(),
);

/// Remembers whether the lock is on. Not a setting in the database, because
/// restoring a backup must not turn it on or off.
class AppLockFile {
  const AppLockFile(this.file);

  final File file;

  bool get isOn => file.existsSync();

  Future<void> set({required bool on}) async {
    if (on) {
      await file.writeAsString('on', flush: true);
    } else if (file.existsSync()) {
      await file.delete();
    }
  }
}

/// Overridden in `main` with a file in app-private storage.
final appLockFileProvider = Provider<AppLockFile>(
  (ref) => throw StateError('appLockFileProvider must be overridden'),
);

@immutable
class AppLockState {
  const AppLockState({required this.isOn, required this.isLocked});

  final bool isOn;
  final bool isLocked;
}

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

class AppLock extends Notifier<AppLockState> {
  /// How long the user can be in another app without having to unlock again.
  static const grace = Duration(minutes: 1);

  DateTime? _leftAt;
  var _asking = false;

  @override
  AppLockState build() {
    final lifecycle = AppLifecycleListener(
      onHide: () => _leftAt = ref.read(clockProvider)(),
      onShow: _lockIfAway,
    );
    ref.onDispose(lifecycle.dispose);
    final isOn = ref.watch(appLockFileProvider).isOn;
    if (isOn) unawaited(_hideInRecents(hide: true));
    return AppLockState(isOn: isOn, isLocked: isOn);
  }

  void _lockIfAway() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (!state.isOn || leftAt == null) return;
    final away = ref.read(clockProvider)().difference(leftAt);
    // Negative if someone set the clock back.
    if (away >= grace || away.isNegative) {
      state = const AppLockState(isOn: true, isLocked: true);
    }
  }

  /// Turns the lock on or off, after the user proved who they are.
  Future<AuthResult> setOn({required bool on}) async {
    final result = await _ask(
      on ? 'Confirm to turn on the app lock' : 'Confirm to turn it off',
    );
    if (result == AuthResult.success) await _set(on: on);
    return result;
  }

  Future<void> _set({required bool on}) async {
    await ref.read(appLockFileProvider).set(on: on);
    state = AppLockState(isOn: on, isLocked: false);
    await _hideInRecents(hide: on);
  }

  Future<AuthResult> unlock() async {
    final result = await _ask('Unlock to see your records');
    switch (result) {
      case AuthResult.success:
        state = const AppLockState(isOn: true, isLocked: false);
      case AuthResult.noScreenLock:
        // Removing the phone's screen lock took its PIN, so this is the
        // owner, who would otherwise never get in again.
        await _set(on: false);
      case AuthResult.failed:
    }
    return result;
  }

  Future<AuthResult> _ask(String reason) async {
    if (_asking) return AuthResult.failed;
    _asking = true;
    try {
      return await ref.read(authenticatorProvider).authenticate(reason);
    } finally {
      _asking = false;
    }
  }

  Future<void> _hideInRecents({required bool hide}) async {
    try {
      await ref.read(authenticatorProvider).hideInRecents(hide: hide);
    } on Object {
      // Only an extra: the lock itself still works.
    }
  }
}
