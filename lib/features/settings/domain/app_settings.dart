import '../../../core/theme/theme_options.dart';
import '../../prayer/domain/prayer_times.dart';

/// Marker used by [AppSettings.copyWith] to tell "leave unchanged" apart
/// from "set to null".
const Object _unset = Object();

/// How the money section's budget works: a monthly limit (the classic
/// behaviour), a weekly one, or no budget at all.
enum BudgetMode { monthly, weekly, none }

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
    this.fastingMonThuReminders = true,
    this.fastingWhiteDayReminders = true,
    this.waterReminders = true,
    this.fajrBedtimeReminder = false,
    this.prayerLocation,
    this.calculationMethod = CalculationMethod.egyptian,
    this.asrMethod = AsrMethod.standard,
    this.quranDailyPages = 0,
    this.studyDailyMinutes = 0,
    this.waterTargetGlasses = 0,
    this.calorieTarget = 0,
    this.proteinTarget = 0,
    this.focusMinutes = 25,
    this.breakMinutes = 5,
    this.dayStartMinutes = 7 * 60,
    this.dayEndMinutes = 23 * 60,
    this.dailyReview = false,
    this.dailyReviewMinutes = 21 * 60 + 30,
    this.quranReaderMode = 1,
    this.quranFontSize = 26,
    this.cornerRadius = 22,
    this.textScalePercent = 100,
    this.reduceMotion = false,
    this.heightCm = 0,
    this.birthYear = 0,
    this.sexIndex = 0,
    this.weightGoalIndex = 0,
    this.carbTarget = 0,
    this.fatTarget = 0,
    this.activityTargetMinutes = 0,
    this.stepGoal = 8000,
    this.stepSource = 0,
    this.hiddenHomeCards = const {},
    this.quietHours = false,
    this.quietStartMinutes = 23 * 60,
    this.quietEndMinutes = 6 * 60,
    this.kahfReminder = false,
    this.quickAddNotification = false,
    this.windDownReminder = false,
    this.windDownMinutes = 22 * 60,
    this.frozenDays = const {},
    this.recoveryEnabled = true,
    this.recoveryNightReminder = false,
    this.recoveryReminderMinutes = 22 * 60 + 30,
    this.moneyEnabled = true,
    this.budgetMode = BudgetMode.monthly,
    this.weeklyBudgetCents = 0,
    this.weekStartDay = DateTime.saturday,
    this.categoryBudgets = const {},
    this.moneyShowBudget = true,
    this.moneyShowChart = true,
    this.moneyShowGoals = true,
    this.moneyShowDebts = true,
    this.moneyShowRecent = true,
    this.hiddenModules = const {},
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

  /// Reminders for the voluntary fasts: Mondays and Thursdays, and the
  /// three "white days" (13-15 of each hijri month).
  final bool fastingMonThuReminders;
  final bool fastingWhiteDayReminders;

  /// Nudges through the day while you are behind on the water target.
  final bool waterReminders;

  /// A bedtime reminder set from tomorrow's Fajr, so you sleep early enough
  /// to wake up for it. Off by default.
  final bool fajrBedtimeReminder;

  /// Where prayer times are calculated for; `null` until the user picks a
  /// city or uses their location. Prayers only count towards the life score
  /// once this is set.
  final PrayerLocation? prayerLocation;
  final CalculationMethod calculationMethod;
  final AsrMethod asrMethod;

  /// Daily Quran reading goal in mushaf pages; 0 = no goal.
  final int quranDailyPages;

  /// Daily study goal in minutes; 0 = none (then study does not count
  /// towards the life score).
  final int studyDailyMinutes;

  /// Daily water target in glasses; 0 = not tracked in the score.
  final int waterTargetGlasses;

  /// Daily calorie target; 0 = none.
  final int calorieTarget;

  /// Daily protein target in grams; 0 = none.
  final int proteinTarget;

  /// Length of a focus session on the study timer.
  final int focusMinutes;

  /// Length of the break after it.
  final int breakMinutes;

  /// When the planner may start scheduling, minutes after midnight.
  final int dayStartMinutes;

  /// When the planner stops scheduling, minutes after midnight.
  final int dayEndMinutes;

  /// An evening notification to review the day.
  final bool dailyReview;

  /// When the daily review notification fires.
  final int dailyReviewMinutes;

  /// Mushaf reading mode: 0 Arabic only, 1 Arabic with English, 2 English.
  final int quranReaderMode;

  /// Mushaf Arabic font size in logical pixels.
  final int quranFontSize;

  /// Card corner radius: 12 (sharp), 22 (rounded) or 30 (extra round).
  final int cornerRadius;

  /// Text size, as a percentage of the phone's own setting.
  final int textScalePercent;

  /// Shorter, simpler animations.
  final bool reduceMotion;

  /// Height in centimetres; 0 = not set.
  final int heightCm;

  /// Year of birth, for the metabolic rate; 0 = not set.
  final int birthYear;

  /// 0 not set, 1 male, 2 female (see `Sex`).
  final int sexIndex;

  /// 0 maintain, 1 lose, 2 gain (see `WeightGoal`).
  final int weightGoalIndex;

  /// Daily carbohydrate target in grams; 0 = none.
  final int carbTarget;

  /// Daily fat target in grams; 0 = none.
  final int fatTarget;

  /// Daily minutes of activity (workouts and activities); 0 = none.
  final int activityTargetMinutes;

  /// Daily step goal.
  final int stepGoal;

  /// Where steps come from: 0 not set up, 1 Health Connect (phone and
  /// smartwatch apps), 2 the phone's step sensor.
  final int stepSource;

  /// Home cards the user switched off (see `HomeCard`).
  final Set<String> hiddenHomeCards;

  /// Quiet hours: reminders that fall inside the window arrive silently
  /// (no sound or vibration). Prayer alerts are never silenced.
  final bool quietHours;

  /// Start of the quiet window, in minutes after midnight.
  final int quietStartMinutes;

  /// End of the quiet window, in minutes after midnight.
  final int quietEndMinutes;

  /// A Friday morning reminder to read Surat Al-Kahf.
  final bool kahfReminder;

  /// A persistent notification with a text box that adds a task.
  final bool quickAddNotification;

  /// A nightly reminder to start the wind-down routine.
  final bool windDownReminder;
  final int windDownMinutes;

  /// Days (`yyyy-MM-dd`) marked as a day off. Habit streaks skip them
  /// instead of breaking.
  final Set<String> frozenDays;

  /// Master switch for the whole money section. Off hides its entry points
  /// without deleting any data.
  /// The recovery section on the Home shortcuts and its own page.
  final bool recoveryEnabled;

  /// A daily nudge at the hour his own log says is riskiest.
  final bool recoveryNightReminder;

  /// Where that nudge fires before there is enough log to pick an hour.
  final int recoveryReminderMinutes;

  final bool moneyEnabled;

  /// Whether the money budget is monthly (the classic behaviour), weekly or
  /// off. With [BudgetMode.none] the budget card and its progress bars are
  /// hidden.
  final BudgetMode budgetMode;

  /// The weekly budget in piastres, used when [budgetMode] is weekly;
  /// 0 = not set. Monthly budgets live in the database instead.
  final int weeklyBudgetCents;

  /// The day a budget week starts on (`DateTime.weekday`: Monday = 1 …
  /// Sunday = 7). Saturday is the Egyptian default.
  final int weekStartDay;

  /// Optional per-category spending limits in piastres, keyed by
  /// `ExpenseCategory.name`; only categories with a limit are present.
  final Map<String, int> categoryBudgets;

  /// Which cards the money screen shows.
  final bool moneyShowBudget;
  final bool moneyShowChart;
  final bool moneyShowGoals;
  final bool moneyShowDebts;
  final bool moneyShowRecent;

  /// Modules (see `NizamModule`) the user switched off on the Sections
  /// settings page. Money has its own [moneyEnabled] switch instead.
  final Set<String> hiddenModules;

  /// Whether [minutesOfDay] falls inside the quiet window. The window may
  /// wrap past midnight (23:00 to 06:00).
  bool isQuietAt(int minutesOfDay) {
    if (!quietHours || quietStartMinutes == quietEndMinutes) return false;
    if (quietStartMinutes < quietEndMinutes) {
      return minutesOfDay >= quietStartMinutes && minutesOfDay < quietEndMinutes;
    }
    return minutesOfDay >= quietStartMinutes || minutesOfDay < quietEndMinutes;
  }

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
    bool? fastingMonThuReminders,
    bool? fastingWhiteDayReminders,
    bool? waterReminders,
    bool? fajrBedtimeReminder,
    Object? prayerLocation = _unset,
    CalculationMethod? calculationMethod,
    AsrMethod? asrMethod,
    int? quranDailyPages,
    int? studyDailyMinutes,
    int? waterTargetGlasses,
    int? calorieTarget,
    int? proteinTarget,
    int? focusMinutes,
    int? breakMinutes,
    int? dayStartMinutes,
    int? dayEndMinutes,
    bool? dailyReview,
    int? dailyReviewMinutes,
    int? quranReaderMode,
    int? quranFontSize,
    int? cornerRadius,
    int? textScalePercent,
    bool? reduceMotion,
    int? heightCm,
    int? birthYear,
    int? sexIndex,
    int? weightGoalIndex,
    int? carbTarget,
    int? fatTarget,
    int? activityTargetMinutes,
    int? stepGoal,
    int? stepSource,
    Set<String>? hiddenHomeCards,
    bool? quietHours,
    int? quietStartMinutes,
    int? quietEndMinutes,
    bool? kahfReminder,
    bool? quickAddNotification,
    bool? windDownReminder,
    int? windDownMinutes,
    Set<String>? frozenDays,
    bool? recoveryEnabled,
    bool? recoveryNightReminder,
    int? recoveryReminderMinutes,
    bool? moneyEnabled,
    BudgetMode? budgetMode,
    int? weeklyBudgetCents,
    int? weekStartDay,
    Map<String, int>? categoryBudgets,
    bool? moneyShowBudget,
    bool? moneyShowChart,
    bool? moneyShowGoals,
    bool? moneyShowDebts,
    bool? moneyShowRecent,
    Set<String>? hiddenModules,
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
    fastingMonThuReminders:
        fastingMonThuReminders ?? this.fastingMonThuReminders,
    fastingWhiteDayReminders:
        fastingWhiteDayReminders ?? this.fastingWhiteDayReminders,
    waterReminders: waterReminders ?? this.waterReminders,
    fajrBedtimeReminder: fajrBedtimeReminder ?? this.fajrBedtimeReminder,
    prayerLocation: identical(prayerLocation, _unset)
        ? this.prayerLocation
        : prayerLocation as PrayerLocation?,
    calculationMethod: calculationMethod ?? this.calculationMethod,
    asrMethod: asrMethod ?? this.asrMethod,
    quranDailyPages: quranDailyPages ?? this.quranDailyPages,
    studyDailyMinutes: studyDailyMinutes ?? this.studyDailyMinutes,
    waterTargetGlasses: waterTargetGlasses ?? this.waterTargetGlasses,
    calorieTarget: calorieTarget ?? this.calorieTarget,
    proteinTarget: proteinTarget ?? this.proteinTarget,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    breakMinutes: breakMinutes ?? this.breakMinutes,
    dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
    dayEndMinutes: dayEndMinutes ?? this.dayEndMinutes,
    dailyReview: dailyReview ?? this.dailyReview,
    dailyReviewMinutes: dailyReviewMinutes ?? this.dailyReviewMinutes,
    quranReaderMode: quranReaderMode ?? this.quranReaderMode,
    quranFontSize: quranFontSize ?? this.quranFontSize,
    cornerRadius: cornerRadius ?? this.cornerRadius,
    textScalePercent: textScalePercent ?? this.textScalePercent,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    heightCm: heightCm ?? this.heightCm,
    birthYear: birthYear ?? this.birthYear,
    sexIndex: sexIndex ?? this.sexIndex,
    weightGoalIndex: weightGoalIndex ?? this.weightGoalIndex,
    carbTarget: carbTarget ?? this.carbTarget,
    fatTarget: fatTarget ?? this.fatTarget,
    activityTargetMinutes: activityTargetMinutes ?? this.activityTargetMinutes,
    stepGoal: stepGoal ?? this.stepGoal,
    stepSource: stepSource ?? this.stepSource,
    hiddenHomeCards: hiddenHomeCards ?? this.hiddenHomeCards,
    quietHours: quietHours ?? this.quietHours,
    quietStartMinutes: quietStartMinutes ?? this.quietStartMinutes,
    quietEndMinutes: quietEndMinutes ?? this.quietEndMinutes,
    kahfReminder: kahfReminder ?? this.kahfReminder,
    quickAddNotification: quickAddNotification ?? this.quickAddNotification,
    windDownReminder: windDownReminder ?? this.windDownReminder,
    windDownMinutes: windDownMinutes ?? this.windDownMinutes,
    frozenDays: frozenDays ?? this.frozenDays,
    recoveryEnabled: recoveryEnabled ?? this.recoveryEnabled,
    recoveryNightReminder: recoveryNightReminder ?? this.recoveryNightReminder,
    recoveryReminderMinutes: recoveryReminderMinutes ?? this.recoveryReminderMinutes,
    moneyEnabled: moneyEnabled ?? this.moneyEnabled,
    budgetMode: budgetMode ?? this.budgetMode,
    weeklyBudgetCents: weeklyBudgetCents ?? this.weeklyBudgetCents,
    weekStartDay: weekStartDay ?? this.weekStartDay,
    categoryBudgets: categoryBudgets ?? this.categoryBudgets,
    moneyShowBudget: moneyShowBudget ?? this.moneyShowBudget,
    moneyShowChart: moneyShowChart ?? this.moneyShowChart,
    moneyShowGoals: moneyShowGoals ?? this.moneyShowGoals,
    moneyShowDebts: moneyShowDebts ?? this.moneyShowDebts,
    moneyShowRecent: moneyShowRecent ?? this.moneyShowRecent,
    hiddenModules: hiddenModules ?? this.hiddenModules,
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
    'fastingMonThuReminders': fastingMonThuReminders,
    'fastingWhiteDayReminders': fastingWhiteDayReminders,
    'waterReminders': waterReminders,
    'fajrBedtimeReminder': fajrBedtimeReminder,
    'prayerLocation': prayerLocation?.toJson(),
    'calculationMethod': calculationMethod.name,
    'asrMethod': asrMethod.name,
    'quranDailyPages': quranDailyPages,
    'studyDailyMinutes': studyDailyMinutes,
    'waterTargetGlasses': waterTargetGlasses,
    'calorieTarget': calorieTarget,
    'proteinTarget': proteinTarget,
    'focusMinutes': focusMinutes,
    'breakMinutes': breakMinutes,
    'dayStartMinutes': dayStartMinutes,
    'dayEndMinutes': dayEndMinutes,
    'dailyReview': dailyReview,
    'dailyReviewMinutes': dailyReviewMinutes,
    'quranReaderMode': quranReaderMode,
    'quranFontSize': quranFontSize,
    'cornerRadius': cornerRadius,
    'textScalePercent': textScalePercent,
    'reduceMotion': reduceMotion,
    'heightCm': heightCm,
    'birthYear': birthYear,
    'sexIndex': sexIndex,
    'weightGoalIndex': weightGoalIndex,
    'carbTarget': carbTarget,
    'fatTarget': fatTarget,
    'activityTargetMinutes': activityTargetMinutes,
    'stepGoal': stepGoal,
    'stepSource': stepSource,
    'hiddenHomeCards': hiddenHomeCards.toList(),
    'quietHours': quietHours,
    'quietStartMinutes': quietStartMinutes,
    'quietEndMinutes': quietEndMinutes,
    'kahfReminder': kahfReminder,
    'quickAddNotification': quickAddNotification,
    'windDownReminder': windDownReminder,
    'windDownMinutes': windDownMinutes,
    'frozenDays': frozenDays.toList(),
    'recoveryEnabled': recoveryEnabled,
    'recoveryNightReminder': recoveryNightReminder,
    'recoveryReminderMinutes': recoveryReminderMinutes,
    'moneyEnabled': moneyEnabled,
    'budgetMode': budgetMode.name,
    'weeklyBudgetCents': weeklyBudgetCents,
    'weekStartDay': weekStartDay,
    'categoryBudgets': categoryBudgets,
    'moneyShowBudget': moneyShowBudget,
    'moneyShowChart': moneyShowChart,
    'moneyShowGoals': moneyShowGoals,
    'moneyShowDebts': moneyShowDebts,
    'moneyShowRecent': moneyShowRecent,
    'hiddenModules': hiddenModules.toList(),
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
    // Whole numbers from 0 to a day's worth of minutes cover every numeric
    // setting; anything else falls back to the default.
    int number(String key, int fallback) => switch (json[key]) {
      final int value when value >= 0 && value <= 100000 => value,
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
      fastingMonThuReminders: flag(
        'fastingMonThuReminders',
        defaults.fastingMonThuReminders,
      ),
      fastingWhiteDayReminders: flag(
        'fastingWhiteDayReminders',
        defaults.fastingWhiteDayReminders,
      ),
      waterReminders: flag('waterReminders', defaults.waterReminders),
      fajrBedtimeReminder: flag(
        'fajrBedtimeReminder',
        defaults.fajrBedtimeReminder,
      ),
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
      studyDailyMinutes: number(
        'studyDailyMinutes',
        defaults.studyDailyMinutes,
      ),
      waterTargetGlasses: number(
        'waterTargetGlasses',
        defaults.waterTargetGlasses,
      ),
      calorieTarget: number('calorieTarget', defaults.calorieTarget),
      proteinTarget: number('proteinTarget', defaults.proteinTarget),
      focusMinutes: number('focusMinutes', defaults.focusMinutes),
      breakMinutes: number('breakMinutes', defaults.breakMinutes),
      dayStartMinutes: number('dayStartMinutes', defaults.dayStartMinutes),
      dayEndMinutes: number('dayEndMinutes', defaults.dayEndMinutes),
      dailyReviewMinutes: number(
        'dailyReviewMinutes',
        defaults.dailyReviewMinutes,
      ),
      dailyReview: flag('dailyReview', defaults.dailyReview),
      quranReaderMode: number('quranReaderMode', defaults.quranReaderMode),
      quranFontSize: number('quranFontSize', defaults.quranFontSize),
      cornerRadius: number('cornerRadius', defaults.cornerRadius),
      textScalePercent: number('textScalePercent', defaults.textScalePercent),
      reduceMotion: flag('reduceMotion', defaults.reduceMotion),
      heightCm: number('heightCm', defaults.heightCm),
      birthYear: number('birthYear', defaults.birthYear),
      sexIndex: number('sexIndex', defaults.sexIndex),
      weightGoalIndex: number('weightGoalIndex', defaults.weightGoalIndex),
      carbTarget: number('carbTarget', defaults.carbTarget),
      fatTarget: number('fatTarget', defaults.fatTarget),
      activityTargetMinutes: number(
        'activityTargetMinutes',
        defaults.activityTargetMinutes,
      ),
      stepGoal: number('stepGoal', defaults.stepGoal),
      stepSource: number('stepSource', defaults.stepSource),
      quietHours: flag('quietHours', defaults.quietHours),
      quietStartMinutes: number('quietStartMinutes', defaults.quietStartMinutes),
      quietEndMinutes: number('quietEndMinutes', defaults.quietEndMinutes),
      kahfReminder: flag('kahfReminder', defaults.kahfReminder),
      windDownReminder: flag('windDownReminder', defaults.windDownReminder),
      windDownMinutes: switch (json['windDownMinutes']) {
        final int m when m >= 0 && m < 1440 => m,
        _ => defaults.windDownMinutes,
      },
      quickAddNotification: flag(
        'quickAddNotification',
        defaults.quickAddNotification,
      ),
      frozenDays: switch (json['frozenDays']) {
        final List<Object?> list => {...list.whereType<String>()},
        _ => defaults.frozenDays,
      },
      hiddenHomeCards: switch (json['hiddenHomeCards']) {
        final List<Object?> list => {...list.whereType<String>()},
        _ => defaults.hiddenHomeCards,
      },
      recoveryEnabled: flag('recoveryEnabled', defaults.recoveryEnabled),
      recoveryNightReminder: flag(
        'recoveryNightReminder',
        defaults.recoveryNightReminder,
      ),
      recoveryReminderMinutes: number(
        'recoveryReminderMinutes',
        defaults.recoveryReminderMinutes,
      ),
      moneyEnabled: flag('moneyEnabled', defaults.moneyEnabled),
      budgetMode: BudgetMode.values.firstWhere(
        (m) => m.name == json['budgetMode'],
        orElse: () => defaults.budgetMode,
      ),
      weeklyBudgetCents: number(
        'weeklyBudgetCents',
        defaults.weeklyBudgetCents,
      ),
      weekStartDay: switch (json['weekStartDay']) {
        final int day when day >= 1 && day <= 7 => day,
        _ => defaults.weekStartDay,
      },
      categoryBudgets: switch (json['categoryBudgets']) {
        final Map<String, Object?> map => {
          for (final entry in map.entries)
            if (entry.value case final int cents when cents > 0)
              entry.key: cents,
        },
        _ => defaults.categoryBudgets,
      },
      moneyShowBudget: flag('moneyShowBudget', defaults.moneyShowBudget),
      moneyShowChart: flag('moneyShowChart', defaults.moneyShowChart),
      moneyShowGoals: flag('moneyShowGoals', defaults.moneyShowGoals),
      moneyShowDebts: flag('moneyShowDebts', defaults.moneyShowDebts),
      moneyShowRecent: flag('moneyShowRecent', defaults.moneyShowRecent),
      hiddenModules: switch (json['hiddenModules']) {
        final List<Object?> list => {...list.whereType<String>()},
        _ => defaults.hiddenModules,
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
