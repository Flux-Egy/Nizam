import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/system_colors.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme_options.dart';
import '../../../core/time/day.dart';
import '../../prayer/domain/prayer_times.dart';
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

  Future<void> setThemeStyle(AppThemeStyle style) =>
      _update(state.copyWith(themeStyle: style));

  /// Picks a fixed accent colour, or `null` for the theme's own. Either way
  /// this turns "Material You" off, since the user chose something else.
  Future<void> setAccent(int? accent) =>
      _update(state.copyWith(accent: accent, useWallpaperColors: false));

  Future<void> setUseWallpaperColors(bool enabled) =>
      _update(state.copyWith(useWallpaperColors: enabled));

  Future<void> setFont(AppFont font) => _update(state.copyWith(font: font));

  Future<void> setReduceBlur(bool enabled) =>
      _update(state.copyWith(reduceBlur: enabled));

  Future<void> setLanguage(String code) =>
      _update(state.copyWith(languageCode: code));

  Future<void> setDisplayName(String name) =>
      _update(state.copyWith(displayName: name.trim()));

  Future<void> setTaskReminders(bool enabled) =>
      _update(state.copyWith(taskReminders: enabled));

  Future<void> setHabitReminders(bool enabled) =>
      _update(state.copyWith(habitReminders: enabled));

  Future<void> setPrayerReminders(bool enabled) =>
      _update(state.copyWith(prayerReminders: enabled));

  Future<void> setAdhkarReminders(bool enabled) =>
      _update(state.copyWith(adhkarReminders: enabled));

  Future<void> setFastingMonThuReminders(bool enabled) =>
      _update(state.copyWith(fastingMonThuReminders: enabled));

  Future<void> setFastingWhiteDayReminders(bool enabled) =>
      _update(state.copyWith(fastingWhiteDayReminders: enabled));

  Future<void> setWaterReminders(bool enabled) =>
      _update(state.copyWith(waterReminders: enabled));

  Future<void> setFajrBedtimeReminder(bool enabled) =>
      _update(state.copyWith(fajrBedtimeReminder: enabled));

  /// How many days off a streak may skip in any seven days.
  static const int maxFreezesPerWeek = 2;

  /// Marks [day] (`yyyy-MM-dd`) as a day off, or clears it. Returns false
  /// when the weekly allowance is used up.
  Future<bool> toggleFrozenDay(DateTime day) async {
    final key = dayKey(day);
    final next = {...state.frozenDays};
    if (!next.remove(key)) {
      final recent = next.where((k) {
        final gap = daysBetween(parseDayKey(k), day).abs();
        return gap < 7;
      }).length;
      if (recent >= maxFreezesPerWeek) return false;
      next.add(key);
    }
    await _update(state.copyWith(frozenDays: next));
    return true;
  }

  Future<void> setQuickAddNotification(bool enabled) =>
      _update(state.copyWith(quickAddNotification: enabled));

  Future<void> setWindDown({bool? enabled, int? minutes}) => _update(
    state.copyWith(windDownReminder: enabled, windDownMinutes: minutes),
  );

  Future<void> setKahfReminder(bool enabled) =>
      _update(state.copyWith(kahfReminder: enabled));

  Future<void> setQuietHours({
    bool? enabled,
    int? startMinutes,
    int? endMinutes,
  }) => _update(
    state.copyWith(
      quietHours: enabled,
      quietStartMinutes: startMinutes,
      quietEndMinutes: endMinutes,
    ),
  );

  /// Sets where prayer times are calculated for, and optionally the
  /// calculation method used there.
  Future<void> setPrayerLocation(
    PrayerLocation location, {
    CalculationMethod? method,
  }) => _update(
    state.copyWith(prayerLocation: location, calculationMethod: method),
  );

  Future<void> setCalculationMethod(CalculationMethod method) =>
      _update(state.copyWith(calculationMethod: method));

  Future<void> setAsrMethod(AsrMethod method) =>
      _update(state.copyWith(asrMethod: method));

  Future<void> setQuranDailyPages(int pages) =>
      _update(state.copyWith(quranDailyPages: pages.clamp(0, 604)));

  /// Sets or clears (`null` or 0) the limit for one expense category.
  Future<void> setCategoryBudget(String category, int? cents) {
    final next = {...state.categoryBudgets};
    if (cents == null || cents <= 0) {
      next.remove(category);
    } else {
      next[category] = cents;
    }
    return _update(state.copyWith(categoryBudgets: next));
  }

  /// Shows or hides one module (see `NizamModule`).
  Future<void> setModuleVisible(String module, bool visible) {
    final next = {...state.hiddenModules};
    visible ? next.remove(module) : next.add(module);
    return _update(state.copyWith(hiddenModules: next));
  }

  /// Applies any change made with [AppSettings.copyWith].
  Future<void> change(AppSettings Function(AppSettings) update) =>
      _update(update(state));

  /// Replaces everything, e.g. with the settings from a restored backup.
  Future<void> replace(AppSettings settings) => _update(settings);
}

/// How the app should look right now: the saved choices, with the wallpaper
/// accent swapped in when "Material You" is on and the phone supports it.
final themeConfigProvider = Provider<ThemeConfig>((ref) {
  final settings = ref.watch(settingsProvider);
  final wallpaper = settings.useWallpaperColors
      ? ref.watch(wallpaperAccentProvider).value
      : null;
  return ThemeConfig(
    style: settings.themeStyle,
    accent: wallpaper ?? settings.accent,
    font: settings.font,
    reduceBlur: settings.reduceBlur,
    cornerRadius: settings.cornerRadius.toDouble(),
  );
});
