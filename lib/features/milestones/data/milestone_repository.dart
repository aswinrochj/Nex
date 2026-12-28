import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../domain/milestone_enums.dart';

abstract interface class MilestoneRepository {
  Future<Milestone?> find(String id);
  Future<void> save(
    Milestone milestone, {
    required List<ReminderSpec> reminders,
    required String notes,
  });
  Future<void> setState(String id, MilestoneState state);
  Future<void> delete(String id);
}

class DriftMilestoneRepository implements MilestoneRepository {
  DriftMilestoneRepository(this._db, this._notes, this._reminders, this._now);

  final AppDatabase _db;
  final NoteRepository _notes;
  final ReminderRepository _reminders;
  final DateTime Function() _now;

  @override
  Future<Milestone?> find(String id) => (_db.select(
    _db.milestones,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Future<void> save(
    Milestone milestone, {
    required List<ReminderSpec> reminders,
    required String notes,
  }) => _db.transaction(() async {
    await _db.upsert(_db.milestones, milestone.copyWith(updatedAt: _now()));
    final ref = RecordRef(RecordType.milestone, milestone.id);
    await _reminders.replace(ref, reminders);
    await _notes.writeSingle(ref, notes);
  });

  @override
  Future<void> setState(String id, MilestoneState state) =>
      (_db.update(_db.milestones)..where((t) => t.id.equals(id))).write(
        MilestonesCompanion(
          state: Value(state),
          completedAt: Value(state == MilestoneState.completed ? _now() : null),
          updatedAt: Value(_now()),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.milestones)..where((t) => t.id.equals(id))).go();
}

final milestoneRepositoryProvider = Provider<MilestoneRepository>(
  (ref) => DriftMilestoneRepository(
    ref.watch(databaseProvider),
    ref.watch(noteRepositoryProvider),
    ref.watch(reminderRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
