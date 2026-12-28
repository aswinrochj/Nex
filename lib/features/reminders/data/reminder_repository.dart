import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/owner_columns.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/ids.dart';
import '../domain/reminder_spec.dart';

abstract interface class ReminderRepository {
  Future<List<ReminderSpec>> read(RecordRef owner);

  /// Makes [owner] have exactly [specs]. Unchanged reminders keep their id, so
  /// their scheduled notifications are left alone.
  Future<void> replace(RecordRef owner, Iterable<ReminderSpec> specs);

  /// Adds [spec], unless [owner] already has the same reminder.
  Future<void> add(RecordRef owner, ReminderSpec spec);
  Future<void> delete(String id);
}

extension ReminderSpecOf on Reminder {
  ReminderSpec get spec => switch (kind) {
    ReminderKind.daysBefore => ReminderSpec.daysBefore(amount!, time!),
    ReminderKind.minutesBefore => ReminderSpec.minutesBefore(amount!),
    ReminderKind.absolute => ReminderSpec.absolute(
      date!,
      time!,
      message: message,
    ),
  };
}

class DriftReminderRepository implements ReminderRepository {
  DriftReminderRepository(this._db);

  final AppDatabase _db;

  Future<List<Reminder>> _rows(RecordRef owner) =>
      (_db.select(_db.reminders)..where(owner.ownsReminder)).get();

  @override
  Future<List<ReminderSpec>> read(RecordRef owner) async => [
    for (final row in await _rows(owner)) row.spec,
  ];

  @override
  Future<void> replace(RecordRef owner, Iterable<ReminderSpec> specs) =>
      _db.transaction(() async {
        final missing = specs.toSet();
        for (final row in await _rows(owner)) {
          if (!missing.remove(row.spec)) {
            await _db.delete(_db.reminders).delete(row);
          }
        }
        for (final spec in missing) {
          await _db
              .into(_db.reminders)
              .insert(
                owner.reminderOwner().copyWith(
                  id: Value(newId()),
                  kind: Value(spec.kind),
                  amount: Value(spec.amount),
                  date: Value(spec.date),
                  time: Value(spec.time),
                  message: Value(spec.message),
                ),
              );
        }
      });

  @override
  Future<void> add(RecordRef owner, ReminderSpec spec) =>
      _db.transaction(() async => replace(owner, [...await read(owner), spec]));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.reminders)..where((t) => t.id.equals(id))).go();
}

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => DriftReminderRepository(ref.watch(databaseProvider)),
);
