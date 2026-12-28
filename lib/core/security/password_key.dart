import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import 'sealer.dart';

/// Turns a password into a key with Argon2id, which makes every guess slow
/// and costly. The settings travel with the backup, so they can be raised
/// later without losing older backups.
class PasswordKey {
  const PasswordKey({
    required this.salt,
    this.memory = defaultMemory,
    this.iterations = 3,
  });

  factory PasswordKey.fresh({int memory = defaultMemory}) =>
      PasswordKey(salt: randomBytes(16), memory: memory);

  /// Throws [FormatException] for settings that no backup of this app has, so
  /// that a crafted file cannot exhaust the phone's memory.
  factory PasswordKey.fromJson(Object? json) {
    if (json
        case {
          'algorithm': 'argon2id',
          'salt': final String salt,
          'memory': final int memory,
          'iterations': final int iterations,
        }
        when memory >= 8 &&
            memory <= 256 * 1024 &&
            iterations >= 1 &&
            iterations <= 10) {
      return PasswordKey(
        salt: base64.decode(salt),
        memory: memory,
        iterations: iterations,
      );
    }
    throw const FormatException('Unknown password settings');
  }

  static const minLength = 8;

  /// In KiB.
  static const defaultMemory = 64 * 1024;

  final Uint8List salt;
  final int memory;
  final int iterations;

  Map<String, Object> toJson() => {
    'algorithm': 'argon2id',
    'salt': base64.encode(salt),
    'memory': memory,
    'iterations': iterations,
  };

  Future<Sealer> derive(String password) async {
    final (salt, memory, iterations) = (
      this.salt,
      this.memory,
      this.iterations,
    );
    return Sealer(
      await Isolate.run(() async {
        final key =
            await DartArgon2id(
              parallelism: 1,
              memory: memory,
              iterations: iterations,
              hashLength: Sealer.keyLength,
            ).deriveKey(
              secretKey: SecretKeyData(utf8.encode(password)),
              nonce: salt,
            );
        return key.extractBytes();
      }),
    );
  }
}
