import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/utilities/picked_files.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../data/attachment_repository.dart';
import '../data/opened_copies.dart';

class AttachmentsSection extends ConsumerStatefulWidget {
  const AttachmentsSection({required this.owner, super.key});

  final RecordRef owner;

  @override
  ConsumerState<AttachmentsSection> createState() => _AttachmentsSectionState();
}

class _AttachmentsSectionState extends ConsumerState<AttachmentsSection> {
  var _adding = false;
  String? _opening;

  /// Waits for the user to come back from the app that shows a file.
  AppLifecycleListener? _viewing;

  @override
  void dispose() {
    _viewing?.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    setState(() => _adding = true);
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return;
      await ref
          .read(attachmentRepositoryProvider)
          .add(widget.owner, file.name, file.readAsByteStream());
    } on Object catch (error) {
      if (mounted) {
        showMessage(
          context,
          error is AppException
              ? error.message
              : 'The file could not be added.',
        );
      }
    } finally {
      unawaited(forgetPickedFiles());
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _open(Attachment attachment) async {
    if (_opening != null) return;
    setState(() => _opening = attachment.id);
    final copies = ref.read(openedCopiesProvider);
    String? message;
    try {
      final copy = await copies.create(attachment);
      final result = await OpenFilex.open(copy.path);
      if (result.type == ResultType.done && mounted) {
        _viewing?.dispose();
        _viewing = AppLifecycleListener(
          onResume: () => unawaited(copies.clear()),
        );
      } else {
        await copies.clear();
        message = result.type == ResultType.noAppToOpen
            ? 'No app on this phone can open this file.'
            : 'The file could not be opened.';
      }
    } on PathNotFoundException {
      message = 'This file is missing from the phone.';
    } on Object {
      message = 'The file could not be opened.';
    }
    if (!mounted) return;
    setState(() => _opening = null);
    if (message != null) showMessage(context, message);
  }

  Future<void> _delete(Attachment attachment) async {
    final delete = await confirm(
      context,
      title: 'Delete attachment?',
      message: '"${attachment.fileName}" will be removed from the app.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (delete) {
      await ref.read(attachmentRepositoryProvider).delete(attachment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final attachments =
        ref.watch(attachmentsProvider(widget.owner)).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Attachments'),
        Card(
          child: Column(
            children: [
              for (final attachment in attachments) ...[
                ListTile(
                  leading: const Icon(Icons.insert_drive_file_outlined),
                  title: Text(attachment.fileName),
                  subtitle: Text(
                    _opening == attachment.id
                        ? 'Opening…'
                        : formatBytes(attachment.sizeBytes),
                  ),
                  onTap: () => _open(attachment),
                  trailing: IconButton(
                    tooltip: 'Delete ${attachment.fileName}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(attachment),
                  ),
                ),
                const Divider(),
              ],
              ListTile(
                enabled: !_adding,
                leading: const Icon(Icons.attach_file),
                title: Text(_adding ? 'Adding…' : 'Add file'),
                onTap: _add,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
