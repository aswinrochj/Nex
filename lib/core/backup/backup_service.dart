import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../app/app_info.dart';
import '../../features/attachments/data/attachment_repository.dart';
import '../../features/attachments/data/attachment_store.dart';
import '../../features/settings/data/settings_repository.dart';
import '../database/app_database.dart';
import '../errors/app_exception.dart';
import '../security/password_key.dart';
import '../security/sealer.dart';
import '../utilities/clock.dart';
import 'backup_codec.dart';
import 'sealed_archive.dart';

/// A backup file that has been checked and is ready to restore.
class RestoreCandidate {
  const RestoreCandidate({
    required this.data,
    required this.path,
    required this.isArchive,
    required this.missingAttachments,
    this.sealer,
  });

  final BackupData data;
  final String path;
  final bool isArchive;

  /// Opens the entries of an encrypted archive.
  final Sealer? sealer;

  /// Attachments the backup lists but whose files no longer exist anywhere.
  final int missingAttachments;
}

/// The backup is protected with a password.
class BackupPasswordNeeded extends AppException {
  const BackupPasswordNeeded({required this.wrong})
    : super(
        wrong
            ? 'This password does not fit the backup.'
            : 'This backup is protected with a password.',
      );

  /// Whether one was given, but not the right one.
  final bool wrong;
}

typedef ExportedFile = ({File file, int missingAttachments});

/// Creates, checks and restores backups.
///
/// Automatic copies hold the records only, because the attachment files are
/// already next to them in app-private storage. Exports for safekeeping are
/// archives that hold both. Everything is encrypted: what stays on the phone
/// with the phone's key, and exports with the user's password.
class BackupService {
  BackupService({
    required AppDatabase database,
    required this._sealer,
    required this._store,
    required this._attachments,
    required this._settings,
    required this.directory,
    required this.temporary,
    required this.appName,
    required this._now,
  }) : _db = database;

  static const keep = 5;
  static const _recordsEntry = 'records';
  static const _plainRecordsEntry = 'backup.json';
  static const _attachmentFolder = 'attachments';

  final AppDatabase _db;
  final Sealer _sealer;
  final AttachmentStore _store;
  final AttachmentRepository _attachments;
  final SettingsRepository _settings;

  /// App-private folder for automatic copies.
  final Directory directory;
  final Directory temporary;
  final String appName;
  final DateTime Function() _now;

  File get _exportMarker => File(p.join(directory.path, 'last-export'));
  File get _safetyCopy =>
      File(p.join(directory.path, 'before-restore-sealed.zip'));

  /// The safety copy of versions before 0.4.0, which is not encrypted.
  File get _plainSafetyCopy =>
      File(p.join(directory.path, 'before-restore.zip'));

  // ---- Automatic copies

  /// Newest first.
  Future<List<File>> automaticCopies() async {
    if (!directory.existsSync()) return const [];
    final files = await directory
        .list()
        .where((e) => e is File && p.basename(e.path).startsWith('auto-'))
        // Versions before 0.4.0 wrote JSON files. See sealLegacyCopies.
        .where((e) => e.path.endsWith('.sealed') || e.path.endsWith('.json'))
        .cast<File>()
        .toList();
    return files..sort((a, b) => b.path.compareTo(a.path));
  }

  /// The state of the records just before the last restore, if any.
  File? get safetyCopy => [
    _safetyCopy,
    _plainSafetyCopy,
  ].where((file) => file.existsSync()).firstOrNull;

  Future<void> writeAutomaticCopy() async {
    final data = await BackupData.read(_db, now: _now());
    final stamp = DateFormat('yyyyMMdd-HHmmss-SSS').format(_now().toUtc());
    await _writeAtomically(
      File(p.join(directory.path, 'auto-$stamp.sealed')),
      await _sealRecords(await _encode(data)),
    );
    for (final old in (await automaticCopies()).skip(keep)) {
      await old.delete();
    }
  }

  Future<Uint8List> _sealRecords(String json) {
    final sealer = _sealer;
    return Isolate.run(
      () => sealer.sealHere(packRecords(json), purpose: recordsPurpose),
    );
  }

