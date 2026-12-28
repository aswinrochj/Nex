import 'package:flutter/services.dart';

/// Holds the one key that everything on the phone is encrypted with.
abstract interface class KeyVault {
  /// Null if there is no key yet. Throws if there is one that cannot be read,
  /// which must never be answered by making a new one.
  Future<Uint8List?> read();

  /// Makes and stores a new key.
  Future<Uint8List> create();

  /// Destroys the key, and with it everything it protects.
  Future<void> forget();
}

/// The key lies in a file that only Android's Keystore can open. See
/// KeyVault.kt.
class AndroidKeyVault implements KeyVault {
  const AndroidKeyVault();

  static const _channel = MethodChannel('app.productivity/keys');

  @override
  Future<Uint8List?> read() => _channel.invokeMethod<Uint8List>('read');

  @override
  Future<Uint8List> create() async =>
      (await _channel.invokeMethod<Uint8List>('create'))!;

  @override
  Future<void> forget() => _channel.invokeMethod<void>('forget');
}
