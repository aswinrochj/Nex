import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/backup/backup_codec.dart';
import 'package:productivity_app/core/backup/backup_service.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/errors/app_exception.dart';

import '../support/fixtures.dart';
import '../support/sample_data.dart';

void main() {
  late TestEnvironment env;
  setUp(() async {
    env = TestEnvironment();
    await fill(env);
  });

  Future<Map<String, List<BackupRow>>> contents(TestEnvironment e) async =>
      (await BackupData.read(e.db, now: e.now)).tables;

  final fails = throwsA(isA<AppException>());

  test('the sample data covers every table', () async {
    for (final MapEntry(:key, :value) in (await contents(env)).entries) {
      expect(value, isNotEmpty, reason: key);
    }
  });

  test('every table is in the backup except scheduled notifications', () {
    final included = backupTables(env.db).values.toSet();
    expect(env.db.allTables.toSet().difference(included), {
      env.db.scheduledNotifications,
    });
  });

  test('a complete backup restores everything on another phone', () async {
    final before = await contents(env);
    final export = await env.backup.exportArchive(password: testPassword);
    expect(export.missingAttachments, 0);

    final other = TestEnvironment();
    await other.deadlines.save(
      other.deadline(id: 'old', title: 'Replaced'),
      reminders: [],
      notes: '',
    );
    final candidate = await other.backup.inspect(
      export.file.path,
      password: testPassword,
    );
    expect(candidate.data.count('milestones'), 2);
    expect(await other.deadlines.watchAll().first, hasLength(1));
    await other.backup.restore(candidate);

    expect(await contents(other), before);
    final attachment = (await other.attachments.watch(o1Ref).first).single;
    expect(attachment.fileName, 'brochure.pdf');
    expect(await other.attachments.read(attachment), [1, 2, 3, 4]);
    expect((await other.settings.read()).themeMode, ThemeMode.dark);
  });

  test('a backup from version 1 restores', () async {
    final json = jsonDecode(
      (await BackupData.read(env.db, now: env.now)).encode('x'),
    ) as Map<String, dynamic>;
    json['schemaVersion'] = 1;
    final reminders = (json['reminders'] as List).cast<Map<String, dynamic>>()
      ..removeWhere((row) => row['opportunityId'] != null);
    for (final row in reminders) {
      row
        ..remove('opportunityId')
        ..remove('message');
    }
    for (final table in ['events', 'deadlines']) {
      for (final row in (json[table] as List).cast<Map<String, dynamic>>()) {
        row.remove('link');
      }
    }
    final file = File('${env.root.path}/v1.json')
      ..writeAsStringSync(jsonEncode(json));
    final other = TestEnvironment();
    await other.backup.restore(await other.backup.inspect(file.path));
    expect(await other.db.select(other.db.reminders).get(), isNotEmpty);
    expect((await contents(other))['reminders'], hasLength(reminders.length));
  });

  test('restoring twice creates no duplicates', () async {
    final before = await contents(env);
    final export = await env.backup.exportArchive(password: testPassword);
    for (var i = 0; i < 2; i++) {
      await env.backup.restore(
        await env.backup.inspect(export.file.path, password: testPassword),
      );
    }
    expect(await contents(env), before);
  });

  test('reminders are scheduled again after a restore', () async {
    final export = await env.backup.exportArchive(password: testPassword);
    final other = TestEnvironment();
    await other.backup.restore(
      await other.backup.inspect(export.file.path, password: testPassword),
    );
    await other.scheduler.sync();
    await env.scheduler.sync();
    List<String> plan(TestEnvironment e) =>
        [for (final r in e.gateway.scheduled.values) '${r.fireAt} ${r.title}']
          ..sort();
    expect(plan(other), isNotEmpty);
    expect(plan(other), plan(env));
  });

  test('a records-only export says that attachments are missing', () async {
    final file = await env.backup.exportJson();
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(json['attachmentsIncluded'], isFalse);
    expect(json, isNot(contains('attachments')));
    expect(json['schemaVersion'], AppDatabase.currentVersion);
    expect(json['app'], 'Test App');

    final other = TestEnvironment();
    final candidate = await other.backup.inspect(file.path);
    expect(candidate.data.hasAttachments, isFalse);
    await other.backup.restore(candidate);
    expect(await other.opportunities.find('o1'), isNotNull);
  });

  test('an export reports attachments whose file has vanished', () async {
    env.store.directory.listSync().single.deleteSync();
    final export = await env.backup.exportArchive(password: testPassword);
    expect(export.missingAttachments, 1);
    final candidate = await env.backup.inspect(
      export.file.path,
      password: testPassword,
    );
    expect(candidate.data.count('attachments'), 0);
  });

  group('automatic copies', () {
    test('the newest ones are kept', () async {
      for (var i = 0; i < 8; i++) {
        env.now = env.now.add(const Duration(minutes: 1));
        await env.backup.writeAutomaticCopy();
      }
      final copies = await env.backup.automaticCopies();
      expect(copies, hasLength(BackupService.keep));
      final newest = (await env.backup.inspect(copies.first.path)).data;
      expect(newest.exportedAt, env.now.toUtc());
      expect(
        env.backup.directory.listSync().where((f) => f.path.endsWith('.part')),
        isEmpty,
      );
    });

    test('undo changes, and say which attachments are lost', () async {
      await env.backup.writeAutomaticCopy();
      final copy = (await env.backup.automaticCopies()).single;
      expect((await env.backup.inspect(copy.path)).missingAttachments, 0);

      await env.opportunities.delete('o1');
      await env.attachments.cleanUp();
      final candidate = await env.backup.inspect(copy.path);
      expect(candidate.missingAttachments, 1);
      await env.backup.restore(candidate);
      expect(await env.opportunities.find('o1'), isNotNull);
      expect(await env.attachments.watch(o1Ref).first, isEmpty);
    });

    test('a restore can itself be undone, attachments included', () async {
      final empty = await TestEnvironment().backup.exportArchive(
        password: testPassword,
      );
      final before = await contents(env);
      expect(env.backup.safetyCopy, isNull);
      await env.backup.restore(
        await env.backup.inspect(empty.file.path, password: testPassword),
      );
      expect(await env.opportunities.find('o1'), isNull);
      expect(env.store.directory.listSync(), isEmpty);

      final safety = env.backup.safetyCopy!;
      await env.backup.restore(await env.backup.inspect(safety.path));
      expect(await contents(env), before);
      expect(env.store.directory.listSync(), hasLength(1));
    });
  });

  group('bad files are refused and change nothing', () {
    late Map<String, dynamic> json;
    late Map<String, List<BackupRow>> before;

    setUp(() async {
      final data = await BackupData.read(env.db, now: env.now);
      json = jsonDecode(data.encode('x')) as Map<String, dynamic>;
      before = await contents(env);
    });

    File write(Object content) {
      final file = File('${env.root.path}/bad');
      content is String
          ? file.writeAsStringSync(content)
          : file.writeAsBytesSync(content as List<int>);
      return file;
    }

    /// Tries to restore [file], and checks that a failure left no trace.
    Future<void> restore(File file) async {
      try {
        await env.backup.restore(await env.backup.inspect(file.path));
      } finally {
        expect(await contents(env), before);
        expect(env.store.directory.listSync(), hasLength(1));
        expect(env.backup.safetyCopy, isNull);
      }
    }

    List<Map<String, dynamic>> rows(String table) =>
        (json[table] as List).cast<Map<String, dynamic>>();

    test('text that is not a backup', () async {
      for (final text in ['', 'hello', '[]', '{}', '{"format": "other"}']) {
        await expectLater(restore(write(text)), fails, reason: text);
      }
      await expectLater(restore(write([0xff, 0xfe, 0x00, 0x80])), fails);
    });

    test('a truncated file', () async {
      final text = jsonEncode(json);
      await expectLater(
        restore(write(text.substring(0, text.length ~/ 2))),
        fails,
      );
    });

    test('a newer version', () async {
      json['schemaVersion'] = AppDatabase.currentVersion + 1;
      await expectLater(
        restore(write(jsonEncode(json))),
        throwsA(
          isA<AppException>().having((e) => e.message, 'm', contains('newer')),
        ),
      );
    });

    test('a missing table', () async {
      json.remove('events');
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('an unknown status', () async {
      rows('opportunities').single['status'] = 'exploded';
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('an impossible date', () async {
      rows('deadlines').single['date'] = '2026-02-31';
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('a record without its parent', () async {
      rows('interviewRounds').single['interview_id'] = 'missing';
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('duplicate ids', () async {
      rows('events').add(rows('events').single);
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('unreadable settings', () async {
      rows('settings').first['value'] = '{oops';
      await expectLater(restore(write(jsonEncode(json))), fails);
    });

    test('an attachment that points outside the app folder', () async {
      for (final name in ['../../databases/x', '/etc/passwd', 'a/b', '']) {
        rows('attachments').single['stored_name'] = name;
        await expectLater(restore(write(jsonEncode(json))), fails);
      }
    });

    List<int> zip({
      List<int> attachment = const [1, 2, 3, 4],
      bool omit = false,
    }) {
      final name = rows('attachments').single['stored_name'];
      final archive = Archive()
        ..addFile(
          ArchiveFile.bytes('backup.json', utf8.encode(jsonEncode(json))),
        );
      if (!omit) {
        archive.addFile(ArchiveFile.bytes('attachments/$name', attachment));
      }
      return ZipEncoder().encodeBytes(archive);
    }

    test('a ZIP that was altered, cut short or is incomplete', () async {
      await expectLater(restore(write(zip(attachment: [9, 9, 9, 9]))), fails);
      await expectLater(restore(write(zip(omit: true))), fails);
      final good = zip();
      await expectLater(
        restore(write(good.sublist(0, good.length ~/ 2))),
        fails,
      );
      await expectLater(
        restore(write(ZipEncoder().encodeBytes(Archive()))),
        fails,
      );
    });
  });

  test('erasing removes records, files, settings and copies', () async {
    await env.backup.writeAutomaticCopy();
    await env.backup.eraseEverything();
    expect((await contents(env)).values.every((rows) => rows.isEmpty), isTrue);
    expect(env.store.directory.listSync(), isEmpty);
    expect(env.backup.directory.existsSync(), isFalse);
    // The app must still work afterwards.
    await env.backup.writeAutomaticCopy();
    expect(await env.backup.automaticCopies(), hasLength(1));
  });
}
