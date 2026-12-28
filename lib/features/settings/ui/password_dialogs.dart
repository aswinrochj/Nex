import 'package:flutter/material.dart';

import '../../../app/constants/layout.dart';
import '../../../core/security/password_key.dart';

/// Asks twice for a password to protect a new backup with. Null if cancelled.
Future<String?> askForNewPassword(BuildContext context) => showDialog<String>(
  context: context,
  builder: (_) => const _PasswordDialog(isNew: true),
);

/// Asks for the password of an existing backup. Null if cancelled.
Future<String?> askForBackupPassword(
  BuildContext context, {
  required bool wasWrong,
}) => showDialog<String>(
  context: context,
  builder: (_) => _PasswordDialog(isNew: false, wasWrong: wasWrong),
);

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.isNew, this.wasWrong = false});

  final bool isNew;
  final bool wasWrong;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _again = TextEditingController();
  var _visible = false;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) Navigator.pop(context, _password.text);
  }

  String? _check(String? text) {
    if (!widget.isNew) {
      return text!.isEmpty ? 'Enter the password' : null;
    }
    return text!.length < PasswordKey.minLength
        ? 'Use at least ${PasswordKey.minLength} characters'
        : null;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required String? Function(String?) validator,
    required bool isLast,
    bool isFirst = false,
  }) => TextFormField(
    controller: controller,
    autofocus: isFirst,
    obscureText: !_visible,
    // Keeps the password out of the keyboard's dictionary.
    autocorrect: false,
    enableSuggestions: false,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
    decoration: InputDecoration(
      labelText: label,
      errorMaxLines: 2,
      suffixIcon: isFirst
          ? IconButton(
              tooltip: _visible ? 'Hide password' : 'Show password',
              icon: Icon(
                _visible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _visible = !_visible),
            )
          : null,
    ),
    validator: validator,
    onFieldSubmitted: isLast ? (_) => _submit() : null,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.isNew ? 'Protect this backup' : 'Backup password'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isNew)
                const Text(
                  'Nobody can open the backup without this password. If you '
                  'forget it, the backup is lost: it cannot be reset. Write '
                  'it down somewhere safe.',
                )
              else if (widget.wasWrong)
                Text(
                  'That password does not fit this backup. Try again.',
                  style: TextStyle(color: scheme.error),
                )
              else
                const Text(
                  'Enter the password you chose when you exported it.',
                ),
              const SizedBox(height: Insets.md),
              _field(
                _password,
                'Password',
                validator: _check,
                isFirst: true,
                isLast: !widget.isNew,
              ),
              if (widget.isNew) ...[
                const SizedBox(height: Insets.md),
                _field(
                  _again,
                  'Password again',
                  validator: (text) => text == _password.text
                      ? null
                      : 'The passwords are different',
                  isLast: true,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isNew ? 'Protect' : 'Open'),
        ),
      ],
    );
  }
}
