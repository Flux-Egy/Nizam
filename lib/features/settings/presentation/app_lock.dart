import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../diary/domain/diary.dart';
import '../../diary/presentation/pin_pad.dart';

/// The whole-app lock: whether a PIN is set, and whether the app is open
/// right now. It locks again whenever the app goes to the background.
class AppLockState {
  const AppLockState({required this.hasPin, required this.unlocked});

  final bool hasPin;
  final bool unlocked;

  bool get isOpen => !hasPin || unlocked;
}

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

class AppLock extends Notifier<AppLockState> {
  static const String _hashKey = 'app_pin_hash';
  static const String _saltKey = 'app_pin_salt';

  @override
  AppLockState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppLockState(
      hasPin: prefs.getString(_hashKey) != null,
      unlocked: false,
    );
  }

  /// Opens the app if [pin] is right.
  bool unlock(String pin) {
    final prefs = ref.read(sharedPreferencesProvider);
    final hash = prefs.getString(_hashKey);
    final salt = prefs.getString(_saltKey) ?? '';
    if (hash == null || PinHasher.hash(pin, salt) == hash) {
      state = AppLockState(hasPin: state.hasPin, unlocked: true);
      return true;
    }
    return false;
  }

  void lock() => state = AppLockState(hasPin: state.hasPin, unlocked: false);

  Future<void> setPin(String pin) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final random = Random.secure();
    final salt = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_hashKey, PinHasher.hash(pin, salt));
    state = const AppLockState(hasPin: true, unlocked: true);
  }

  Future<void> removePin() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_hashKey);
    await prefs.remove(_saltKey);
    state = const AppLockState(hasPin: false, unlocked: true);
  }
}

/// The full-screen gate shown while the app is locked.
class AppLockScreen extends ConsumerWidget {
  const AppLockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Icon(
              Icons.lock_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            Expanded(
              flex: 3,
              child: PinPad(
                title: l10n.appLocked,
                onSubmit: (pin) async =>
                    ref.read(appLockProvider.notifier).unlock(pin),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Runs the set/change/remove flow for the app lock from the settings
/// screen.
Future<void> manageAppLock(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final lock = ref.read(appLockProvider);

  // Removing or changing an existing PIN asks for it first.
  if (lock.hasPin) {
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(),
          body: PinPad(
            title: l10n.appLockEnterCurrent,
            onSubmit: (pin) async {
              final ok = ref.read(appLockProvider.notifier).unlock(pin);
              if (ok && context.mounted) Navigator.of(context).pop(true);
              return ok;
            },
          ),
        ),
      ),
    );
    if (!(verified ?? false) || !context.mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: Text(l10n.appLockChange),
              onTap: () => Navigator.of(context).pop('change'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_open_rounded),
              title: Text(l10n.appLockRemove),
              onTap: () => Navigator.of(context).pop('remove'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'remove') {
      await ref.read(appLockProvider.notifier).removePin();
      messenger.showSnackBar(SnackBar(content: Text(l10n.appLockRemoved)));
      return;
    }
    if (action != 'change') return;
  }

  // Set (or change) the PIN: enter it twice.
  String? first;
  final done = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Scaffold(
          appBar: AppBar(),
          body: PinPad(
            key: ValueKey(first == null),
            title: first == null ? l10n.appLockNewPin : l10n.appLockConfirmPin,
            subtitle: l10n.appLockPinHint,
            onSubmit: (pin) async {
              if (first == null) {
                setState(() => first = pin);
                return true;
              }
              if (pin != first) {
                setState(() => first = null);
                return false;
              }
              await ref.read(appLockProvider.notifier).setPin(pin);
              if (context.mounted) Navigator.of(context).pop(true);
              return true;
            },
          ),
        ),
      ),
    ),
  );
  if (done ?? false) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.appLockSet)));
  }
}
