import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/owner_columns.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import 'attachment_store.dart';

abstract interface class AttachmentRepository {
  Stream<List<Attachment>> watch(RecordRef owner);
  Future<void> add(RecordRef owner, String fileName, Stream<List<int>> bytes);
  Future<void> delete(Attachment attachment);

  /// The decrypted content.
  Future<Uint8List> read(Attachment attachment);

  /// Removes files whose records are gone.
  Future<void> cleanUp();
}

class DriftAttachmentRepository implements AttachmentRepository {
  DriftAttachmentRepository(this._db, this._store, this._now);

  static const maxBytes = 50 * 1024 * 1024;

  final AppDatabase _db;
  final AttachmentStore _store;
  final DateTime Function() _now;

  /// Files being added, which cleanup must not mistake for leftovers.
  final _adding = <String>{};

  @override
  Stream<List<Attachment>> watch(RecordRef owner) =>
      (_db.select(_db.attachments)
            ..where(owner.ownsAttachment)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  @override
  Future<void> add(
    RecordRef owner,
    String fileName,
    Stream<List<int>> bytes,
  ) async {
    final id = newId();
    final storedName = AttachmentStore.storedNameFor(id, fileName);
    _adding.add(storedName);
    try {
      final written = await _store.write(storedName, bytes, maxBytes: maxBytes);
      await _db
          .into(_db.attachments)
          .insert(
            owner.attachmentOwner().copyWith(
              id: Value(id),
              fileName: Value(fileName),
              storedName: Value(storedName),
              sizeBytes: Value(written.size),
              sha256: Value(written.sha256),
              createdAt: Value(_now()),
            ),
          );
    } on FileSystemException catch (error) {
      throw AppException(
        error.message == 'File is too large'
            ? 'Files can be up to 50 MB.'
            : 'The file could not be saved. Check that the phone has free '
                  'space.',
      );
    } finally {
      _adding.remove(storedName);
    }
  }

  @override
  Future<void> delete(Attachment attachment) async {
    await _db.delete(_db.attachments).delete(attachment);
    await cleanUp();
  }

  @override
  Future<Uint8List> read(Attachment attachment) =>
      _store.read(attachment.storedName);

  @override
  Future<void> cleanUp() async {
    final rows = await _db.select(_db.attachments).get();
    await _store.deleteAllExcept({
      for (final row in rows) row.storedName,
      ..._adding,
    });
  }
}

final attachmentRepositoryProvider = Provider<AttachmentRepository>(
  (ref) => DriftAttachmentRepository(
    ref.watch(databaseProvider),
    ref.watch(attachmentStoreProvider),
    ref.watch(clockProvider),
  ),
);

final attachmentsProvider = StreamProvider.autoDispose
    .family<List<Attachment>, RecordRef>(
      (ref, owner) => ref.watch(attachmentRepositoryProvider).watch(owner),
    );
