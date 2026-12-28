import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/app_lock.dart';
import '../../../core/widgets/form_scaffold.dart';

class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  Future<void> _set(BuildContext context, WidgetRef ref, bool on) async {
    AuthResult result;
    try {
      result = await ref.read(appLockProvider.notifier).setOn(on: on);
    } on Object {
      result = AuthResult.failed;
    }
    if (!context.mounted || result == AuthResult.success) return;
    showMessage(
      context,
      result == AuthResult.noScreenLock
          ? 'Set a screen lock in the phone\'s settings first.'
          : 'Not confirmed, so nothing was changed.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    secondary: const Icon(Icons.fingerprint),
    title: const Text('App lock'),
    subtitle: const Text(
      'Ask for your fingerprint, face or screen lock to open the app, and '
      'hide it in the list of recent apps',
    ),
    value: ref.watch(appLockProvider.select((lock) => lock.isOn)),
    onChanged: (on) => _set(context, ref, on),
  );
}
