import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../domain/deadline_enums.dart';

abstract interface class DeadlineRepository {
  Stream<List<Deadline>> watchAll();
  Stream<Deadline?> watch(String id);
  Future<Deadline?> find(String id);
  Future<void> save(
    Deadline deadline, {
    required List<ReminderSpec> reminders,
    required String notes,
  });
  Future<void> setStatus(String id, DeadlineStatus status);
  Future<void> delete(String id);
}

class DriftDeadlineRepository implements DeadlineRepository {
  DriftDeadlineRepository(this._db, this._notes, this._reminders, this._now);

  final AppDatabase _db;
  final NoteRepository _notes;
  final ReminderRepository _reminders;
  final DateTime Function() _now;

  @override
  Stream<List<Deadline>> watchAll() => _db.select(_db.deadlines).watch();

  @override
  Future<Deadline?> find(String id) => (_db.select(
    _db.deadlines,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Stream<Deadline?> watch(String id) => (_db.select(
    _db.deadlines,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  @override
  Future<void> save(
    Deadline deadline, {
    required List<ReminderSpec> reminders,
    required String notes,
  }) => _db.transaction(() async {
    final completedAt = deadline.status == DeadlineStatus.completed
        ? deadline.completedAt ?? _now()
        : null;
    await _db.upsert(
      _db.deadlines,
      deadline.copyWith(completedAt: Value(completedAt), updatedAt: _now()),
    );
    final ref = RecordRef(RecordType.deadline, deadline.id);
    await _reminders.replace(ref, reminders);
    await _notes.writeSingle(ref, notes);
  });

  @override
  Future<void> setStatus(String id, DeadlineStatus status) =>
      (_db.update(_db.deadlines)..where((t) => t.id.equals(id))).write(
        DeadlinesCompanion(
          status: Value(status),
          completedAt: Value(
            status == DeadlineStatus.completed ? _now() : null,
          ),
          updatedAt: Value(_now()),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.deadlines)..where((t) => t.id.equals(id))).go();
}

final deadlineRepositoryProvider = Provider<DeadlineRepository>(
  (ref) => DriftDeadlineRepository(
    ref.watch(databaseProvider),
    ref.watch(noteRepositoryProvider),
    ref.watch(reminderRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final deadlinesProvider = StreamProvider.autoDispose<List<Deadline>>(
  (ref) => ref.watch(deadlineRepositoryProvider).watchAll(),
);

final deadlineProvider = StreamProvider.autoDispose.family<Deadline?, String>(
  (ref, id) => ref.watch(deadlineRepositoryProvider).watch(id),
);
