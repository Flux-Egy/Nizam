import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Why a protected backup could not be opened.
enum BackupCryptoError {
  /// The password is wrong, or the file was changed after it was written.
  wrongPassword,

  /// A plain backup: there is nothing to unlock.
  notProtected,

  /// Marked as protected but the envelope is broken.
  malformed,
}

class BackupCryptoException implements Exception {
  const BackupCryptoException(this.error);

  final BackupCryptoError error;

  @override
  String toString() => 'BackupCryptoException(${error.name})';
}

/// Puts a password on a backup file, and takes it off again.
///
/// The document is sealed whole with AES-GCM, keyed from the password with
/// PBKDF2-HMAC-SHA256 and a fresh random salt. It stays a JSON file, so the
/// save dialog, the share sheet and the picker are unchanged; the contents
/// just cannot be read without the password.
///
/// The iteration count travels in the file, so a later version can ask for
/// more work without breaking the backups people already made.
abstract final class BackupCrypto {
  /// Format of the envelope itself. A plain backup is [formatVersion] 1.
  static const int protectedFormat = 2;

  /// OWASP's floor for PBKDF2-HMAC-SHA256 is far higher than a phone can do
  /// in reasonable time in pure Dart; this is the strongest setting that
  /// still unlocks in about a second on a low-end device.
  static const int iterations = 100000;

  /// Short enough to type, long enough that guessing is hopeless.
  static const int minPasswordLength = 8;

  static const String _appId = 'nizam';

  static final AesGcm _cipher = AesGcm.with256bits();

  /// Whether [text] is a password-protected backup rather than a plain one.
  ///
  /// Cheap and total: anything unreadable is reported as not protected, and
  /// the restore path turns it into the usual "not a Nizam backup" message.
  static bool isProtected(String text) {
    final decoded = _decode(text);
    return decoded != null &&
        decoded['format'] == protectedFormat &&
        decoded['protected'] is Map;
  }

  /// Seals [plainJson] under [password].
  static Future<String> seal(
    String plainJson, {
    required String password,
  }) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final nonce = List<int>.generate(12, (_) => random.nextInt(256));
    final key = await _deriveKey(password, salt, iterations);
    final box = await _cipher.encrypt(
      utf8.encode(plainJson),
      secretKey: key,
      nonce: nonce,
    );
    return const JsonEncoder.withIndent('  ').convert({
      'app': _appId,
      'format': protectedFormat,
      'protected': {
        'cipher': 'AES-GCM-256',
        'kdf': 'PBKDF2-HMAC-SHA256',
        'iterations': iterations,
        'salt': base64Encode(salt),
        'nonce': base64Encode(box.nonce),
        // Ciphertext followed by the 16-byte tag; GCM checks it on open, so
        // an edited file fails the same way a wrong password does.
        'data': base64Encode([...box.cipherText, ...box.mac.bytes]),
      },
    });
  }

  /// Returns the plain backup inside [text].
  ///
  /// Throws [BackupCryptoException] with [BackupCryptoError.wrongPassword]
  /// when the password does not open it.
  static Future<String> open(String text, {required String password}) async {
    final decoded = _decode(text);
    if (decoded == null ||
        decoded['format'] != protectedFormat ||
        decoded['protected'] is! Map) {
      throw const BackupCryptoException(BackupCryptoError.notProtected);
    }
    final protected = (decoded['protected']! as Map).cast<String, Object?>();

    final List<int> salt;
    final List<int> nonce;
    final List<int> data;
    final int rounds;
    try {
      salt = base64Decode(protected['salt']! as String);
      nonce = base64Decode(protected['nonce']! as String);
      data = base64Decode(protected['data']! as String);
      rounds = protected['iterations']! as int;
    } on Object {
      throw const BackupCryptoException(BackupCryptoError.malformed);
    }
    if (salt.isEmpty || nonce.isEmpty || data.length <= 16 || rounds <= 0) {
      throw const BackupCryptoException(BackupCryptoError.malformed);
    }

    final key = await _deriveKey(password, salt, rounds);
    final box = SecretBox(
      data.sublist(0, data.length - 16),
      nonce: nonce,
      mac: Mac(data.sublist(data.length - 16)),
    );
    try {
      final clear = await _cipher.decrypt(box, secretKey: key);
      return utf8.decode(clear);
    } on SecretBoxAuthenticationError {
      throw const BackupCryptoException(BackupCryptoError.wrongPassword);
    }
  }

  static Map<String, Object?>? _decode(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map) return decoded.cast<String, Object?>();
    } on FormatException {
      return null;
    }
    return null;
  }

  static Future<SecretKey> _deriveKey(
    String password,
    List<int> salt,
    int rounds,
  ) => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: rounds,
    bits: 256,
  ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
}
