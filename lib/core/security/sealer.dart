import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

/// The data was sealed with another key or for another purpose, or it was
/// changed since.
class SealBroken implements Exception {
  const SealBroken();
}

/// 32 bytes from [key] that serve one [purpose] only.
Future<Uint8List> deriveKey(
  List<int> key, {
  required String purpose,
  List<int> salt = const [],
}) async {
  final derived =
      await DartHkdf(
        hmac: DartHmac.sha256(),
        outputLength: Sealer.keyLength,
      ).deriveKey(
        secretKey: SecretKeyData(key),
        nonce: salt,
        info: utf8.encode(purpose),
      );
  return Uint8List.fromList(await derived.extractBytes());
}

Uint8List randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList([
    for (var i = 0; i < length; i++) random.nextInt(256),
  ]);
}

/// Encrypts data so that any change to it is noticed.
///
/// Layout: magic (8 bytes), salt (32), ChaCha20-Poly1305 ciphertext, tag (16).
/// Every sealed item has its own key, derived with HKDF-SHA256 from the
/// sealer's key, the random salt and the purpose. A key never encrypts twice,
/// so a fixed nonce is safe. Because the purpose is part of the key, one
/// sealed item cannot be passed off as another.
class Sealer {
  Sealer(List<int> key) : _key = Uint8List.fromList(key) {
    if (key.length != keyLength) throw ArgumentError('Wrong key length');
  }

  static const keyLength = 32;
  static const _saltLength = 32;
  static const _tagLength = 16;
  static final _magic = ascii.encode('SEALED01');
  static final _overhead = _magic.length + _saltLength + _tagLength;

  final Uint8List _key;

  static bool looksSealed(List<int> start) {
    if (start.length < _magic.length) return false;
    for (var i = 0; i < _magic.length; i++) {
      if (start[i] != _magic[i]) return false;
    }
    return true;
  }

  /// Like [sealHere], without holding up the user interface.
  Future<Uint8List> seal(Uint8List data, {required String purpose}) =>
      Isolate.run(() => sealHere(data, purpose: purpose));

  Future<Uint8List> open(Uint8List sealed, {required String purpose}) =>
      Isolate.run(() => openHere(sealed, purpose: purpose));

  Future<Uint8List> sealHere(List<int> data, {required String purpose}) async {
    final salt = randomBytes(_saltLength);
    final box = await _cipher.encrypt(
      data,
      secretKey: SecretKeyData(
        await deriveKey(_key, purpose: purpose, salt: salt),
      ),
      nonce: _nonce,
      aad: _magic,
    );
    return (BytesBuilder(copy: false)
          ..add(_magic)
          ..add(salt)
          ..add(box.cipherText)
          ..add(box.mac.bytes))
        .takeBytes();
  }

  /// Throws [SealBroken] if [sealed] is not exactly what [sealHere] returned
  /// for the same key and [purpose].
  Future<Uint8List> openHere(
    Uint8List sealed, {
    required String purpose,
  }) async {
    if (sealed.length < _overhead || !looksSealed(sealed)) {
      throw const SealBroken();
    }
    final body = _magic.length + _saltLength;
    final end = sealed.length - _tagLength;
    final salt = Uint8List.sublistView(sealed, _magic.length, body);
    try {
      final data = await _cipher.decrypt(
        SecretBox(
          Uint8List.sublistView(sealed, body, end),
          nonce: _nonce,
          mac: Mac(Uint8List.sublistView(sealed, end)),
        ),
        secretKey: SecretKeyData(
          await deriveKey(_key, purpose: purpose, salt: salt),
        ),
        aad: _magic,
      );
      return data is Uint8List ? data : Uint8List.fromList(data);
    } on SecretBoxAuthenticationError {
      throw const SealBroken();
    }
  }

  static final _cipher = DartChacha20.poly1305Aead();
  static final _nonce = Uint8List(12);
}