  /// Encrypts the copies that versions before 0.4.0 left. Whatever fails
  /// stays readable, and the next start tries again.
  Future<void> sealLegacyCopies() async {
    for (final old in await automaticCopies()) {
      if (!old.path.endsWith('.json')) continue;
      try {
        final target = File(p.setExtension(old.path, '.sealed'));
        final written = await old.lastModified();
        await _writeAtomically(
          target,
          await _sealRecords(await old.readAsString()),
        );
        await target.setLastModified(written);
        await old.delete();
      } on FileSystemException {
        // Replaced by newer copies meanwhile, or no space.
      }
    }
    final plain = _plainSafetyCopy;
    if (!plain.existsSync()) return;
    try {
      if (!_safetyCopy.existsSync()) {
        final written = await plain.lastModified();
        final (source, target) = (plain.path, '${_safetyCopy.path}.part');
        final sealer = _sealer;
        await Isolate.run(() => _sealArchiveHere(source, target, sealer));
        await File(target).setLastModified(written);
        await File(target).rename(_safetyCopy.path);
      }
      await plain.delete();
    } on Object {
      // As above.
    }
  }

  static Future<void> _sealArchiveHere(
    String source,
    String target,
    Sealer sealer,
  ) async {
    final json = await _readArchiveHere(source, null);
    final input = InputFileStream(source);
    try {
      final archive = ZipDecoder().decodeStream(input);
      await _writeArchiveHere(
        target,
        sealer: sealer,
        json: json,
        names: _storedNames(BackupData.parse(json)),
        sealedContent: (name) => sealer.sealHere(
          archive.findFile('$_attachmentFolder/$name')!.readBytes()!,
          purpose: AttachmentStore.purposeOf(name),
        ),
      );
    } finally {
      input.closeSync();
    }
  }

  static List<String> _storedNames(BackupData data) => [
    for (final row in data.attachments) row['stored_name']! as String,
  ];

  Future<String> _encode(BackupData data) {
    final name = appName;
    return Isolate.run(() => data.encode(name));
  }

  /// A reader sees the old file or the complete new one, never half of it.
  static Future<void> _writeAtomically(File target, List<int> bytes) async {
    await target.parent.create(recursive: true);
    final partial = File('${target.path}.part');
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(target.path);
  }

  // ---- Export

  Future<DateTime?> lastExport() async => _exportMarker.existsSync()
      ? DateTime.tryParse(await _exportMarker.readAsString())
      : null;

  /// Call once the user has actually saved or shared an export.
  Future<void> recordExport() => _writeAtomically(
    _exportMarker,
    utf8.encode(_now().toUtc().toIso8601String()),
  );

  String _exportName(String extension) =>
      'backup-${DateFormat('yyyy-MM-dd-HHmm').format(_now())}.$extension';

  /// Records and attachment files, encrypted with [password], in temporary
  /// storage.
  Future<ExportedFile> exportArchive({required String password}) => _archiveTo(
    File(p.join(temporary.path, _exportName('zip'))),
    password: password,
  );

  /// Encrypts with the phone's key if there is no [password].
  Future<ExportedFile> _archiveTo(File target, {String? password}) async {
    final all = await BackupData.read(_db, now: _now());
    final present = [
      for (final row in all.attachments)
        if (_store.exists(row['stored_name']! as String)) row,
    ];
    final json = await _encode(all.withAttachmentRows(present));
    final names = _storedNames(all.withAttachmentRows(present));
    await target.parent.create(recursive: true);
    final partial = '${target.path}.part';
    final passwordKey = password == null ? null : PasswordKey.fresh();
    final sealer = await passwordKey?.derive(password!) ?? _sealer;
    final store = _store;
    await Isolate.run(
      () => _writeArchiveHere(
        partial,
        sealer: sealer,
        passwordKey: passwordKey,
        json: json,
        names: names,
        sealedContent: (name) async => passwordKey == null
            ? await store.readSealedHere(name)
            : await sealer.sealHere(
                await store.read(name),
                purpose: AttachmentStore.purposeOf(name),
              ),
      ),
    );
    await File(partial).rename(target.path);
    return (
      file: target,
      missingAttachments: all.attachments.length - present.length,
    );
  }

  /// Writes an encrypted archive. [sealedContent] returns an attachment
  /// encrypted with [sealer]; only one at a time is in memory.
  static Future<void> _writeArchiveHere(
    String target, {
    required Sealer sealer,
    required String json,
    required List<String> names,
    required Future<Uint8List> Function(String name) sealedContent,
    PasswordKey? passwordKey,
  }) async {
    final encoder = ZipFileEncoder()..create(target);
    void add(String name, List<int> bytes) => encoder.addArchiveFile(
      ArchiveFile.noCompress(name, bytes.length, bytes),
    );
    try {
      add(
        ArchiveKey.entryName,
        utf8.encode(await ArchiveKey.encode(sealer, passwordKey)),
      );
      add(
        _recordsEntry,
        await sealer.sealHere(packRecords(json), purpose: recordsPurpose),
      );
      for (final name in names) {
        add('$_attachmentFolder/$name', await sealedContent(name));
      }
    } finally {
      await encoder.close();
    }
  }

