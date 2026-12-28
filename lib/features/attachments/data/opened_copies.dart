import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/backup/backup_service.dart';
import '../../../core/database/app_database.dart';
import 'attachment_repository.dart';

/// Decrypted copies of attachments, for other apps to show. They exist only
/// while the user looks at them.
class OpenedCopies {
  OpenedCopies(this._attachments, Directory temporary)
    : directory = Directory(p.join(temporary.path, 'opened'));

  final AttachmentRepository _attachments;
  final Directory directory;

  Future<File> create(Attachment attachment) async {
    await clear();
    final data = await _attachments.read(attachment);
    await directory.create(recursive: true);
    // The stored name was checked, unlike the name that the user sees.
    final copy = File(p.join(directory.path, attachment.storedName));
    return copy.writeAsBytes(data, flush: true);
  }

  Future<void> clear() async {
    if (directory.existsSync()) await directory.delete(recursive: true);
  }
}

final openedCopiesProvider = Provider<OpenedCopies>(
  (ref) => OpenedCopies(
    ref.watch(attachmentRepositoryProvider),
    ref.watch(backupLocationsProvider).temporary,
  ),
);
