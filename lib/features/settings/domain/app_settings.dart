import '../../../core/theme/theme_options.dart';
import '../../prayer/domain/prayer_times.dart';

/// Marker used by [AppSettings.copyWith] to tell "leave unchanged" apart
/// from "set to null".
const Object _unset = Object();

/// User preferences. Small and device-specific, so they live in
/// SharedPreferences rather than in the database.
class AppSettings {
  const AppSettings({
    this.themeStyle = AppThemeStyle.system,
    this.accent,
    this.useWallpaperColors = false,
    this.font = AppFont.cairo,
    this.reduceBlur = false,
    this.languageCode = 'ar',
    this.displayName = '',
    this.taskReminders = true,
    this.habitReminders = true,
    this.prayerReminders = true,
    this.adhkarReminders = true,
    this.prayerLocation,
    this.calculationMethod = CalculationMethod.egyptian,
    this.asrMethod = AsrMethod.standard,
    this.quranDailyPages = 0,
  });

  /// Which look the app uses.
  final AppThemeStyle themeStyle;

  /// ARGB accent colour picked by the user; `null` = the theme's own.
  final int? accent;

  /// "Material You": take the accent from the phone's wallpaper
  /// (Android 12+). Wins over [accent] when the phone supports it.
  final bool useWallpaperColors;

  final AppFont font;

  /// Switches off the Glass theme's live blur, for slower phones.
  final bool reduceBlur;

  /// `ar` (Egyptian Arabic, the default) or `en`.
  final String languageCode;

  /// Optional first name used in the Home greeting.
  final String displayName;

  /// Per-module notification switches.
  final bool taskReminders;
  final bool habitReminders;
  final bool prayerReminders;

  /// Morning and evening adhkar reminders (after Fajr and after Asr).
  final bool adhkarReminders;

  /// Where prayer times are calculated for; `null` until the user picks a
  /// city or uses their location. Prayers only count towards the life score
  /// once this is set.
  final PrayerLocation? prayerLocation;
  final CalculationMethod calculationMethod;
  final AsrMethod asrMethod;

  /// Daily Quran reading goal in mushaf pages; 0 = no goal.
  final int quranDailyPages;

  static const List<String> supportedLanguages = ['ar', 'en'];

  AppSettings copyWith({
    AppThemeStyle? themeStyle,
    Object? accent = _unset,
    bool? useWallpaperColors,
    AppFont? font,
    bool? reduceBlur,
    String? languageCode,
    String? displayName,
    bool? taskReminders,
    bool? habitReminders,
    bool? prayerReminders,
    bool? adhkarReminders,
    Object? prayerLocation = _unset,
    CalculationMethod? calculationMethod,
    AsrMethod? asrMethod,
    int? quranDailyPages,
  }) => AppSettings(
    themeStyle: themeStyle ?? this.themeStyle,
    accent: identical(accent, _unset) ? this.accent : accent as int?,
    useWallpaperColors: useWallpaperColors ?? this.useWallpaperColors,
    font: font ?? this.font,
    reduceBlur: reduceBlur ?? this.reduceBlur,
    languageCode: languageCode ?? this.languageCode,
    displayName: displayName ?? this.displayName,
    taskReminders: taskReminders ?? this.taskReminders,
    habitReminders: habitReminders ?? this.habitReminders,
    prayerReminders: prayerReminders ?? this.prayerReminders,
    adhkarReminders: adhkarReminders ?? this.adhkarReminders,
    prayerLocation: identical(prayerLocation, _unset)
        ? this.prayerLocation
        : prayerLocation as PrayerLocation?,
    calculationMethod: calculationMethod ?? this.calculationMethod,
    asrMethod: asrMethod ?? this.asrMethod,
    quranDailyPages: quranDailyPages ?? this.quranDailyPages,
  );

  Map<String, Object?> toJson() => {
    'themeStyle': themeStyle.name,
    'accent': accent,
    'useWallpaperColors': useWallpaperColors,
    'font': font.name,
    'reduceBlur': reduceBlur,
    'languageCode': languageCode,
    'displayName': displayName,
    'taskReminders': taskReminders,
    'habitReminders': habitReminders,
    'prayerReminders': prayerReminders,
    'adhkarReminders': adhkarReminders,
    'prayerLocation': prayerLocation?.toJson(),
    'calculationMethod': calculationMethod.name,
    'asrMethod': asrMethod.name,
    'quranDailyPages': quranDailyPages,
  };

  /// Tolerant parser: unknown or missing values fall back to the defaults, so
  /// an old backup (or a hand-edited one) can never break the app.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const defaults = AppSettings();
    final language = json['languageCode'];
    bool flag(String key, bool fallback) => switch (json[key]) {
      final bool value => value,
      _ => fallback,
    };
    return AppSettings(
      themeStyle: _parseStyle(json),
      accent: switch (json['accent']) {
        final int value => value,
        _ => null,
      },
      useWallpaperColors: flag(
        'useWallpaperColors',
        defaults.useWallpaperColors,
      ),
      font: AppFont.values.firstWhere(
        (f) => f.name == json['font'],
        orElse: () => defaults.font,
      ),
      reduceBlur: flag('reduceBlur', defaults.reduceBlur),
      languageCode: supportedLanguages.contains(language)
          ? language! as String
          : defaults.languageCode,
      displayName: switch (json['displayName']) {
        final String name => name,
        _ => defaults.displayName,
      },
      taskReminders: flag('taskReminders', defaults.taskReminders),
      habitReminders: flag('habitReminders', defaults.habitReminders),
      prayerReminders: flag('prayerReminders', defaults.prayerReminders),
      adhkarReminders: flag('adhkarReminders', defaults.adhkarReminders),
      prayerLocation: PrayerLocation.fromJson(json['prayerLocation']),
      calculationMethod: CalculationMethod.values.firstWhere(
        (m) => m.name == json['calculationMethod'],
        orElse: () => defaults.calculationMethod,
      ),
      asrMethod: AsrMethod.values.firstWhere(
        (m) => m.name == json['asrMethod'],
        orElse: () => defaults.asrMethod,
      ),
      quranDailyPages: switch (json['quranDailyPages']) {
        final int pages when pages >= 0 && pages <= 604 => pages,
        _ => defaults.quranDailyPages,
      },
    );
  }

  static AppThemeStyle _parseStyle(Map<String, Object?> json) {
    for (final style in AppThemeStyle.values) {
      if (style.name == json['themeStyle']) return style;
    }
    // Settings saved before the theme picker existed only knew
    // system / light / dark.
    return switch (json['themeMode']) {
      'light' => AppThemeStyle.classicLight,
      'dark' => AppThemeStyle.classicDark,
      _ => AppThemeStyle.system,
    };
  }
}
