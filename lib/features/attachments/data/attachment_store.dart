import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/security/sealer.dart';

/// The app-private folder that holds attachment files, all encrypted.
class AttachmentStore {
  AttachmentStore(this.directory, this._sealer);

  final Directory directory;
  final Sealer _sealer;

  // Names the app generates: an id and an optional short extension. Anything
  // else, such as a path from a crafted backup, is refused.
  static final _safeName = RegExp(r'^[0-9a-f-]{36}(\.[a-z0-9]{1,10})?$');

  // No safe name can end like this, so the two kinds of file cannot be mixed
  // up, whatever the user attaches.
  static const _suffix = '-sealed';
  static const _partial = '.part';

  static bool isSafeName(String name) => _safeName.hasMatch(name);

  static String storedNameFor(String id, String fileName) {
    final extension = p.extension(fileName).toLowerCase();
    final name = '$id$extension';
    return isSafeName(name) ? name : id;
  }

  /// Ties the encrypted content to its name.
  static String purposeOf(String storedName) => 'attachment/$storedName';

  /// The encrypted file for [storedName].
  File sealedFile(String storedName) =>
      File('${_plainFile(storedName).path}$_suffix');

  /// Where versions before 0.4.0 kept the file, unencrypted.
  File _plainFile(String storedName) {
    if (!isSafeName(storedName)) {
      throw ArgumentError.value(storedName, 'storedName', 'Unsafe name');
    }
    return File(p.join(directory.path, storedName));
  }

  bool exists(String storedName) =>
      sealedFile(storedName).existsSync() ||
      _plainFile(storedName).existsSync();

  /// Encrypts and stores [bytes], returning their size and checksum. They
  /// are never written unencrypted. A failed write leaves nothing behind.
  Future<({int size, String sha256})> write(
    String storedName,
    Stream<List<int>> bytes, {
    int? maxBytes,
  }) async {
    final builder = BytesBuilder();
    await for (final chunk in bytes) {
      builder.add(chunk);
      if (maxBytes != null && builder.length > maxBytes) {
        throw const FileSystemException('File is too large');
      }
    }
    final data = builder.takeBytes();
    final digest = await Isolate.run(() async {
      await writeHere(storedName, data);
      return '${sha256.convert(data)}';
    });
    return (size: data.length, sha256: digest);
  }

  /// Like [write], but in the current isolate. For use in another one.
  Future<void> writeHere(String storedName, Uint8List data) async {
    final target = sealedFile(storedName).path;
    final sealed = await _sealer.sealHere(data, purpose: purposeOf(storedName));
    directory.createSync(recursive: true);
    final partial = File('$target$_partial');
    try {
      partial
        ..writeAsBytesSync(sealed, flush: true)
        ..renameSync(target);
    } on Object {
      if (partial.existsSync()) partial.deleteSync();
      rethrow;
    }
  }

  /// The decrypted content. Throws [FileSystemException] if there is no such
  /// file, and [SealBroken] if it was changed outside the app.
  Future<Uint8List> read(String storedName) async {
    final sealed = sealedFile(storedName);
    if (!sealed.existsSync()) {
      try {
        return await _plainFile(storedName).readAsBytes();
      } on FileSystemException {
        // sealLegacyFiles may have replaced it just now.
        if (!sealed.existsSync()) rethrow;
      }
    }
    final (path, sealer) = (sealed.path, _sealer);
    return Isolate.run(
      () async => sealer.openHere(
        await File(path).readAsBytes(),
        purpose: purposeOf(storedName),
      ),
    );
  }

  /// The content as it lies in storage, encrypted with this store's key. In
  /// the current isolate.
  Future<Uint8List> readSealedHere(String storedName) async {
    final sealed = sealedFile(storedName);
    if (sealed.existsSync()) return sealed.readAsBytes();
    return _sealer.sealHere(
      await read(storedName),
      purpose: purposeOf(storedName),
    );
  }

  /// Encrypts files from versions before 0.4.0. An unencrypted file is
  /// deleted only after its encrypted copy was read back from storage.
  Future<void> sealLegacyFiles() async {
    if (!directory.existsSync()) return;
    final names = [
      await for (final entry in directory.list())
        if (entry is File && isSafeName(p.basename(entry.path)))
          p.basename(entry.path),
    ];
    for (final name in names) {
      try {
        await Isolate.run(() async {
          final plain = _plainFile(name);
          final data = plain.readAsBytesSync();
          await writeHere(name, data);
          final stored = await _sealer.openHere(
            sealedFile(name).readAsBytesSync(),
            purpose: purposeOf(name),
          );
          if (sha256.convert(stored) == sha256.convert(data)) {
            plain.deleteSync();
          }
        });
      } on Object {
        // Deleted meanwhile, or no space. It stays readable, and the next
        // start tries again.
      }
    }
  }

  /// Deletes files that no record refers to: leftovers of deleted records and
  /// interrupted writes.
  Future<void> deleteAllExcept(Set<String> storedNames) async {
    if (!directory.existsSync()) return;
    await for (final entry in directory.list()) {
      if (entry is File && !storedNames.contains(_storedNameOf(entry))) {
        try {
          await entry.delete();
        } on PathNotFoundException {
          // sealLegacyFiles was faster.
        }
      }
    }
  }

  static String _storedNameOf(File file) {
    var name = p.basename(file.path);
    for (final suffix in [_partial, _suffix]) {
      if (name.endsWith(suffix)) {
        name = name.substring(0, name.length - suffix.length);
      }
    }
    return name;
  }
}

/// Overridden in `main` with the app-private directory.
final attachmentStoreProvider = Provider<AttachmentStore>(
  (ref) => throw StateError('attachmentStoreProvider must be overridden'),
);
