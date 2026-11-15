import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/diary_repository.dart';
import '../domain/diary.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => DiaryRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final diaryEntriesProvider = StreamProvider<List<DiaryEntry>>(
  (ref) => ref.watch(diaryRepositoryProvider).watchEntries(),
);

/// The diary lock: whether a PIN is set, and whether the diary is open
/// right now. It locks again whenever the app goes to the background.
class DiaryLockState {
  const DiaryLockState({required this.hasPin, required this.unlocked});

  final bool hasPin;
  final bool unlocked;

  bool get isOpen => !hasPin || unlocked;
}

final diaryLockProvider = NotifierProvider<DiaryLock, DiaryLockState>(
  DiaryLock.new,
);

class DiaryLock extends Notifier<DiaryLockState> {
  static const String _hashKey = 'diary_pin_hash';
  static const String _saltKey = 'diary_pin_salt';

  @override
  DiaryLockState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DiaryLockState(
      hasPin: prefs.getString(_hashKey) != null,
      unlocked: false,
    );
  }

  /// Opens the diary if [pin] is right.
  bool unlock(String pin) {
    final prefs = ref.read(sharedPreferencesProvider);
    final hash = prefs.getString(_hashKey);
    final salt = prefs.getString(_saltKey) ?? '';
    if (hash == null || PinHasher.hash(pin, salt) == hash) {
      state = DiaryLockState(hasPin: state.hasPin, unlocked: true);
      return true;
    }
    return false;
  }

  void lock() => state = DiaryLockState(hasPin: state.hasPin, unlocked: false);

  Future<void> setPin(String pin) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final random = Random.secure();
    final salt = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_hashKey, PinHasher.hash(pin, salt));
    state = const DiaryLockState(hasPin: true, unlocked: true);
  }

  Future<void> removePin() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_hashKey);
    await prefs.remove(_saltKey);
    state = const DiaryLockState(hasPin: false, unlocked: true);
  }
}
