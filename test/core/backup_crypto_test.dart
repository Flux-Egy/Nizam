import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/backup/backup_crypto.dart';

const _plain = '{"app":"nizam","format":1,"tables":{"tasks":[]}}';
const _password = 'لادا-كلمة-سر-طويلة';

void main() {
  test('a sealed backup opens with the same password and nothing else', () async {
    final sealed = await BackupCrypto.seal(_plain, password: _password);

    expect(BackupCrypto.isProtected(sealed), isTrue);
    expect(await BackupCrypto.open(sealed, password: _password), _plain);
    await expectLater(
      BackupCrypto.open(sealed, password: 'not the password'),
      throwsA(
        isA<BackupCryptoException>().having(
          (e) => e.error,
          'error',
          BackupCryptoError.wrongPassword,
        ),
      ),
    );
  });

  test('the sealed file hides the contents and the password', () async {
    final sealed = await BackupCrypto.seal(_plain, password: _password);
    expect(sealed.contains('tables'), isFalse);
    expect(sealed.contains(_password), isFalse);
    // Still a JSON document, so the picker and share sheet keep working.
    expect(jsonDecode(sealed), isA<Map<String, Object?>>());
  });

  test('two backups of the same data are different files', () async {
    final a = await BackupCrypto.seal(_plain, password: _password);
    final b = await BackupCrypto.seal(_plain, password: _password);
    expect(a, isNot(b));
  });

  test('an edited file is refused instead of restored', () async {
    final sealed = await BackupCrypto.seal(_plain, password: _password);
    final decoded = jsonDecode(sealed) as Map<String, Object?>;
    final protected = (decoded['protected']! as Map).cast<String, Object?>();
    final data = base64Decode(protected['data']! as String);
    data[0] = data[0] ^ 0x01;
    protected['data'] = base64Encode(data);

    await expectLater(
      BackupCrypto.open(jsonEncode(decoded), password: _password),
      throwsA(
        isA<BackupCryptoException>().having(
          (e) => e.error,
          'error',
          BackupCryptoError.wrongPassword,
        ),
      ),
    );
  });

  test('a plain backup is not treated as protected', () async {
    expect(BackupCrypto.isProtected(_plain), isFalse);
    await expectLater(
      BackupCrypto.open(_plain, password: _password),
      throwsA(
        isA<BackupCryptoException>().having(
          (e) => e.error,
          'error',
          BackupCryptoError.notProtected,
        ),
      ),
    );
  });

  test('a broken envelope says so instead of guessing', () async {
    const broken = '{"app":"nizam","format":2,"protected":{"salt":"!!"}}';
    expect(BackupCrypto.isProtected(broken), isTrue);
    await expectLater(
      BackupCrypto.open(broken, password: _password),
      throwsA(isA<BackupCryptoException>()),
    );
    expect(BackupCrypto.isProtected('not json at all'), isFalse);
  });
}
