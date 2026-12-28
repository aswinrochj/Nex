import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:sqlite3/common.dart';
import 'package:sqlite3/sqlite3.dart';

enum DatabaseState { missing, plain, encrypted }

DatabaseState databaseStateOf(File file) {
  if (!file.existsSync() || file.lengthSync() == 0) {
    return DatabaseState.missing;
  }
  final reader = file.openSync();
  try {
    final start = reader.readSync(16);
    return latin1.decode(start).startsWith('SQLite format 3')
        ? DatabaseState.plain
        : DatabaseState.encrypted;
  } finally {
    reader.closeSync();
  }
}

/// Must be the first thing that happens on a connection.
void unlockDatabase(CommonDatabase db, Uint8List key) {
  db
    ..execute("PRAGMA cipher = 'chacha20'")
    ..execute("PRAGMA key = '${_raw(key)}'")
    // SQLite does not encrypt its temporary files, so it must not write any.
    ..execute('PRAGMA temp_store = MEMORY');
}

/// The key as it is. It is random already, so stretching it adds nothing.
String _raw(Uint8List key) =>
    'raw:${key.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';

Future<bool> databaseOpensWith(File file, Uint8List key) => Isolate.run(() {
  final db = sqlite3.open(file.path);
  try {
    unlockDatabase(db, key);
    db
      ..execute('PRAGMA busy_timeout = 5000')
      ..select('SELECT count(*) FROM sqlite_master');
    return true;
  } on SqliteException catch (error) {
    if (error.resultCode == 26) return false; // SQLITE_NOTADB
    rethrow;
  } finally {
    db.close();
  }
});

/// Encrypts the unencrypted database [file]. Works on a copy, which replaces
/// the original only after it has been opened and compared. If anything fails
/// the original is still there, and the next start tries again.
Future<void> encryptDatabase(File file, Uint8List key) => Isolate.run(() {
  final copy = File('${file.path}.encrypting');
  if (copy.existsSync()) copy.deleteSync();

  // Moves everything from the write-ahead log into the file itself.
  final original = sqlite3.open(file.path);
  final Map<String, int> before;
  final int version;
  try {
    original
      ..execute('PRAGMA wal_checkpoint(TRUNCATE)')
      ..select('PRAGMA journal_mode = DELETE');
    before = _rowCounts(original);
    version = original.userVersion;
  } finally {
    original.close();
  }
  final log = File('${file.path}-wal');
  if (log.existsSync() && log.lengthSync() > 0) {
    throw const FileSystemException('The database is still in use');
  }

  file.copySync(copy.path);
  final encrypting = sqlite3.open(copy.path);
  try {
    encrypting
      ..execute('PRAGMA temp_store = MEMORY')
      ..execute("PRAGMA cipher = 'chacha20'")
      ..execute("PRAGMA rekey = '${_raw(key)}'");
  } finally {
    encrypting.close();
  }

  final check = sqlite3.open(copy.path);
  try {
    unlockDatabase(check, key);
    final intact =
        check.select('PRAGMA integrity_check').single.values.single == 'ok';
    final after = _rowCounts(check);
    final same =
        check.userVersion == version &&
        after.length == before.length &&
        before.entries.every((entry) => after[entry.key] == entry.value);
    if (databaseStateOf(copy) != DatabaseState.encrypted || !intact || !same) {
      throw const FileSystemException('The encrypted copy is not complete');
    }
  } finally {
    check.close();
  }
  copy.openSync(mode: FileMode.append)
    ..flushSync()
    ..closeSync();
  copy.renameSync(file.path);
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final rest = File('${file.path}$suffix');
    if (rest.existsSync()) rest.deleteSync();
  }
});

Map<String, int> _rowCounts(CommonDatabase db) => {
  for (final row in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  ))
    row['name'] as String:
        db.select('SELECT count(*) AS n FROM "${row['name']}"').single['n']
            as int,
};