  /// Records only, and not encrypted, so that other programs can read them.
  /// The caller must tell the user both.
  Future<File> exportJson() async {
    final data = await BackupData.read(
      _db,
      now: _now(),
      withAttachments: false,
    );
    final target = File(p.join(temporary.path, _exportName('json')));
    await _writeAtomically(target, utf8.encode(await _encode(data)));
    return target;
  }

  // ---- Restore

  /// Checks the file at [path] without changing anything. Throws
  /// [BackupPasswordNeeded] if [password] is missing or wrong, and another
  /// [AppException] if the file cannot be restored.
  Future<RestoreCandidate> inspect(String path, {String? password}) async {
    final start = await File(path).openRead(0, 8).expand((b) => b).toList();
    final isArchive = start.length >= 4 && start[0] == 0x50 && start[1] == 0x4b;
    final String json;
    Sealer? sealer;
    if (isArchive) {
      final ours = _sealer;
      final unlocked = sealer = await Isolate.run(
        () => _unlockArchiveHere(path, password, ours),
      );
      json = await Isolate.run(() => _readArchiveHere(path, unlocked));
    } else if (await File(path).length() > maxRecordsBytes) {
      throw const AppException('This file is too large to be a backup.');
    } else if (Sealer.looksSealed(start)) {
      final ours = _sealer;
      json = await Isolate.run(() async {
        try {
          return unpackRecords(
            await ours.openHere(
              await File(path).readAsBytes(),
              purpose: recordsPurpose,
            ),
          );
        } on SealBroken {
          throw _otherPhone;
        }
      });
    } else {
      try {
        json = await File(path).readAsString();
      } on FileSystemException {
        throw const AppException('This file is not a backup from this app.');
      }
    }
    final data = await Isolate.run(() => BackupData.parse(json));
    for (final row in data.attachments) {
      final name = row['stored_name'];
      if (name is! String || !AttachmentStore.isSafeName(name)) {
        throw damagedBackup;
      }
    }
    if (isArchive || !data.hasAttachments) {
      return RestoreCandidate(
        data: data,
        path: path,
        isArchive: isArchive,
        sealer: sealer,
        missingAttachments: 0,
      );
    }
    // An automatic copy: its files are in the store, unless deleted since.
    final present = [
      for (final row in data.attachments)
        if (_store.exists(row['stored_name']! as String)) row,
    ];
    return RestoreCandidate(
      data: data.withAttachmentRows(present),
      path: path,
      isArchive: false,
      missingAttachments: data.attachments.length - present.length,
    );
  }

  static const _otherPhone = AppException(
    'This automatic backup is damaged or from another phone. Only the phone '
    'that made it can open it. Use a backup that you exported.',
  );

  /// What opens the archive at [path], or null if it is not encrypted.
  static Future<Sealer?> _unlockArchiveHere(
    String path,
    String? password,
    Sealer ours,
  ) => _withArchive(path, (archive) async {
    final key = ArchiveKey.read(archive);
    if (key == null) return null;
    final passwordKey = key.password;
    if (passwordKey == null) {
      return await key.fits(ours) ? ours : throw _otherPhone;
    }
    if (password == null) throw const BackupPasswordNeeded(wrong: false);
    final sealer = await passwordKey.derive(password);
    return await key.fits(sealer)
        ? sealer
        : throw const BackupPasswordNeeded(wrong: true);
  });

  /// Returns the JSON, after comparing every attachment with its checksum.
  static Future<String> _readArchiveHere(String path, Sealer? sealer) =>
      _withArchive(path, (archive) async {
        final entry = archive.findFile(
          sealer == null ? _plainRecordsEntry : _recordsEntry,
        );
        if (entry == null) {
          throw const AppException('This file is not a backup from this app.');
        }
        if (entry.size > maxRecordsBytes) throw damagedBackup;
        final records = entry.readBytes()!;
        final json = sealer == null
            ? utf8.decode(records)
            : unpackRecords(
                await sealer.openHere(records, purpose: recordsPurpose),
              );
        for (final row in BackupData.parse(json).attachments) {
          final content = await _attachmentIn(
            archive,
            '${row['stored_name']}',
            sealer,
          );
          if ('${sha256.convert(content)}' != row['sha256']) {
            throw damagedBackup;
          }
        }
        return json;
      });

