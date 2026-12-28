import 'dart:io';
import 'dart:typed_data';

import '../database/database_encryption.dart';
import 'key_vault.dart';
import 'sealer.dart';

/// The records are encrypted and their key is gone or does not fit.
class StorageLocked implements Exception {
  const StorageLocked();
}

/// What the parts of the app encrypt with. Each has a key of its own.
class StorageKeys {
  const StorageKeys._(this.database, this.files);

  static Future<StorageKeys> from(Uint8List master) async => StorageKeys._(
    await deriveKey(master, purpose: 'database'),
    Sealer(await deriveKey(master, purpose: 'files')),
  );

  final Uint8List database;

  /// For attachments and the backups that stay on the phone.
  final Sealer files;
}

/// Gets the keys, making them on the first start, and encrypts a database
/// from a version of the app that did not.
Future<StorageKeys> unlockStorage(KeyVault vault, File database) async {
  final state = databaseStateOf(database);
  Uint8List? master;
  try {
    master = await vault.read();
  } on Object {
    if (state == DatabaseState.encrypted) throw const StorageLocked();
    // Nothing is encrypted with this key yet, so it can be replaced.
    await vault.forget();
  }
  if (master == null) {
    if (state == DatabaseState.encrypted) throw const StorageLocked();
    master = await vault.create();
  }
  final keys = await StorageKeys.from(master);
  switch (state) {
    case DatabaseState.missing:
      break;
    case DatabaseState.plain:
      await encryptDatabase(database, keys.database);
    case DatabaseState.encrypted:
      if (!await databaseOpensWith(database, keys.database)) {
        throw const StorageLocked();
      }
  }
  return keys;
}
