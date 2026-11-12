import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/// The current [AppSettings]. Widgets watch this to rebuild when, say, the
/// theme changes; every change is written straight to disk.
final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setLanguage(String code) =>
      _update(state.copyWith(languageCode: code));

  Future<void> setDisplayName(String name) =>
      _update(state.copyWith(displayName: name.trim()));

  Future<void> setTaskReminders(bool enabled) =>
      _update(state.copyWith(taskReminders: enabled));

  Future<void> setHabitReminders(bool enabled) =>
      _update(state.copyWith(habitReminders: enabled));

  /// Replaces everything, e.g. with the settings from a restored backup.
  Future<void> replace(AppSettings settings) => _update(settings);
}
