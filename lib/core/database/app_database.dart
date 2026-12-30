import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import '../../features/deadlines/domain/deadline_enums.dart';
import '../../features/events/domain/event_enums.dart';
import '../../features/interviews/domain/interview_enums.dart';
import '../../features/milestones/domain/milestone_enums.dart';
import '../../features/money/domain/money_category.dart';
import '../../features/opportunities/domain/opportunity_enums.dart';
import '../../features/reminders/domain/reminder_spec.dart';
import '../domain/local_date.dart';
import 'converters.dart';
import 'database_encryption.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Opportunities,
    TeamMembers,
    Milestones,
    OpportunityStatusHistory,
    Interviews,
    InterviewRounds,
    InterviewChecklistItems,
    InterviewStatusHistory,
    Events,
    Deadlines,
    Notes,
    Attachments,
    Reminders,
    ScheduledNotifications,
    MoneyEntries,
    MonthlyBalances,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database, in app-private storage, encrypted with [key].
  AppDatabase.onDevice(Uint8List key)
    : super(
        driftDatabase(
          name: _name,
          native: DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
            // The time zone receiver may open the file while the app runs.
            shareAcrossIsolates: true,
            setup: _unlockWith(key),
          ),
        ),
      );

  static const _name = 'records';

  /// The file in the app's support directory.
  static const fileName = '$_name.sqlite';

  // Sent to another isolate, so it must not hold on to anything but the key.
  static void Function(CommonDatabase) _unlockWith(Uint8List key) =>
      (db) => unlockDatabase(db, key);

  /// Increase for every schema change, and add a step to [migration] and a
  /// case to test/core/migration_test.dart.
  static const currentVersion = 5;

  @override
  int get schemaVersion => currentVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // SQLite cannot change a CHECK, so the table is rebuilt.
        await m.alterTable(
          TableMigration(
            reminders,
            newColumns: [reminders.opportunityId, reminders.message],
          ),
        );
        await m.createIndex(remindersOpportunity);
      }
      if (from < 3) {
        await m.addColumn(events, events.link);
        await m.addColumn(deadlines, deadlines.link);
      }
      // Version 4 has the same tables, but more opportunity categories. The
      // new number makes older apps refuse its backups with a clear message.
      if (from < 5) {
        await m.createTable(moneyEntries);
        await m.createIndex(moneyEntriesDate);
        await m.createTable(monthlyBalances);
      }
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Inserts [row], or replaces every column of the row with the same key.
  ///
  /// Unlike `insertOnConflictUpdate` on a data class, this also writes nulls,
  /// so a field that the user cleared is really cleared.
  Future<void> upsert<T extends Table, D>(
    TableInfo<T, D> table,
    Insertable<D> row,
  ) =>
      into(table)
          .insertOnConflictUpdate(RawValuesInsertable(row.toColumns(false)));

  /// Emits [load]'s result now and again after every change to [tables].
  /// Changes that arrive while loading are merged into one more load.
  Stream<T> watchTables<T>(
    Iterable<TableInfo> tables,
    Future<T> Function() load,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<void>? changes;
    var loading = false;
    var stale = false;

    Future<void> refresh() async {
      stale = true;
      if (loading) return;
      loading = true;
      while (stale && !controller.isClosed && controller.hasListener) {
        stale = false;
        try {
          final value = await load();
          if (controller.hasListener) controller.add(value);
        } on Object catch (error, stackTrace) {
          if (controller.hasListener) controller.addError(error, stackTrace);
        }
      }
      loading = false;
    }

    controller = StreamController<T>(
      onListen: () {
        changes = tableUpdates(TableUpdateQuery.onAllTables(tables))
            .listen((_) => refresh());
        unawaited(refresh());
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }
}

/// Overridden in `main` with the unlocked database.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw StateError('databaseProvider must be overridden'),
);
