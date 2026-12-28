import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/owner_columns.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';

abstract interface class NoteRepository {
  Stream<List<Note>> watch(RecordRef owner);
  Future<void> add(RecordRef owner, String body);
  Future<void> update(String id, String body);
  Future<void> delete(String id);

  /// For records with a single notes field: its text, or an empty string.
  Future<String> readSingle(RecordRef owner);
  Future<void> writeSingle(RecordRef owner, String body);
}

class DriftNoteRepository implements NoteRepository {
  DriftNoteRepository(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  SimpleSelectStatement<$NotesTable, Note> _of(RecordRef owner) =>
      _db.select(_db.notes)
        ..where(owner.ownsNote)
        ..orderBy([
          (t) => OrderingTerm.desc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]);

  @override
  Stream<List<Note>> watch(RecordRef owner) => _of(owner).watch();

  @override
  Future<void> add(RecordRef owner, String body) => _db
      .into(_db.notes)
      .insert(
        owner.noteOwner().copyWith(
          id: Value(newId()),
          body: Value(body.trim()),
          createdAt: Value(_now()),
          updatedAt: Value(_now()),
        ),
      );

  @override
  Future<void> update(String id, String body) =>
      (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
        NotesCompanion(body: Value(body.trim()), updatedAt: Value(_now())),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.notes)..where((t) => t.id.equals(id))).go();

  @override
  Future<String> readSingle(RecordRef owner) async =>
      (await (_of(owner)..limit(1)).getSingleOrNull())?.body ?? '';

  @override
  Future<void> writeSingle(RecordRef owner, String body) =>
      _db.transaction(() async {
        final existing = await (_of(owner)..limit(1)).getSingleOrNull();
        if (existing == null) {
          if (body.trim().isNotEmpty) await add(owner, body);
        } else if (body.trim().isEmpty) {
          await delete(existing.id);
        } else if (existing.body != body.trim()) {
          await update(existing.id, body);
        }
      });
}

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => DriftNoteRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final notesProvider = StreamProvider.autoDispose.family<List<Note>, RecordRef>(
  (ref, owner) => ref.watch(noteRepositoryProvider).watch(owner),
);
