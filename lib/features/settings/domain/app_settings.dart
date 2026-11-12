/// Which colours the app uses.
enum AppThemeMode { system, light, dark }

/// User preferences. Small and device-specific, so they live in
/// SharedPreferences rather than in the database.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.languageCode = 'ar',
    this.displayName = '',
    this.taskReminders = true,
    this.habitReminders = true,
  });

  final AppThemeMode themeMode;

  /// `ar` (Egyptian Arabic, the default) or `en`.
  final String languageCode;

  /// Optional first name used in the Home greeting.
  final String displayName;

  /// Per-module notification switches.
  final bool taskReminders;
  final bool habitReminders;

  static const List<String> supportedLanguages = ['ar', 'en'];

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? languageCode,
    String? displayName,
    bool? taskReminders,
    bool? habitReminders,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode ?? this.languageCode,
    displayName: displayName ?? this.displayName,
    taskReminders: taskReminders ?? this.taskReminders,
    habitReminders: habitReminders ?? this.habitReminders,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'languageCode': languageCode,
    'displayName': displayName,
    'taskReminders': taskReminders,
    'habitReminders': habitReminders,
  };

  /// Tolerant parser: unknown or missing values fall back to the defaults, so
  /// an old backup (or a hand-edited one) can never break the app.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const defaults = AppSettings();
    final language = json['languageCode'];
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => defaults.themeMode,
      ),
      languageCode: supportedLanguages.contains(language)
          ? language! as String
          : defaults.languageCode,
      displayName: switch (json['displayName']) {
        final String name => name,
        _ => defaults.displayName,
      },
      taskReminders: switch (json['taskReminders']) {
        final bool value => value,
        _ => defaults.taskReminders,
      },
      habitReminders: switch (json['habitReminders']) {
        final bool value => value,
        _ => defaults.habitReminders,
      },
    );
  }
}
