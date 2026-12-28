import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../domain/recurrence_rule.dart';

extension EventRule on Event {
  RecurrenceRule get rule => RecurrenceRule(
    start: date,
    recurrence: recurrence,
    interval: recurrenceInterval,
    weekdays: recurrenceWeekdays,
    until: recurrenceUntil,
    leapDayRule: leapDayRule,
  );
}

abstract interface class EventRepository {
  Stream<List<Event>> watchAll();
  Stream<Event?> watch(String id);
  Future<Event?> find(String id);
  Future<void> save(
    Event event, {
    required List<ReminderSpec> reminders,
    required String notes,
  });
  Future<void> delete(String id);
}

class DriftEventRepository implements EventRepository {
  DriftEventRepository(this._db, this._notes, this._reminders, this._now);

  final AppDatabase _db;
  final NoteRepository _notes;
  final ReminderRepository _reminders;
  final DateTime Function() _now;

  @override
  Stream<List<Event>> watchAll() => _db.select(_db.events).watch();

  @override
  Future<Event?> find(String id) =>
      (_db.select(_db.events)..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Stream<Event?> watch(String id) => (_db.select(
    _db.events,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  @override
  Future<void> save(
    Event event, {
    required List<ReminderSpec> reminders,
    required String notes,
  }) => _db.transaction(() async {
    await _db.upsert(_db.events, event.copyWith(updatedAt: _now()));
    final ref = RecordRef(RecordType.event, event.id);
    await _reminders.replace(ref, reminders);
    await _notes.writeSingle(ref, notes);
  });

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.events)..where((t) => t.id.equals(id))).go();
}

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => DriftEventRepository(
    ref.watch(databaseProvider),
    ref.watch(noteRepositoryProvider),
    ref.watch(reminderRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final eventsProvider = StreamProvider.autoDispose<List<Event>>(
  (ref) => ref.watch(eventRepositoryProvider).watchAll(),
);

final eventProvider = StreamProvider.autoDispose.family<Event?, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).watch(id),
);
