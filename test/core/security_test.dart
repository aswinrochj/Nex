import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/backup/backup_codec.dart';
import 'package:productivity_app/core/backup/backup_service.dart';
import 'package:productivity_app/core/backup/sealed_archive.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/database/database_encryption.dart';
import 'package:productivity_app/core/errors/app_exception.dart';
import 'package:productivity_app/core/security/key_vault.dart';
import 'package:productivity_app/core/security/password_key.dart';
import 'package:productivity_app/core/security/sealer.dart';
import 'package:productivity_app/core/security/storage_keys.dart';

import '../support/fixtures.dart';
import '../support/sample_data.dart';

class FakeVault implements KeyVault {
  FakeVault([this.key]);

  Uint8List? key;
  bool isBroken = false;
  int created = 0;

  @override
  Future<Uint8List?> read() async =>
      isBroken ? throw StateError('Keystore') : key;

  @override
  Future<Uint8List> create() async {
    created++;
    return key = randomBytes(32);
  }

  @override
  Future<void> forget() async {
    key = null;
    isBroken = false;
  }
}

Uint8List bytes(String text) => Uint8List.fromList(utf8.encode(text));

/// Whether [text] can be found in any file under [folder].
bool isReadableIn(Directory folder, String text) => folder
    .listSync(recursive: true)
    .whereType<File>()
    .any((file) => latin1.decode(file.readAsBytesSync()).contains(text));

