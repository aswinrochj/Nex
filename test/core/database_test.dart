import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/database/app_database.dart';

import '../support/fixtures.dart';

void main() {
  test('records survive closing and reopening the database', () async {
    final file = File(
      '${Directory.systemTemp.createTempSync('db').path}/test.sqlite',
    );
    addTearDown(() => file.parent.deleteSync(recursive: true));
    final first = TestEnvironment(database: AppDatabase(NativeDatabase(file)));
    await first.events.save(first.event(), reminders: [], notes: 'kept');
    await first.db.close();

    final second = TestEnvironment(database: AppDatabase(NativeDatabase(file)));
    expect((await second.events.watchAll().first).single.name, isNotEmpty);
    expect((await second.db.select(second.db.notes).get()).single.body, 'kept');
  });

  group('the database itself rejects', () {
    late TestEnvironment env;
    setUp(() async {
      env = TestEnvironment();
      await env.opportunities.save(
        env.opportunity(),
        teamMembers: [],
        registrationDeadline: d('2026-03-20'),
      );
    });

    final cases = {
      'a milestone without its opportunity':
          "UPDATE milestones SET opportunity_id = 'missing'",
      'a note without an owner':
          'INSERT INTO notes (id, body, created_at, updated_at) '
          "VALUES ('n', 'x', 0, 0)",
      'a note with two owners':
          'INSERT INTO notes (id, body, created_at, updated_at, '
          'opportunity_id, milestone_id) '
          "SELECT 'n', 'x', 0, 0, 'o1', id FROM milestones",
      'a second registration deadline':
          'INSERT INTO milestones SELECT id || 2, created_at, updated_at, '
          'opportunity_id, title, description, category, date, time, state, '
          'completed_at FROM milestones',
      'a reminder without its amount':
          'INSERT INTO reminders (id, milestone_id, kind) '
          "SELECT 'r', id, 'minutesBefore' FROM milestones",
      'money without an amount':
          'INSERT INTO money_entries (id, amount, category, date, created_at, '
          "updated_at) VALUES ('x', 0, 'food', '2026-03-01', 0, 0)",
      'a balance in the middle of a month':
          "INSERT INTO monthly_balances VALUES ('2026-03-02', 100)",
    };
    for (final MapEntry(key: name, value: sql) in cases.entries) {
      test(name, () async {
        await expectLater(
          env.db.customStatement(sql),
          throwsA(
            isA<SqliteException>().having(
              (e) => e.message,
              'message',
              contains('constraint'),
            ),
          ),
        );
      });
    }
  });

  test('every foreign key column has an index', () async {
    final env = TestEnvironment();
    for (final table in env.db.allTables) {
      final name = table.actualTableName;
      final keys = await env.db
          .customSelect(
            'SELECT "from" AS c FROM pragma_foreign_key_list(?)',
            variables: [Variable(name)],
          )
          .get();
      final indexed = await env.db
          .customSelect(
            'SELECT i.name AS c FROM pragma_index_list(?) l '
            'JOIN pragma_index_info(l.name) i WHERE i.seqno = 0 '
            'AND l.partial = 0',
            variables: [Variable(name)],
          )
          .get();
      expect(
        indexed.map((r) => r.read<String>('c')),
        containsAll(keys.map((r) => r.read<String>('c'))),
        reason: name,
      );
    }
  });
}
