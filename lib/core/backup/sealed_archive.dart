import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

import '../errors/app_exception.dart';
import '../security/password_key.dart';
import '../security/sealer.dart';

const damagedBackup = AppException(
  'This backup file is damaged and cannot be read.',
);

/// The records, compressed. For the entry in an archive and for automatic
/// copies.
const recordsPurpose = 'records';

/// Far more than any real backup, and little enough to hold in memory.
const maxRecordsBytes = 200 * 1024 * 1024;

List<int> packRecords(String json) => gzip.encode(utf8.encode(json));

/// Throws a [FormatException] for more than [limit] bytes, before they are all
/// in memory.
String unpackRecords(List<int> packed, {int limit = maxRecordsBytes}) {
  final builder = BytesBuilder(copy: false);
  final sink = gzip.decoder.startChunkedConversion(_Limited(builder, limit));
  const step = 64 * 1024;
  for (var i = 0; i < packed.length; i += step) {
    final end = i + step < packed.length ? i + step : packed.length;
    sink.add(packed.sublist(i, end));
  }
  sink.close();
  return utf8.decode(builder.takeBytes());
}

class _Limited implements Sink<List<int>> {
  _Limited(this._builder, this._limit);

  final BytesBuilder _builder;
  final int _limit;

  @override
  void add(List<int> chunk) {
    if (_builder.length + chunk.length > _limit) {
      throw const FormatException('Too large');
    }
    _builder.add(chunk);
  }

  @override
  void close() {}
}

/// What `key.json` in an encrypted backup says about its key.
///
/// A backup is a ZIP whose entries are encrypted one by one, so that it never
/// has to be written unencrypted first. Someone without the key can see how
/// many attachments there are and how large, but nothing else.
class ArchiveKey {
  const ArchiveKey._(this.password, this._check);

  static const entryName = 'key.json';
  static const _format = 'sealed-backup';
  static const _version = 1;
  static const _checkPurpose = 'check';

  /// Null if the backup can only be opened on the phone that made it.
  final PasswordKey? password;
  final Uint8List _check;

  static Future<String> encode(Sealer sealer, PasswordKey? password) async =>
      jsonEncode({
        'format': _format,
        'version': _version,
        'password': password?.toJson(),
        'check': base64.encode(
          await sealer.sealHere(const [], purpose: _checkPurpose),
        ),
      });

  /// Null if [archive] is not encrypted.
  static ArchiveKey? read(Archive archive) {
    final entry = archive.findFile(entryName);
    if (entry == null) return null;
    if (entry.size > 10000) throw damagedBackup;
    try {
      final json = jsonDecode(utf8.decode(entry.readBytes()!)) as Map;
      if (json['format'] != _format) throw damagedBackup;
      if (json['version'] != _version) {
        throw const AppException(
          'This backup was made by a newer version of the app. Update the '
          'app, then try again.',
        );
      }
      final password = json['password'];
      return ArchiveKey._(
        password == null ? null : PasswordKey.fromJson(password),
        base64.decode(json['check'] as String),
      );
    } on AppException {
      rethrow;
    } on Object {
      throw damagedBackup;
    }
  }

  Future<bool> fits(Sealer sealer) async {
    try {
      await sealer.openHere(_check, purpose: _checkPurpose);
      return true;
    } on SealBroken {
      return false;
    }
  }
}
