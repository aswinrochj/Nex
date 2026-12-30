import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/database/app_database.dart';

import '../generated_migrations/schema.dart';
import '../support/fixtures.dart';
import '../support/sample_data.dart';

/// After a change to the tables: raise `currentVersion`, write the migration,
/// and export the new schema with the two commands in docs/DATABASE_SCHEMA.md.
/// The tests below then cover the upgrade from every released version.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  test('the current schema has been exported', () {
    expect(GeneratedHelper.versions.last, AppDatabase.currentVersion);
  });

  for (final version in GeneratedHelper.versions) {
    test('version $version opens as the current schema', () async {
      final db = AppDatabase(await verifier.startAt(version));
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentVersion);
    });
  }

  for (final version in GeneratedHelper.versions) {
    test('records from version $version survive the upgrade', () async {
      final sample = TestEnvironment();
      await fill(sample);
      await sample.scheduler.sync();
      if (version < 2) {
        // There were no custom reminders on opportunities.
        await (sample.db.delete(
          sample.db.reminders,
        )..where((t) => t.opportunityId.isNotNull())).go();
      }
      if (version < 5) {
        await sample.db.delete(sample.db.moneyEntries).go();
        await sample.db.delete(sample.db.monthlyBalances).go();
      }
      if (version < 3) {
        await sample.db
            .update(sample.db.events)
            .write(const EventsCompanion(link: Value(null)));
      }

      Future<Map<String, List<Map<String, Object?>>>> contents(
        AppDatabase db,
      ) async => {
        for (final table in db.allTables)
          table.actualTableName: [
            for (final row
                in await db
                    .customSelect(
                      'SELECT * FROM ${table.actualTableName} ORDER BY rowid',
                    )
                    .get())
              row.data,
          ],
      };

      final before = await contents(sample.db);
      final old = await verifier.schemaAt(version);
      for (final MapEntry(key: table, value: rows) in before.entries) {
        final known = {
          for (final column in old.rawDatabase.select(
            'PRAGMA table_info($table)',
          ))
            column['name'] as String,
        };
        for (final row in rows) {
          final columns = row.keys.where(known.contains).toList();
          old.rawDatabase.execute(
            'INSERT INTO $table (${columns.join(', ')}) '
            'VALUES (${columns.map((_) => '?').join(', ')})',
            [for (final column in columns) row[column]],
          );
        }
      }

      final upgraded = AppDatabase(old.newConnection());
      addTearDown(upgraded.close);
      expect(before['reminders'], isNotEmpty);
      expect(await contents(upgraded), before);
      final broken = await upgraded
          .customSelect('PRAGMA foreign_key_check')
          .get();
      expect(broken, isEmpty);
    });
  }

  test('records survive closing and reopening the database', () async {
    final folder = Directory.systemTemp.createTempSync('reopen');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/records.sqlite');

    final first = TestEnvironment(database: AppDatabase(NativeDatabase(file)));
    await fill(first);
    final before = await first.agenda.load((
      from: d('2026-01-01'),
      to: d('2026-12-31'),
    ));
    await first.db.close();

    final second = TestEnvironment(database: AppDatabase(NativeDatabase(file)));
    final after = await second.agenda.load((
      from: d('2026-01-01'),
      to: d('2026-12-31'),
    ));
    expect(after, hasLength(before.length));
    expect(
      [for (final item in after) '${item.date} ${item.title}'],
      [for (final item in before) '${item.date} ${item.title}'],
    );
    expect((await second.settings.read()).themeMode.name, 'dark');
  });
}