  static Future<Uint8List> _attachmentIn(
    Archive archive,
    String storedName,
    Sealer? sealer,
  ) async {
    final file = archive.findFile('$_attachmentFolder/$storedName');
    // Encryption adds less than 1 KB.
    if (file == null || file.size > DriftAttachmentRepository.maxBytes + 1024) {
      throw damagedBackup;
    }
    final bytes = file.readBytes()!;
    file.clear();
    return sealer == null
        ? bytes
        : sealer.openHere(
            bytes,
            purpose: AttachmentStore.purposeOf(storedName),
          );
  }

  /// Turns everything that a damaged file can cause into one message.
  static Future<T> _withArchive<T>(
    String path,
    Future<T> Function(Archive archive) use,
  ) async {
    final input = InputFileStream(path);
    try {
      return await use(ZipDecoder().decodeStream(input));
    } on AppException {
      rethrow;
    } on Object {
      throw damagedBackup;
    } finally {
      input.closeSync();
    }
  }

  /// Replaces everything with the contents of [candidate]. If anything fails,
  /// the current records stay as they are.
  Future<void> restore(RestoreCandidate candidate) async {
    // The candidate can be the safety copy itself, so write the new one under
    // another name and swap it in at the end.
    final newSafety = File(p.join(directory.path, 'before-restore-new.zip'));
    await _archiveTo(newSafety);
    try {
      if (candidate.isArchive) await _unpackAttachments(candidate);
      await candidate.data.restoreInto(_db, verifySettings: _settings.read);
    } on Object {
      if (newSafety.existsSync()) await newSafety.delete();
      rethrow;
    } finally {
      await _attachments.cleanUp();
    }
    await newSafety.rename(_safetyCopy.path);
    if (_plainSafetyCopy.existsSync()) await _plainSafetyCopy.delete();
  }

  Future<void> _unpackAttachments(RestoreCandidate candidate) async {
    final (path, sealer, store) = (candidate.path, candidate.sealer, _store);
    final names = _storedNames(candidate.data);
    await Isolate.run(
      () => _withArchive(path, (archive) async {
        // Destinations come from checked names, never from the archive.
        for (final name in names) {
          final content = await _attachmentIn(archive, name, sealer);
          try {
            await store.writeHere(name, content);
          } on FileSystemException {
            throw const AppException(
              'The attachments could not be saved. Check that the phone has '
              'free space. Your data was not changed.',
            );
          }
        }
      }),
    );
  }

  // ---- Data management

  /// Deletes all records, settings, attachments and automatic copies.
  Future<void> eraseEverything() async {
    await _db.transaction(() async {
      for (final table in backupTables(_db).values.toList().reversed) {
        await _db.delete(table).go();
      }
    });
    // Deleted rows stay in the file until SQLite needs their space.
    await _db.customStatement('VACUUM');
    await _attachments.cleanUp();
    await clearTemporary();
    if (directory.existsSync()) await directory.delete(recursive: true);
  }

  /// Deletes what was shared, opened or imported and is no longer needed.
  ///
  /// Encrypted exports stay for a day: the app they were shared with may
  /// still be sending them, and the user may rely on that copy.
  Future<void> clearTemporary() async {
    if (!temporary.existsSync()) return;
    final yesterday = _now().subtract(const Duration(days: 1));
    await for (final entry in temporary.list(recursive: true)) {
      if (entry is! File) continue;
      final path = p.relative(entry.path, from: temporary.path);
      // Android's own, which makes the app start faster.
      if (p.split(path).first == 'oat_primary') continue;
      try {
        if (_exportPattern.hasMatch(p.basename(path)) &&
            (await entry.lastModified()).isAfter(yesterday)) {
          continue;
        }
        await entry.delete();
      } on FileSystemException {
        // In use or gone already.
      }
    }
  }

  static final _exportPattern = RegExp(r'^backup-[0-9-]+\.zip$');
}

typedef BackupLocations = ({Directory automatic, Directory temporary});

/// Overridden in `main` with app-private folders.
final backupLocationsProvider = Provider<BackupLocations>(
  (ref) => throw StateError('backupLocationsProvider must be overridden'),
);

/// Encrypts files that stay on the phone. Overridden in `main`.
final storageSealerProvider = Provider<Sealer>(
  (ref) => throw StateError('storageSealerProvider must be overridden'),
);

final backupServiceProvider = Provider<BackupService>((ref) {
  final locations = ref.watch(backupLocationsProvider);
  return BackupService(
    database: ref.watch(databaseProvider),
    sealer: ref.watch(storageSealerProvider),
    store: ref.watch(attachmentStoreProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    directory: locations.automatic,
    temporary: locations.temporary,
    appName: ref.watch(appInfoProvider).name,
    now: ref.watch(clockProvider),
  );
});
