import 'package:flutter/material.dart';

import '../../app/constants/layout.dart';
import '../errors/app_exception.dart';
import 'confirm_dialog.dart';
import 'page_body.dart';

/// A full-screen form with a Save button. It validates before saving, reports
/// failures, and asks before unsaved changes are thrown away.
class FormScaffold extends StatefulWidget {
  const FormScaffold({
    required this.title,
    required this.onSave,
    required this.children,
    this.onDelete,
    super.key,
  });

  final String title;

  /// Called with a valid form. The screen closes when it completes.
  final Future<void> Function() onSave;

  /// Shows a delete button. It should ask for confirmation, and return whether
  /// the record was deleted.
  final Future<bool> Function()? onDelete;
  final List<Widget> children;

  @override
  State<FormScaffold> createState() => _FormScaffoldState();
}

class _FormScaffoldState extends State<FormScaffold> {
  final _formKey = GlobalKey<FormState>();
  var _changed = false;
  var _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      showMessage(context, 'Check the highlighted fields.');
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave();
      _close();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(
        context,
        error is AppException
            ? error.message
            : 'This could not be saved. Your entries are still here.',
      );
    }
  }

  Future<void> _delete() async {
    if (await widget.onDelete!()) _close();
  }

  void _close() {
    if (!mounted) return;
    // Rebuild first, so that PopScope lets the screen close.
    setState(() => _changed = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _confirmDiscard() async {
    final discard = await confirm(
      context,
      title: 'Discard changes?',
      message: 'What you entered has not been saved.',
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard) _close();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            if (widget.onDelete != null)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: _saving ? null : _delete,
              ),
            Padding(
              padding: const EdgeInsets.only(right: Insets.md),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          onChanged: () {
            if (!_changed) setState(() => _changed = true);
          },
          child: PageBody(
            // Forms are short. Keeping every field alive means validation
            // also covers the ones that are scrolled away.
            keepAlive: true,
            children: [
              for (final child in widget.children)
                Padding(
                  padding: const EdgeInsets.only(top: Insets.md),
                  child: child,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
