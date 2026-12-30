import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../app/constants/layout.dart';
import '../../../core/backup/automatic_backup.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/utilities/picked_files.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import 'password_dialogs.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// What is running, or null.
  String? _busy;

  /// Runs one task at a time, and reports its result or failure.
  Future<void> _run(String label, Future<String?> Function() task) async {
    if (_busy != null) return;
    setState(() => _busy = label);
    String? message;
    try {
      message = await task();
    } on AppException catch (error) {
      message = error.message;
    } on Object {
      message = '$label failed. Your data was not changed.';
    }
    await ref.read(automaticBackupProvider.notifier).refresh();
    if (!mounted) return;
    setState(() => _busy = null);
    if (message != null) showMessage(context, message);
  }

  BackupService get _service => ref.read(backupServiceProvider);

  static String _missing(int count) => count == 0
      ? ''
      : ' ${plural(count, 'attachment')} could not be included, because '
            'the file is missing from the phone.';

  Future<String?> _saveCopy(File file, String mimeType, String done) async {
    try {
      final saved = await FilePicker.saveFileFromStream(
        fileName: p.basename(file.path),
        mimeType: mimeType,
        data: file.openRead().map(Uint8List.fromList),
      );
      if (saved == null) return null;
      await _service.recordExport();
      return done;
    } finally {
      if (file.existsSync()) await file.delete();
    }
  }

  Future<String?> _export() async {
    final password = await askForNewPassword(context);
    if (password == null) return null;
    final export = await _service.exportArchive(password: password);
    return _saveCopy(
      export.file,
      'application/zip',
      'Backup saved.${_missing(export.missingAttachments)}',
    );
  }

  Future<String?> _exportRecords() async {
    final agreed = await confirm(
      context,
      title: 'Export without protection?',
      message:
          'This file has no password, so anyone who gets it can read your '
          'records. Attachments are not in it. Use it to move records to '
          'another program, and a complete backup for everything else.',
      confirmLabel: 'Export anyway',
    );
    if (!agreed) return null;
    return _saveCopy(
      await _service.exportJson(),
      'application/json',
      'Records saved, readable by anyone. Attachments are not in this file.',
    );
  }

  Future<String?> _share() async {
    // The receiving app may still be reading the file when this returns, so
    // it stays in the cache until the app starts again.
    final password = await askForNewPassword(context);
    if (password == null) return null;
    final export = await _service.exportArchive(password: password);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(export.file.path, mimeType: 'application/zip')],
      ),
    );
    if (result.status != ShareResultStatus.success) return null;
    await _service.recordExport();
    // Android reports which app was chosen, not whether the file arrived.
    return 'Backup passed to the other app. Check that it arrived there.'
        '${_missing(export.missingAttachments)}';
  }

  Future<String?> _import() async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    final copy = File(
      p.join(ref.read(backupLocationsProvider).temporary.path, 'import'),
    );
    try {
      await copy.parent.create(recursive: true);
      await copy.openWrite().addStream(picked.readAsByteStream());
      return await _restoreFrom(copy.path);
    } finally {
      if (copy.existsSync()) await copy.delete();
      await forgetPickedFiles();
    }
  }

  Future<String?> _restoreAutomatic() async {
    final safety = _service.safetyCopy;
    final files = [...await _service.automaticCopies(), ?safety];
    if (files.isEmpty) return 'There are no automatic backups yet.';
    if (!mounted) return null;
    final file = await chooseFrom(
      context,
      title: 'Restore from',
      values: files,
      labelOf: (file) {
        final when = formatTimestamp(file.lastModifiedSync());
        return file.path == safety?.path ? 'Before last restore, $when' : when;
      },
    );
    return file == null ? null : _restoreFrom(file.path);
  }

  /// Checks the file, asking for its password until it fits. Null if the
  /// user gives up.
  Future<RestoreCandidate?> _open(String path) async {
    String? password;
    while (true) {
      try {
        return await _service.inspect(path, password: password);
      } on BackupPasswordNeeded catch (needed) {
        if (!mounted) return null;
        password = await askForBackupPassword(context, wasWrong: needed.wrong);
        if (password == null) return null;
      }
    }
  }

  Future<String?> _restoreFrom(String path) async {
    final candidate = await _open(path);
    if (candidate == null || !mounted) return null;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) => _RestorePreview(candidate),
    );
    if (agreed != true) return null;
    await _service.restore(candidate);
    final count = candidate.data.count;
    final records =
        count('opportunities') +
        count('interviews') +
        count('events') +
        count('deadlines') +
        count('moneyEntries');
    return 'Restored ${plural(records, 'record')}. Reminders are being set '
        'again.';
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(automaticBackupProvider);
    final busy = _busy != null;

    Widget action(
      IconData icon,
      String title,
      String subtitle,
      String label,
      Future<String?> Function() task,
    ) => ListTile(
      enabled: !busy,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () => _run(label, task),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup and restore'),
        bottom: busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(semanticsLabel: 'Working'),
              )
            : null,
      ),
      body: PageBody(
        children: [
          const SectionHeader('Your backups'),
          const Text(
            'Export a backup and keep it somewhere else, such as a computer '
            'or cloud drive. Only an exported backup survives losing the '
            'phone or uninstalling the app. You can import it here again, on '
            'this phone or a new one, with the password you chose.',
          ),
          const SizedBox(height: Insets.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    status.lastExport == null
                        ? Icons.warning_amber
                        : Icons.check_circle_outline,
                  ),
                  title: const Text('Last export'),
                  subtitle: Text(
                    status.lastExport == null
                        ? 'Never'
                        : formatTimestamp(status.lastExport!),
                  ),
                ),
                const Divider(),
                action(
                  Icons.save_alt,
                  'Export complete backup',
                  'All records and attachments, encrypted with a password '
                      'you choose',
                  'Export',
                  _export,
                ),
                const Divider(),
                action(
                  Icons.share_outlined,
                  'Share complete backup',
                  'Send the encrypted file with another app',
                  'Sharing',
                  _share,
                ),
                const Divider(),
                action(
                  Icons.data_object,
                  'Export records only',
                  'A readable JSON file, without attachments or password',
                  'Export',
                  _exportRecords,
                ),
                const Divider(),
                action(
                  Icons.restore,
                  'Import a backup',
                  'You see what is in it before anything changes',
                  'Import',
                  _import,
                ),
              ],
            ),
          ),
          const SectionHeader('Automatic backups'),
          const Text(
            'The app also keeps its ${BackupService.keep} most recent copies '
            'on this phone, to undo mistakes. They are encrypted, and only '
            'this phone can open them. They are deleted with the app.',
          ),
          const SizedBox(height: Insets.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    status.error == null
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                  ),
                  title: const Text('Last automatic backup'),
                  subtitle: Text(
                    [
                      ?status.error,
                      if (status.lastSuccess != null)
                        formatTimestamp(status.lastSuccess!)
                      else
                        'None yet',
                    ].join('\n'),
                  ),
                ),
                const Divider(),
                action(
                  Icons.refresh,
                  'Back up now',
                  'Changes are also saved after a few seconds',
                  'Backup',
                  () async {
                    await ref.read(automaticBackupProvider.notifier).run();
                    return ref.read(automaticBackupProvider).error ??
                        'Backed up on this phone.';
                  },
                ),
                const Divider(),
                action(
                  Icons.history,
                  'Restore an automatic backup',
                  'Go back to an earlier state',
                  'Restore',
                  _restoreAutomatic,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RestorePreview extends StatelessWidget {
  const _RestorePreview(this.candidate);

  final RestoreCandidate candidate;

  static const _shown = {
    'opportunities': 'Opportunities',
    'milestones': 'Milestones',
    'interviews': 'Interviews',
    'interviewRounds': 'Interview rounds',
    'events': 'Events',
    'deadlines': 'Deadlines',
    'notes': 'Notes',
    'moneyEntries': 'Money entries',
  };

  @override
  Widget build(BuildContext context) {
    final data = candidate.data;
    return AlertDialog(
      title: const Text('Restore this backup?'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Made on ${formatTimestamp(data.exportedAt)}'),
            const SizedBox(height: Insets.md),
            for (final MapEntry(key: table, value: label) in _shown.entries)
              Text('$label: ${data.count(table)}'),
            Text(
              data.hasAttachments
                  ? 'Attachments: ${data.count('attachments')}'
                  : 'Attachments: not in this file',
            ),
            if (candidate.missingAttachments > 0)
              Text(
                '${plural(candidate.missingAttachments, 'attachment')} can no '
                'longer be recovered.',
              ),
            const SizedBox(height: Insets.md),
            const Text(
              'Everything now in the app will be replaced. A copy of it is '
              'kept under "Restore an automatic backup", in case you change '
              'your mind.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Replace and restore'),
        ),
      ],
    );
  }
}