void main() {
  final broken = throwsA(isA<SealBroken>());

  group('sealer', () {
    final sealer = Sealer(randomBytes(32));

    test('opens what it sealed, whatever the size', () async {
      for (final size in [0, 1, 63, 64, 65, 100000]) {
        final data = randomBytes(size);
        final sealed = await sealer.seal(data, purpose: 'a');
        expect(Sealer.looksSealed(sealed), isTrue);
        expect(await sealer.open(sealed, purpose: 'a'), data);
      }
    });

    test('never gives the same result twice', () async {
      final first = await sealer.sealHere(bytes('text'), purpose: 'a');
      final second = await sealer.sealHere(bytes('text'), purpose: 'a');
      expect(first, isNot(second));
    });

    test('notices any changed or missing byte', () async {
      final sealed = await sealer.sealHere(bytes('text'), purpose: 'a');
      for (var i = 0; i < sealed.length; i++) {
        final changed = Uint8List.fromList(sealed)..[i] ^= 1;
        await expectLater(sealer.openHere(changed, purpose: 'a'), broken);
        await expectLater(
          sealer.openHere(sealed.sublist(0, i), purpose: 'a'),
          broken,
        );
      }
    });

    test('needs the same key and purpose', () async {
      final sealed = await sealer.sealHere(bytes('text'), purpose: 'a');
      await expectLater(sealer.openHere(sealed, purpose: 'b'), broken);
      await expectLater(
        Sealer(randomBytes(32)).openHere(sealed, purpose: 'a'),
        broken,
      );
    });

    // The inputs of RFC 5869, test case 1, except for the purpose, which is
    // text here. The result was computed with Python's hmac module.
    test('derives keys as the standard says', () async {
      final key = await deriveKey(
        List.filled(22, 0x0b),
        salt: List.generate(13, (i) => i),
        purpose: String.fromCharCodes(List.generate(10, (i) => 0x20 + i)),
      );
      expect(
        key.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        'c8a78cf3f9b020ed1cc8a6871c74e363'
        '4d858aadae39ef00483ebbe4ab0d0e56',
      );
    });
  });

  test('a crafted backup cannot demand extreme password settings', () {
    final good = PasswordKey.fresh().toJson();
    expect(PasswordKey.fromJson(good).memory, PasswordKey.defaultMemory);
    for (final change in [
      {'memory': 4 * 1024 * 1024},
      {'memory': 1},
      {'iterations': 1000},
      {'iterations': 0},
      {'algorithm': 'none'},
    ]) {
      expect(
        () => PasswordKey.fromJson({...good, ...change}),
        throwsFormatException,
      );
    }
  });

  test('records that unpack to too much are refused', () {
    final packed = packRecords('x' * 100000);
    expect(unpackRecords(packed), hasLength(100000));
    expect(() => unpackRecords(packed, limit: 99999), throwsFormatException);
  });

  group('database', () {
    late Directory folder;
    late File file;
    const secret = 'Smart India Hackathon';

    setUp(() {
      folder = Directory.systemTemp.createTempSync('security_test');
      file = File('${folder.path}/${AppDatabase.fileName}');
      addTearDown(() => folder.deleteSync(recursive: true));
    });

    /// What version 0.3.0 left on the phone.
    Future<Map<String, List<BackupRow>>> writePlain() async {
      final db = AppDatabase(
        NativeDatabase(
          file,
          setup: (db) => db.select('PRAGMA journal_mode = WAL'),
        ),
      );
      final env = TestEnvironment(database: db);
      await fill(env);
      final rows = (await BackupData.read(db, now: env.now)).tables;
      await db.close();
      return rows;
    }

    Future<Map<String, List<BackupRow>>> readWith(StorageKeys keys) async {
      final db = AppDatabase(
        NativeDatabase(file, setup: (db) => unlockDatabase(db, keys.database)),
      );
      final rows = (await BackupData.read(db, now: DateTime(2026))).tables;
      await db.close();
      return rows;
    }

    test('the first start makes a key, and the next ones use it', () async {
      final vault = FakeVault();
      final keys = await unlockStorage(vault, file);
      await readWith(keys);
      expect(databaseStateOf(file), DatabaseState.encrypted);
      final again = await unlockStorage(vault, file);
      expect(again.database, keys.database);
      expect(vault.created, 1);
    });

    test('records from before encryption are kept and encrypted', () async {
      final before = await writePlain();
      expect(databaseStateOf(file), DatabaseState.plain);
      expect(isReadableIn(folder, secret), isTrue);
      // As if an earlier attempt was interrupted.
      File('${file.path}.encrypting').writeAsStringSync('half');

      final keys = await unlockStorage(FakeVault(), file);
      expect(databaseStateOf(file), DatabaseState.encrypted);
      expect(isReadableIn(folder, secret), isFalse);
      expect(folder.listSync(), hasLength(1));
      expect(await readWith(keys), before);
      expect(isReadableIn(folder, secret), isFalse);
    });

    test('a failed encryption leaves the records as they were', () async {
      final before = await writePlain();
      // A folder in the way of the copy, which cannot be deleted as a file.
      final inTheWay = Directory('${file.path}.encrypting')..createSync();
      File('${inTheWay.path}/x').createSync();
      final vault = FakeVault();
      await expectLater(unlockStorage(vault, file), throwsA(anything));
      expect(databaseStateOf(file), DatabaseState.plain);

      inTheWay.deleteSync(recursive: true);
      expect(await readWith(await unlockStorage(vault, file)), before);
    });

    test('a lost or wrong key locks the records but keeps them', () async {
      await writePlain();
      final vault = FakeVault();
      final keys = await unlockStorage(vault, file);
      final stored = file.readAsBytesSync();
      final locked = throwsA(isA<StorageLocked>());

      final empty = FakeVault();
      await expectLater(unlockStorage(empty, file), locked);
      expect(empty.created, 0);
      await expectLater(
        unlockStorage(FakeVault(randomBytes(32)), file),
        locked,
      );
      vault.isBroken = true;
      await expectLater(unlockStorage(vault, file), locked);
      expect(file.readAsBytesSync(), stored);

      vault.isBroken = false;
      expect(await readWith(await unlockStorage(vault, file)), isNotEmpty);
      expect((await unlockStorage(vault, file)).database, keys.database);
    });

    test('an unreadable key is replaced if nothing depends on it', () async {
      final before = await writePlain();
      final vault = FakeVault(randomBytes(32))..isBroken = true;
      expect(await readWith(await unlockStorage(vault, file)), before);
      expect(vault.created, 1);
    });
  });

  group('attachments', () {
    late TestEnvironment env;
    late Attachment attachment;
    setUp(() async {
      env = TestEnvironment();
      await fill(env);
      attachment = (await env.attachments.watch(o1Ref).first).single;
    });

    /// Puts the file where version 0.3.0 had it.
    File makePlain() {
      env.store.sealedFile(attachment.storedName).deleteSync();
      return File('${env.store.directory.path}/${attachment.storedName}')
        ..writeAsBytesSync([1, 2, 3, 4]);
    }

    test('unencrypted files stay readable and are then encrypted', () async {
      final plain = makePlain();
      expect(await env.attachments.read(attachment), [1, 2, 3, 4]);
      await env.attachments.cleanUp();
      expect(plain.existsSync(), isTrue);

      await env.store.sealLegacyFiles();
      expect(plain.existsSync(), isFalse);
      expect(env.store.directory.listSync(), hasLength(1));
      await env.attachments.cleanUp();
      expect(await env.attachments.read(attachment), [1, 2, 3, 4]);
    });

    test('are encrypted in an export even before that', () async {
      makePlain();
      final export = await env.backup.exportArchive(password: testPassword);
      final other = TestEnvironment();
      await other.backup.restore(
        await other.backup.inspect(export.file.path, password: testPassword),
      );
      final restored = (await other.attachments.watch(o1Ref).first).single;
      expect(await other.attachments.read(restored), [1, 2, 3, 4]);
    });

    test('a changed file is refused', () async {
      final file = env.store.sealedFile(attachment.storedName);
      file.writeAsBytesSync(file.readAsBytesSync()..last ^= 1);
      await expectLater(env.attachments.read(attachment), broken);
    });
  });

  group('backups', () {
    late TestEnvironment env;
    setUp(() async {
      env = TestEnvironment();
      await fill(env);
    });

    Matcher needsPassword({required bool wrong}) => throwsA(
      isA<BackupPasswordNeeded>().having((e) => e.wrong, 'wrong', wrong),
    );

    test('an export shows nothing without the password', () async {
      final export = await env.backup.exportArchive(password: testPassword);
      final archive = ZipDecoder().decodeBytes(export.file.readAsBytesSync());
      final attachment = (await env.attachments.watch(o1Ref).first).single;
      expect(archive.files.map((f) => f.name), [
        'key.json',
        'records',
        'attachments/${attachment.storedName}',
      ]);
      for (final file in archive.files.skip(1)) {
        expect(Sealer.looksSealed(file.readBytes()!), isTrue);
      }
      // The password itself must not be in it either.
      for (final text in ['Hackathon', 'brochure', testPassword]) {
        expect(isReadableIn(env.backup.temporary, text), isFalse, reason: text);
      }

      final path = export.file.path;
      await expectLater(env.backup.inspect(path), needsPassword(wrong: false));
      await expectLater(
        env.backup.inspect(path, password: 'Correct horse'),
        needsPassword(wrong: true),
      );
    });

    test('a changed export is refused', () async {
      final export = await env.backup.exportArchive(password: testPassword);
      final original = ZipDecoder().decodeBytes(export.file.readAsBytesSync());
      Future<void> tryWith(Archive archive) {
        final file = File('${env.root.path}/changed.zip')
          ..writeAsBytesSync(ZipEncoder().encodeBytes(archive));
        return env.backup.inspect(file.path, password: testPassword);
      }

      for (final target in ['records', original.files.last.name]) {
        final changed = Archive();
        final missing = Archive();
        for (final file in original.files) {
          final content = Uint8List.fromList(file.readBytes()!);
          if (file.name == target) {
            content[content.length ~/ 2] ^= 1;
          } else {
            missing.addFile(ArchiveFile.bytes(file.name, content));
          }
          changed.addFile(ArchiveFile.bytes(file.name, content));
        }
        await expectLater(tryWith(changed), throwsA(isA<AppException>()));
        await expectLater(tryWith(missing), throwsA(isA<AppException>()));
      }
    });

    test('copies on the phone are encrypted for this phone only', () async {
      await env.backup.writeAutomaticCopy();
      final empty = await TestEnvironment().backup.exportArchive(
        password: testPassword,
      );
      await env.backup.restore(
        await env.backup.inspect(empty.file.path, password: testPassword),
      );
      expect(isReadableIn(env.root, 'Hackathon'), isFalse);

      final copy = (await env.backup.automaticCopies()).single;
      final safety = env.backup.safetyCopy!;
      for (final file in [copy, safety]) {
        final candidate = await env.backup.inspect(file.path);
        expect(candidate.data.count('opportunities'), 1);
        await expectLater(
          TestEnvironment().backup.inspect(file.path),
          throwsA(
            isA<AppException>().having(
              (e) => e.message,
              'message',
              contains('another phone'),
            ),
          ),
        );
      }
    });

    test('copies from before encryption are encrypted', () async {
      final data = await BackupData.read(env.db, now: env.now);
      final json = data.encode('x');
      final folder = env.backup.directory..createSync(recursive: true);
      final written = DateTime(2026, 3, 1, 10);
      File('${folder.path}/auto-20260301-100000-000.json')
        ..writeAsStringSync(json)
        ..setLastModifiedSync(written);
      final name = data.attachments.single['stored_name']! as String;
      File('${folder.path}/before-restore.zip').writeAsBytesSync(
        ZipEncoder().encodeBytes(
          Archive()
            ..addFile(ArchiveFile.bytes('backup.json', utf8.encode(json)))
            ..addFile(ArchiveFile.bytes('attachments/$name', [1, 2, 3, 4])),
        ),
      );
      final old = (await env.backup.automaticCopies()).single;
      expect((await env.backup.inspect(old.path)).data.tables, data.tables);
      expect(env.backup.safetyCopy, isNotNull);

      await env.backup.sealLegacyCopies();
      expect(isReadableIn(folder, 'Hackathon'), isFalse);
      expect(folder.listSync().map((f) => f.uri.pathSegments.last).toSet(), {
        'auto-20260301-100000-000.sealed',
        'before-restore-sealed.zip',
      });
      final copy = (await env.backup.automaticCopies()).single;
      expect(copy.lastModifiedSync(), written);
      expect((await env.backup.inspect(copy.path)).data.tables, data.tables);

      await env.opportunities.delete('o1');
      await env.attachments.cleanUp();
      await env.backup.restore(
        await env.backup.inspect(env.backup.safetyCopy!.path),
      );
      final restored = (await env.attachments.watch(o1Ref).first).single;
      expect(await env.attachments.read(restored), [1, 2, 3, 4]);
    });

    test('a backup from a newer format says so', () async {
      final file = File('${env.root.path}/newer.zip')
        ..writeAsBytesSync(
          ZipEncoder().encodeBytes(
            Archive()..addFile(
              ArchiveFile.string(
                'key.json',
                '{"format": "sealed-backup", "version": 2}',
              ),
            ),
          ),
        );
      await expectLater(
        env.backup.inspect(file.path),
        throwsA(
          isA<AppException>().having((e) => e.message, 'm', contains('newer')),
        ),
      );
    });

    test('leftovers of sharing and opening are deleted', () async {
      final folder = env.backup.temporary..createSync(recursive: true);
      File('${folder.path}/info-card.png').createSync();
      File('${folder.path}/opened/x').createSync(recursive: true);
      File('${folder.path}/backup-2026-03-05-1000.json').createSync();
      File('${folder.path}/oat_primary/x').createSync(recursive: true);
      final export = await env.backup.exportArchive(password: testPassword);
      export.file.setLastModifiedSync(env.now);
      final shared =
          File('${folder.path}/share_plus/backup-2026-03-05-1000.zip')
            ..createSync(recursive: true)
            ..setLastModifiedSync(env.now);

      Set<String> left() => {
        for (final file in folder.listSync(recursive: true).whereType<File>())
          file.path.substring(folder.path.length + 1),
      };
      // Another app may still be reading the exports.
      await env.backup.eraseEverything();
      expect(left(), hasLength(3));
      expect(export.file.existsSync(), isTrue);
      expect(shared.existsSync(), isTrue);

      env.now = env.now.add(const Duration(days: 2));
      await env.backup.clearTemporary();
      expect(left(), {'oat_primary/x'});
    });
  });
}
