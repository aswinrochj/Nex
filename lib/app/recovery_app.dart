import 'package:flutter/material.dart';

import '../core/widgets/confirm_dialog.dart';
import '../core/widgets/form_scaffold.dart';
import 'constants/layout.dart';
import 'theme/app_theme.dart';

/// Shown instead of the app if it cannot start. Never deletes anything unless
/// the user asks for it twice.
class RecoveryApp extends StatelessWidget {
  const RecoveryApp({
    required this.isLocked,
    required this.onRetry,
    required this.onStartOver,
    super.key,
  });

  /// Whether the records are there, but cannot be decrypted.
  final bool isLocked;
  final Future<void> Function() onRetry;
  final Future<void> Function() onStartOver;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: _RecoveryScreen(this),
  );
}

class _RecoveryScreen extends StatefulWidget {
  const _RecoveryScreen(this.app);

  final RecoveryApp app;

  @override
  State<_RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<_RecoveryScreen> {
  var _busy = false;

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
    } on Object {
      if (mounted) showMessage(context, 'That did not work. Try again.');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _startOver() async {
    final proceed = await confirm(
      context,
      title: 'Delete the locked data?',
      message:
          'The records, attachments and automatic backups on this phone will '
          'be deleted. Afterwards you can import a backup that you exported.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!proceed || !mounted) return;
    final certain = await confirm(
      context,
      title: 'Are you sure?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete and start over',
      destructive: true,
    );
    if (certain) await _run(widget.app.onStartOver);
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.app.isLocked;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_reset, size: 48),
                const SizedBox(height: Insets.md),
                Text(
                  locked
                      ? 'Your data cannot be unlocked'
                      : 'The app could not start',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Insets.md),
                Text(
                  locked
                      ? 'Your records are still on this phone, but Android did '
                            'not hand over the key to them. Restart the phone '
                            'and try again first.'
                      : 'Nothing was deleted. Check that the phone has free '
                            'space, then try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Insets.lg),
                FilledButton(
                  onPressed: _busy ? null : () => _run(widget.app.onRetry),
                  child: const Text('Try again'),
                ),
                if (locked) ...[
                  const SizedBox(height: Insets.sm),
                  TextButton(
                    onPressed: _busy ? null : _startOver,
                    child: const Text('Start over'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
