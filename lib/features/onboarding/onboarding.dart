import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Whether the first-run setup has been finished (or skipped).
final onboardingDoneProvider = NotifierProvider<OnboardingDone, bool>(
  OnboardingDone.new,
);

class OnboardingDone extends Notifier<bool> {
  static const String key = 'onboarding_done';

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(key) ?? false;

  Future<void> finish() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(key, true);
  }
}
