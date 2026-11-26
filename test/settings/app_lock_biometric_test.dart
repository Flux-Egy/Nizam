import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/platform/biometric_auth.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/features/settings/presentation/app_lock.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBiometric implements BiometricAuth {
  _FakeBiometric({this.available = true, this.passes = true});
  final bool available;
  final bool passes;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return passes;
  }
}

Future<(ProviderContainer, _FakeBiometric)> _setup({
  bool available = true,
  bool passes = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final fake = _FakeBiometric(available: available, passes: passes);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      biometricAuthProvider.overrideWithValue(fake),
    ],
  );
  addTearDown(container.dispose);
  return (container, fake);
}

void main() {
  test('biometric needs a PIN and an enrolled fingerprint', () async {
    final (c, _) = await _setup();
    final lock = c.read(appLockProvider.notifier);
    expect(await lock.setBiometric(true), isFalse);
    await lock.setPin('1234');
    expect(await lock.setBiometric(true), isTrue);
    expect(c.read(appLockProvider).biometric, isTrue);
  });

  test('no enrolled fingerprint keeps it off', () async {
    final (c, _) = await _setup(available: false);
    final lock = c.read(appLockProvider.notifier);
    await lock.setPin('1234');
    expect(await lock.setBiometric(true), isFalse);
    expect(c.read(appLockProvider).biometric, isFalse);
  });

  test('a passed prompt opens the app, a failed one does not', () async {
    final (c, _) = await _setup();
    final lock = c.read(appLockProvider.notifier);
    await lock.setPin('1234');
    await lock.setBiometric(true);
    lock.lock();
    expect(c.read(appLockProvider).isOpen, isFalse);
    expect(await lock.unlockWithBiometric('r'), isTrue);
    expect(c.read(appLockProvider).isOpen, isTrue);
  });

  test('a failed prompt leaves it locked and the PIN still works', () async {
    final (c, fake) = await _setup(passes: false);
    final lock = c.read(appLockProvider.notifier);
    await lock.setPin('1234');
    await lock.setBiometric(true);
    lock.lock();
    expect(await lock.unlockWithBiometric('r'), isFalse);
    expect(fake.prompts, 1);
    expect(c.read(appLockProvider).isOpen, isFalse);
    expect(lock.unlock('1234'), isTrue);
  });

  test('removing the PIN also turns biometric off', () async {
    final (c, _) = await _setup();
    final lock = c.read(appLockProvider.notifier);
    await lock.setPin('1234');
    await lock.setBiometric(true);
    await lock.removePin();
    expect(c.read(appLockProvider).biometric, isFalse);
  });
}
