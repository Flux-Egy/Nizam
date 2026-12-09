// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'نظام';

  @override
  String get appTagline => 'رفيقك لحياة أحسن';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'المهام';

  @override
  String get navHabits => 'العادات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get add => 'ضيف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'مسح';

  @override
  String get edit => 'تعديل';

  @override
  String get undo => 'تراجع';

  @override
  String get enable => 'فعّل';

  @override
  String get seeAll => 'الكل';

  @override
  String get genericError => 'حصلت مشكلة. جرّب تاني.';

  @override
  String get today => 'النهارده';

  @override
  String get tomorrow => 'بكرة';

  @override
  String get yesterday => 'امبارح';

  @override
  String get noDate => 'من غير ميعاد';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوم',
      few: '$count أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسبوع',
      many: '$count أسبوع',
      few: '$count أسابيع',
      two: 'أسبوعين',
      one: 'أسبوع واحد',
      zero: '0 أسبوع',
    );
    return '$_temp0';
  }

  @override
  String get greetingMorning => 'صباح الفل';

  @override
  String get greetingAfternoon => 'نهارك سعيد';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting يا $name';
  }

  @override
  String get lifeScoreTitle => 'سكور يومك';

  @override
  String get scoreEmpty => 'ضيف مهمة أو عادة وابدأ يومك';

  @override
  String get scoreZero => 'يلا نبدأ.. أول خطوة أهم خطوة';

  @override
  String get scoreStarted => 'بداية حلوة، كمّل';

  @override
  String get scoreGood => 'ماشي كويس، شد حيلك';

  @override
  String get scoreGreat => 'يوم جامد! قرّبت تقفّله';

  @override
  String get scorePerfect => 'يوم مثالي.. عاش يا بطل';

  @override
  String get quoteAyah => 'آية اليوم';

  @override
  String get quoteHadith => 'حديث اليوم';

  @override
  String get quoteWisdom => 'كلمة اليوم';

  @override
  String get quoteAnother => 'واحدة تانية';

  @override
  String get todayTasksTitle => 'مهام النهارده';

  @override
  String get todayHabitsTitle => 'عادات النهارده';

  @override
  String get noHabitsToday => 'مفيش عادات مطلوبة النهارده. ارتاح شوية.';

  @override
  String andMore(int count) {
    return 'و$count كمان';
  }

  @override
  String streakOf(String streak) {
    return 'مستمر بقالك $streak';
  }

  @override
  String get tasksTitle => 'المهام';

  @override
  String get tabToday => 'النهارده';

  @override
  String get tabUpcoming => 'الجاي';

  @override
  String get tabMatrix => 'المصفوفة';

  @override
  String get tabCompleted => 'خلصت';

  @override
  String get quickAddHint => 'ضيف مهمة سريعة…';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get taskTitleHint => 'هتعمل إيه؟';

  @override
  String get taskNotesHint => 'ملاحظات (اختياري)';

  @override
  String get addDate => 'ميعاد';

  @override
  String get addTime => 'ساعة';

  @override
  String get priority => 'الأولوية';

  @override
  String get priorityNone => 'بدون';

  @override
  String get priorityLow => 'قليلة';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get category => 'التصنيف';

  @override
  String get categoryStudy => 'مذاكرة';

  @override
  String get categoryGym => 'جيم';

  @override
  String get categoryHome => 'البيت';

  @override
  String get categoryPersonal => 'شخصي';

  @override
  String get categoryDeen => 'دين';

  @override
  String get matrixSection => 'مصفوفة أيزنهاور';

  @override
  String get urgent => 'مستعجلة';

  @override
  String get important => 'مهمة';

  @override
  String get repeat => 'التكرار';

  @override
  String get repeatNone => 'مرة واحدة';

  @override
  String get repeatDaily => 'كل يوم';

  @override
  String get repeatWeekdays => 'أيام محددة';

  @override
  String get repeatWeekly => 'كل أسبوع';

  @override
  String get repeatMonthly => 'كل شهر';

  @override
  String get reminder => 'تذكير';

  @override
  String get reminderNone => 'بدون';

  @override
  String get reminderAtTime => 'في الميعاد';

  @override
  String get reminder10Min => 'قبلها بـ10 دقايق';

  @override
  String get reminder30Min => 'قبلها بنص ساعة';

  @override
  String get reminder1Hour => 'قبلها بساعة';

  @override
  String get reminder1Day => 'قبلها بيوم';

  @override
  String get reminderNeedsDate => 'حدد ميعاد للمهمة عشان تقدر تضيف تذكير.';

  @override
  String get subtasks => 'خطوات المهمة';

  @override
  String get addSubtaskHint => 'ضيف خطوة…';

  @override
  String get taskCompletedMessage => 'عاش! المهمة خلصت';

  @override
  String get taskDeletedMessage => 'المهمة اتمسحت';

  @override
  String get taskDoneAction => 'خلّص المهمة';

  @override
  String tasksProgress(int done, int total) {
    return 'خلصت $done من $total';
  }

  @override
  String get todayEmptyTitle => 'مفيش مهام النهارده';

  @override
  String get todayEmptyMessage => 'مفيش مهام للنهارده لسه.';

  @override
  String get todayAllDoneTitle => 'خلصت كل مهام النهارده!';

  @override
  String todayAllDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلصت $count مهمة النهارده. عاش!',
      many: 'خلصت $count مهمة النهارده. عاش!',
      few: 'خلصت $count مهام النهارده. عاش!',
      two: 'خلصت مهمتين النهارده. عاش!',
      one: 'خلصت مهمة واحدة النهارده. عاش!',
    );
    return '$_temp0';
  }

  @override
  String get upcomingEmptyTitle => 'مفيش حاجة جاية';

  @override
  String get upcomingEmptyMessage =>
      'المهام اللي ميعادها بعد النهارده أو من غير ميعاد هتظهر هنا.';

  @override
  String get completedEmptyTitle => 'لسه مفيش مهام خلصت';

  @override
  String get completedEmptyMessage => 'كل مهمة تخلّصها هتلاقيها هنا.';

  @override
  String get clearCompleted => 'امسح الكل';

  @override
  String get clearCompletedTitle => 'تمسح المهام اللي خلصت؟';

  @override
  String get clearCompletedMessage => 'كل المهام اللي خلصت هتتمسح نهائي.';

  @override
  String get quadrantDoNow => 'مهم ومستعجل';

  @override
  String get quadrantDoNowHint => 'اعملها دلوقتي';

  @override
  String get quadrantSchedule => 'مهم مش مستعجل';

  @override
  String get quadrantScheduleHint => 'حدد لها وقت';

  @override
  String get quadrantQuick => 'مستعجل مش مهم';

  @override
  String get quadrantQuickHint => 'خلّصها بسرعة';

  @override
  String get quadrantLater => 'لا مهم ولا مستعجل';

  @override
  String get quadrantLaterHint => 'سيبها لبعدين';

  @override
  String get matrixDragHint => 'دوس مطوّل على المهمة واسحبها لمربع تاني.';

  @override
  String taskReminderBody(String when) {
    return 'ميعادها: $when';
  }

  @override
  String get habitsTitle => 'العادات';

  @override
  String get newHabit => 'عادة جديدة';

  @override
  String get editHabit => 'تعديل العادة';

  @override
  String get habitsEmptyTitle => 'ابدأ أول عادة';

  @override
  String get habitsEmptyMessage =>
      'العادات الصغيرة هي اللي بتغيّر حياتك. ضيف عادة وابدأ.';

  @override
  String get habitsGoodSection => 'عادات بكسبها';

  @override
  String get habitsBadSection => 'عادات ببطّلها';

  @override
  String get habitKindGood => 'أكسبها';

  @override
  String get habitKindBad => 'أبطّلها';

  @override
  String get badHabitLabel => 'عادة ببطّلها';

  @override
  String get habitNameHint => 'اسم العادة';

  @override
  String get suggestions => 'اقتراحات';

  @override
  String get frequency => 'كام مرة؟';

  @override
  String get frequencyDaily => 'كل يوم';

  @override
  String get frequencySpecificDays => 'أيام محددة';

  @override
  String get frequencyTimesPerWeek => 'مرات في الأسبوع';

  @override
  String timesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة في الأسبوع',
      many: '$count مرة في الأسبوع',
      few: '$count مرات في الأسبوع',
      two: 'مرتين في الأسبوع',
      one: 'مرة في الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int target) {
    return '$done من $target الأسبوع ده';
  }

  @override
  String get icon => 'الأيقونة';

  @override
  String get color => 'اللون';

  @override
  String get dailyReminder => 'تذكير';

  @override
  String get changeTime => 'غيّر الوقت';

  @override
  String reminderAt(String time) {
    return 'تذكير الساعة $time';
  }

  @override
  String trackingSince(String date) {
    return 'بدأت من $date';
  }

  @override
  String get habitDoneAction => 'علّم إنها اتعملت';

  @override
  String get logSlip => 'وقعت';

  @override
  String get slippedToday => 'وقعت النهارده.. بكرة بداية جديدة';

  @override
  String daysClean(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم نضيف',
      many: '$count يوم نضيف',
      few: '$count أيام نضيف',
      two: 'يومين نضيف',
      one: 'يوم واحد نضيف',
      zero: 'أول يوم.. شد حيلك',
    );
    return '$_temp0';
  }

  @override
  String get archive => 'أرشفة';

  @override
  String get unarchive => 'رجّعها';

  @override
  String get archivedHabits => 'العادات المؤرشفة';

  @override
  String get archiveEmpty => 'الأرشيف فاضي';

  @override
  String get deleteHabitTitle => 'تمسح العادة؟';

  @override
  String deleteHabitMessage(String name) {
    return '«$name» وكل سجلها هيتمسحوا. متأكد؟';
  }

  @override
  String get currentStreak => 'مستمر بقالك';

  @override
  String get cleanStreak => 'نضيف بقالك';

  @override
  String get bestStreak => 'أحسن رقم';

  @override
  String get completionRate => 'الالتزام (آخر 30 يوم)';

  @override
  String get cleanRate => 'أيام نضيفة (آخر 30 يوم)';

  @override
  String get totalDone => 'إجمالي المرات';

  @override
  String get totalSlips => 'مرات الوقوع';

  @override
  String get history => 'السجل';

  @override
  String get heatmapHintGood => 'دوس على أي يوم عشان تعلّمه أو تشيل العلامة.';

  @override
  String get heatmapHintBad => 'دوس على اليوم اللي وقعت فيه عشان تسجّله.';

  @override
  String get habitReminderBody => 'وقت عادتك.. خليك مستمر 💪';

  @override
  String get habitReminderBodyBad => 'افتكر هدفك.. انت قدّها 💪';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsProfile => 'الملف الشخصي';

  @override
  String get yourName => 'اسمك';

  @override
  String get yourNameHint => 'عشان نناديك بيه';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get theme => 'الثيم';

  @override
  String get language => 'اللغة';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get notificationsBlocked => 'الإشعارات مقفولة';

  @override
  String get notificationsBlockedHint => 'فعّلها عشان التذكيرات توصلك.';

  @override
  String get taskReminders => 'تذكير المهام';

  @override
  String get taskRemindersHint => 'إشعار في ميعاد المهمة أو قبلها';

  @override
  String get habitReminders => 'تذكير العادات';

  @override
  String get habitRemindersHint => 'إشعار يومي في وقت كل عادة';

  @override
  String get settingsBackup => 'النسخ الاحتياطي';

  @override
  String get backupShare => 'شارك نسخة احتياطية';

  @override
  String get backupShareHint => 'ابعتها لجوجل درايف أو واتساب أو إيميل';

  @override
  String get backupSave => 'احفظ نسخة على الموبايل';

  @override
  String get backupSaveHint => 'ملف JSON فيه كل بياناتك';

  @override
  String get backupSaved => 'النسخة اتحفظت';

  @override
  String get backupRestore => 'استرجع من نسخة';

  @override
  String get backupRestoreHint => 'بيستبدل البيانات الحالية ببيانات الملف';

  @override
  String get backupProtected => 'نسخة محمية بكلمة سر';

  @override
  String get backupProtectedHint =>
      'الملف يتقفل بكلمة سر قبل ما يطلع من التطبيق';

  @override
  String get backupPasswordTitle => 'كلمة سر النسخة';

  @override
  String get backupPasswordMessage =>
      'من غير كلمة السر دي محدش يفتح الملف. لو نسيتها مفيش طريقة نرجّع النسخة، فخزّنها في مكان تعرفه.';

  @override
  String get backupPasswordLabel => 'كلمة السر';

  @override
  String get backupPasswordConfirmLabel => 'اكتبها تاني';

  @override
  String get backupPasswordTooShort => 'كلمة السر 8 حروف على الأقل';

  @override
  String get backupPasswordMismatch => 'الكلمتين مش زي بعض';

  @override
  String get restorePasswordTitle => 'النسخة محمية بكلمة سر';

  @override
  String get restorePasswordMessage => 'اكتب كلمة السر اللي عملت بيها النسخة.';

  @override
  String get restoreWrongPassword => 'كلمة السر غلط، جرّب تاني';

  @override
  String get restoreConfirmTitle => 'تسترجع نسخة احتياطية؟';

  @override
  String get restoreConfirmMessage =>
      'كل البيانات الموجودة دلوقتي هتتبدل ببيانات النسخة، ومش هينفع ترجع في الخطوة دي.';

  @override
  String get chooseFile => 'اختار الملف';

  @override
  String restoreDone(int count) {
    return 'تم استرجاع $count عنصر';
  }

  @override
  String get restoreInvalidFile => 'الملف ده مش نسخة احتياطية سليمة من نظام.';

  @override
  String get restoreNewerVersion =>
      'النسخة دي معمولة بإصدار أحدث من التطبيق. حدّث التطبيق الأول.';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get offlineFirst => 'بيشتغل من غير نت';

  @override
  String get offlineFirstHint => 'كل بياناتك متخزنة على موبايلك.';

  @override
  String get appearanceTitle => 'الثيم والألوان';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get themeClassicLight => 'كلاسيك فاتح';

  @override
  String get themeClassicDark => 'كلاسيك غامق';

  @override
  String get themeGlass => 'زجاجي';

  @override
  String get themeMidnight => 'منتصف الليل';

  @override
  String get themeSand => 'رملي';

  @override
  String get themeOcean => 'المحيط';

  @override
  String get accentColor => 'لون التمييز';

  @override
  String get accentDefault => 'لون الثيم الأصلي';

  @override
  String get accentWallpaper => 'ألوان خلفية الموبايل';

  @override
  String get accentWallpaperHint =>
      'Material You: اللون بييجي من خلفية موبايلك';

  @override
  String get accentWallpaperUnavailable => 'متاحة على أندرويد 12 وأحدث';

  @override
  String get font => 'الخط';

  @override
  String get fontSample => 'نظّم يومك، تكسب حياتك';

  @override
  String get performance => 'الأداء';

  @override
  String get reduceBlur => 'تقليل التمويه';

  @override
  String get reduceBlurHint => 'شغّله لو الثيم الزجاجي تقيل على موبايلك';

  @override
  String get previewTask => 'مذاكرة';

  @override
  String get previewDetail => 'النهارده · 5:00 م';

  @override
  String get navDeen => 'العبادات';

  @override
  String get deenTitle => 'عباداتي';

  @override
  String get settingsWorship => 'الصلاة والعبادات';

  @override
  String get scorePrayers => 'الصلاة';

  @override
  String get scoreQuran => 'القرآن';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerJumuah => 'الجمعة';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get nextPrayer => 'الصلاة الجاية';

  @override
  String timeLeft(String time) {
    return 'باقي $time';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String hoursMinutesShort(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get todayPrayersTitle => 'صلوات النهارده';

  @override
  String prayersProgress(int done, int total) {
    return 'صليت $done من $total';
  }

  @override
  String get prayerStatusOnTime => 'في وقتها';

  @override
  String get prayerOnTimeInCongregation => 'في وقتها، جماعة';

  @override
  String get prayerStatusLate => 'قضاء (متأخر)';

  @override
  String get prayerStatusMissed => 'فاتتني';

  @override
  String get prayerNotLogged => 'لسه متسجلتش';

  @override
  String get prayerNotYet => 'لسه وقتها مجاش';

  @override
  String get prayerClear => 'امسح التسجيل';

  @override
  String get prayerMarkPrayed => 'علّم إنك صليت';

  @override
  String prayerRecordTitle(String prayer) {
    return 'صلاة $prayer';
  }

  @override
  String get inCongregation => 'جماعة';

  @override
  String get inCongregationHint => 'صليتها في جماعة أو في المسجد';

  @override
  String get prayerWeekTitle => 'آخر 7 أيام';

  @override
  String prayerWeekSummary(int prayed, int total, int onTime) {
    return 'صليت $prayed من $total، منهم $onTime في وقتها';
  }

  @override
  String get prayerSetupTitle => 'اعرف مواعيد الصلاة';

  @override
  String get prayerSetupMessage =>
      'اختار مدينتك أو استخدم موقعك، والمواعيد بتتحسب على الموبايل من غير نت.';

  @override
  String get chooseCity => 'اختار مدينتك';

  @override
  String get noLocationYet => 'لسه ماختارتش مكان';

  @override
  String get prayerSettingsTitle => 'مواعيد الصلاة';

  @override
  String get location => 'المكان';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get useMyLocationHint => 'مرة واحدة بس، والمكان بيتحفظ على موبايلك';

  @override
  String get myLocation => 'موقعي';

  @override
  String get findingLocation => 'بندوّر على موقعك…';

  @override
  String get locationFailed =>
      'معرفناش نحدد موقعك. اتأكد إن الموقع شغال، أو اختار مدينتك.';

  @override
  String get searchCity => 'دوّر على مدينة…';

  @override
  String get calculationMethod => 'طريقة الحساب';

  @override
  String get methodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodMwl => 'رابطة العالم الإسلامي';

  @override
  String get methodUmmAlQura => 'أم القرى (مكة المكرمة)';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get methodIsna => 'أمريكا الشمالية (ISNA)';

  @override
  String get asrMethod => 'حساب العصر';

  @override
  String get asrStandard => 'الجمهور';

  @override
  String get asrHanafi => 'الحنفي';

  @override
  String get todayTimes => 'مواعيد النهارده';

  @override
  String get prayerReminders => 'تنبيه الصلاة';

  @override
  String get prayerRemindersHint => 'إشعار أول ما يدخل وقت كل صلاة';

  @override
  String get adhkarReminders => 'تذكير الأذكار';

  @override
  String get adhkarRemindersHint =>
      'أذكار الصباح بعد الفجر، وأذكار المسا بعد العصر';

  @override
  String prayerReminderTitle(String prayer) {
    return 'حان الآن موعد صلاة $prayer';
  }

  @override
  String prayerReminderBody(String place) {
    return 'حسب توقيت $place';
  }

  @override
  String get adhkarMorning => 'أذكار الصباح';

  @override
  String get adhkarEvening => 'أذكار المساء';

  @override
  String get adhkarReminderBody => 'دقايق بسيطة تحفظك طول اليوم';

  @override
  String get adhkarTitle => 'الأذكار';

  @override
  String get adhkarAfterPrayer => 'أذكار بعد الصلاة';

  @override
  String get adhkarSleep => 'أذكار النوم';

  @override
  String get adhkarRestart => 'ابدأ من الأول';

  @override
  String get adhkarCompleted => 'تقبّل الله منك 🤍';

  @override
  String get adhkarDoneToday => 'خلصتها النهارده، تقبّل الله';

  @override
  String adhkarProgress(int done, int total) {
    return 'خلصت $done من $total، دوس على الذكر عشان تعدّ';
  }

  @override
  String adhkarCountLabel(int count, int total) {
    return '$count من $total';
  }

  @override
  String adhkarDoneCount(int count) {
    return 'خلصت $count من 4 النهارده';
  }

  @override
  String get quranTitle => 'وِردي من القرآن';

  @override
  String get quranNoGoal => 'حدد وِرد يومي عشان تتابعه';

  @override
  String quranTodayProgress(int done, int goal) {
    return 'قريت $done من $goal صفحة النهارده';
  }

  @override
  String quranContinueFrom(String surah, int juz, int page) {
    return 'تكمّل من: $surah · جزء $juz · صفحة $page';
  }

  @override
  String get quranLogAction => 'سجّل قراءة';

  @override
  String get quranLogTitle => 'قريت كام صفحة؟';

  @override
  String get quranFromPage => 'من صفحة';

  @override
  String get quranPagesRead => 'عدد الصفحات';

  @override
  String quranRangeSummary(
    String fromSurah,
    int fromPage,
    String toSurah,
    int toPage,
  ) {
    return '$fromSurah ص $fromPage ← $toSurah ص $toPage';
  }

  @override
  String quranPagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get quranDailyGoal => 'الوِرد اليومي (صفحات)';

  @override
  String get quranGoalNone => 'من غير';

  @override
  String get quranGoalNoneHint =>
      'مفيش هدف يومي، والقرآن مش بيدخل في سكور يومك.';

  @override
  String quranGoalHint(int pages, int days) {
    return '$pages صفحة في اليوم = ختمة كل $days يوم تقريبًا';
  }

  @override
  String get quranKhatmaProgress => 'الختمة الحالية';

  @override
  String get quranKhatmas => 'ختمات';

  @override
  String get quranStreak => 'أيام ورا بعض';

  @override
  String get quranNoReadings => 'لسه مفيش قراءات متسجلة.';

  @override
  String get increase => 'زوّد';

  @override
  String get decrease => 'قلّل';

  @override
  String get qiblaTitle => 'اتجاه القبلة';

  @override
  String get qiblaNeedsLocation => 'اختار مدينتك الأول عشان نحسب اتجاه القبلة.';

  @override
  String qiblaBearing(int degrees) {
    return '$degrees° من الشمال';
  }

  @override
  String qiblaDistance(int km, String place) {
    return 'مكة على بعد $km كم من $place';
  }

  @override
  String get qiblaWaiting => 'حط الموبايل مفرود قدامك…';

  @override
  String get qiblaFacing => 'إنت متجه للقبلة ✓';

  @override
  String qiblaTurnRight(int degrees) {
    return 'لف يمين $degrees°';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'لف شمال $degrees°';
  }

  @override
  String get qiblaNoCompass =>
      'موبايلك مفيهوش بوصلة. استخدم الزاوية اللي تحت مع بوصلة أو خريطة.';

  @override
  String get qiblaCalibrate =>
      'البوصلة محتاجة معايرة: حرّك الموبايل على شكل رقم 8 كام مرة.';

  @override
  String get qiblaHint =>
      'ابعد عن الحديد والأجهزة الكهربا عشان البوصلة تبقى دقيقة.';

  @override
  String get modulesTitle => 'أقسامك';

  @override
  String get plannerTitle => 'خطة اليوم';

  @override
  String get studyTitle => 'المذاكرة';

  @override
  String get gymTitle => 'الجيم';

  @override
  String get nutritionTitle => 'الأكل والمية';

  @override
  String get sleepMoodTitle => 'النوم والمزاج';

  @override
  String get statsTitle => 'الإحصائيات';

  @override
  String get scoreStudy => 'المذاكرة';

  @override
  String get scoreWater => 'المية';

  @override
  String get plannerEmptyTitle => 'مفيش حاجة تتخطط';

  @override
  String get plannerEmptyMessage =>
      'ضيف مهام النهارده، أو حدد هدف مذاكرة أو وِرد قرآن، أو اختار مدينتك عشان الصلوات تظهر في الخطة.';

  @override
  String plannerSummary(String time) {
    return 'متخطط لك $time شغل حوالين الصلوات';
  }

  @override
  String get plannerNoRoom => 'مش هيلحق النهارده';

  @override
  String get plannerNoRoomHint =>
      'مفيش وقت فاضي كفاية في يومك لدول. أجّل حاجة أو مدّ يومك من الأهداف.';

  @override
  String get planStudy => 'مذاكرة';

  @override
  String planQuran(int pages) {
    return 'وِرد القرآن ($pages صفحة)';
  }

  @override
  String planRest(int minutes) {
    return 'راحة $minutes د';
  }

  @override
  String get thisWeek => 'الأسبوع ده';

  @override
  String get studyStreak => 'أيام ورا بعض';

  @override
  String get logStudyTime => 'سجّل وقت مذاكرة';

  @override
  String get subjects => 'المواد';

  @override
  String get subjectsEmpty =>
      'ضيف المواد اللي بتذاكرها عشان نحسب وقتك لكل مادة.';

  @override
  String get addSubject => 'ضيف مادة';

  @override
  String get editSubject => 'تعديل المادة';

  @override
  String get subjectNameHint => 'اسم المادة';

  @override
  String get weeklyGoal => 'هدف الأسبوع';

  @override
  String minutesOfGoal(int minutes, int goal) {
    return '$minutes من $goal د';
  }

  @override
  String get exams => 'الامتحانات';

  @override
  String get examsEmpty => 'مفيش امتحانات جاية.';

  @override
  String get addExam => 'ضيف امتحان';

  @override
  String get examTitleHint => 'امتحان إيه؟';

  @override
  String examIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'بكرة',
      zero: 'النهارده!',
    );
    return '$_temp0';
  }

  @override
  String get studyNoSessions => 'لسه مفيش مذاكرة متسجلة.';

  @override
  String get minutesLabel => 'الدقايق';

  @override
  String get startFocus => 'ابدأ تركيز';

  @override
  String get focusTitle => 'مؤقت التركيز';

  @override
  String get focusReady => 'جاهز';

  @override
  String get focusRunning => 'ركّز…';

  @override
  String get restRunning => 'استريح';

  @override
  String focusBlocksDone(int count) {
    return 'خلصت $count جلسة النهارده في الشاشة دي';
  }

  @override
  String get stopAndSave => 'وقّف واحفظ';

  @override
  String get skipRest => 'اقطع الراحة';

  @override
  String focusHint(int focus, int rest) {
    return '$focus دقيقة تركيز، بعدها $rest دقايق راحة. الوقت بيتسجل لوحده.';
  }

  @override
  String get focusDoneTitle => 'خلصت جلسة التركيز 🎉';

  @override
  String get focusDoneBody => 'خد راحة قصيرة، اشرب مية وحرّك جسمك.';

  @override
  String get restDoneTitle => 'الراحة خلصت';

  @override
  String get restDoneBody => 'يلا جلسة كمان؟';

  @override
  String get newWorkout => 'تمرين جديد';

  @override
  String get editWorkout => 'تعديل التمرين';

  @override
  String get workoutNameHint => 'اسم التمرين (Push، رجل…)';

  @override
  String get templates => 'ابدأ من جاهز';

  @override
  String get durationLabel => 'المدة';

  @override
  String get exerciseHint => 'التمرين';

  @override
  String get reps => 'العدات';

  @override
  String get weightKg => 'الوزن (كجم)';

  @override
  String get addSet => 'ضيف سِت';

  @override
  String workoutsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين الأسبوع ده',
      few: '$count تمارين الأسبوع ده',
      two: 'تمرينين الأسبوع ده',
      one: 'تمرين واحد الأسبوع ده',
      zero: 'لسه مفيش تمرين الأسبوع ده',
    );
    return '$_temp0';
  }

  @override
  String volumeThisWeek(String kg) {
    return 'حجم التمرين: $kg كجم';
  }

  @override
  String get personalRecords => 'أرقامك القياسية';

  @override
  String setLabel(String kg, int reps) {
    return '$kg كجم × $reps';
  }

  @override
  String setsCount(int count) {
    return '$count سِت';
  }

  @override
  String get workoutsEmpty => 'لسه مفيش تمارين. ابدأ أول تمرين ليك!';

  @override
  String get water => 'المية';

  @override
  String get glasses => 'كوبايات';

  @override
  String glassesCount(int count) {
    return '$count كوباية';
  }

  @override
  String get addGlass => 'كوباية كمان';

  @override
  String get todayFood => 'أكل النهارده';

  @override
  String caloriesTotal(int count) {
    return '$count سعرة';
  }

  @override
  String caloriesOfTarget(int count, int target) {
    return '$count من $target سعرة';
  }

  @override
  String proteinTotal(int grams) {
    return '$grams جم بروتين';
  }

  @override
  String proteinOfTarget(int grams, int target) {
    return '$grams من $target جم بروتين';
  }

  @override
  String get mealsEmpty => 'لسه مسجلتش أكل النهارده.';

  @override
  String get addMeal => 'سجّل أكلة';

  @override
  String get mealNameHint => 'مثلاً: كشري';

  @override
  String get mealBreakfast => 'فطار';

  @override
  String get mealLunch => 'غدا';

  @override
  String get mealDinner => 'عشا';

  @override
  String get mealSnack => 'سناك';

  @override
  String get calories => 'السعرات';

  @override
  String get proteinGrams => 'البروتين (جم)';

  @override
  String get lastNightSleep => 'نوم امبارح';

  @override
  String get bedtime => 'نمت';

  @override
  String get wakeTime => 'صحيت';

  @override
  String sleptHours(String hours) {
    return 'نمت $hours ساعة';
  }

  @override
  String get sleepQuality => 'جودة النوم';

  @override
  String get howAreYou => 'عامل إيه النهارده؟';

  @override
  String get mood => 'المزاج';

  @override
  String get energy => 'الطاقة';

  @override
  String get dayNoteHint => 'حاجة عايز تفتكرها عن النهارده؟';

  @override
  String get sleepHoursChart => 'ساعات النوم';

  @override
  String get moodChart => 'المزاج';

  @override
  String get goalsTitle => 'أهدافي';

  @override
  String get goalsSubtitle => 'المذاكرة والمية والأكل وخطة اليوم';

  @override
  String get goalsHint =>
      'كل هدف بتحدده بيدخل في سكور يومك. سيبه \'من غير\' لو مش عايز تتابعه.';

  @override
  String get goalsDaily => 'أهداف كل يوم';

  @override
  String get studyDailyGoal => 'مذاكرة';

  @override
  String get waterTarget => 'مية';

  @override
  String get calorieTarget => 'سعرات';

  @override
  String get proteinTarget => 'بروتين';

  @override
  String get focusLength => 'مدة التركيز';

  @override
  String get breakLength => 'مدة الراحة';

  @override
  String get dayStarts => 'يومي بيبدأ';

  @override
  String get dayEnds => 'يومي بيخلص';

  @override
  String get dailyReview => 'مراجعة اليوم';

  @override
  String get dailyReviewHint => 'إشعار بالليل تشوف فيه يومك ونصايح لبكرة';

  @override
  String get reminderTime => 'الميعاد';

  @override
  String get reviewTitle => 'راجع يومك 🌙';

  @override
  String get reviewBody => 'شوف عملت إيه النهارده وجهّز لبكرة.';

  @override
  String get insightsTitle => 'نصايح ليك';

  @override
  String get insightsEmpty => 'سجّل كام يوم كمان وهنبدأ نديك ملاحظات عن نفسك.';

  @override
  String insightSleepMood(String good, String bad) {
    return 'مزاجك في الأيام اللي بتنام فيها 7 ساعات أو أكتر $good/5، وفي الباقي $bad/5. النوم بيفرق معاك!';
  }

  @override
  String insightPrayersUp(int now, int before) {
    return 'صليت $now صلاة في وقتها الأسبوع ده مقابل $before اللي قبله. ما شاء الله، كمّل!';
  }

  @override
  String insightPrayersDown(int now, int before) {
    return 'صلوات الوقت قلّت: $now الأسبوع ده مقابل $before. فعّل تنبيه الصلاة وحاول تتوضى أول ما الأذان يأذن.';
  }

  @override
  String insightStudyBelow(int avg, int goal) {
    return 'متوسط مذاكرتك $avg دقيقة في اليوم من هدف $goal. جرّب جلسة تركيز زيادة الصبح بدري.';
  }

  @override
  String insightStudyStreak(int days) {
    return 'بقالك $days يوم بتذاكر ورا بعض. ماتقطعش السلسلة!';
  }

  @override
  String insightBestDay(String day, int score) {
    return 'أحسن يوم ليك الأسبوع ده كان $day بسكور $score%. إيه اللي عملته وتقدر تكرره؟';
  }

  @override
  String insightLateBedtime(String time) {
    return 'متوسط نومك الساعة $time. النوم بدري بيسهّل الفجر ويقوّي تركيزك.';
  }

  @override
  String get insightNoWorkout =>
      'لسه متمرنتش الأسبوع ده. حتى 20 دقيقة في البيت تفرق.';

  @override
  String insightLowWater(int avg, int target) {
    return 'بتشرب $avg كوبايات في المتوسط من هدف $target. خلّي إزازة مية جنبك وانت بتذاكر.';
  }

  @override
  String insightHabitsAtRisk(int count) {
    return 'لسه فاضل $count عادة النهارده. لسه فيه وقت تحافظ على السلسلة!';
  }

  @override
  String insightSteadyWeek(int days, int score) {
    return '$days أيام الأسبوع ده بمتوسط $score%. ثبات جامد!';
  }

  @override
  String averageScore(int score) {
    return 'متوسط سكورك الأسبوع ده $score%';
  }

  @override
  String get statsNoScores => 'السكور بيتسجل كل يوم من النهارده.';

  @override
  String onTimeThisWeek(int count, int total) {
    return '$count من $total صلاة في وقتها آخر 7 أيام';
  }

  @override
  String studyThisWeek(String time) {
    return 'ذاكرت $time الأسبوع ده';
  }

  @override
  String get statsNoSleep => 'سجّل نومك من \'النوم والمزاج\'.';

  @override
  String averageSleep(String hours) {
    return 'متوسط نومك $hours ساعة';
  }

  @override
  String averageMood(String mood) {
    return 'متوسط مزاجك $mood/5';
  }

  @override
  String habitsRate(int rate) {
    return 'التزامك بالعادات آخر 30 يوم $rate%';
  }

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String get streaksTitle => 'سلاسلك';

  @override
  String bestStreakValue(String value) {
    return 'أحسن: $value';
  }

  @override
  String badgesUnlocked(int count, int total) {
    return 'فتحت $count من $total وسام';
  }

  @override
  String progressOf(String value, String target) {
    return '$value / $target';
  }

  @override
  String hoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String get badgePrayerStreak => 'الصلوات الخمس ورا بعض';

  @override
  String get badgePrayersOnTime => 'صلوات في وقتها';

  @override
  String get badgeCongregation => 'صلاة الجماعة';

  @override
  String get badgeKhatmas => 'ختمات القرآن';

  @override
  String get badgeStudyHours => 'ساعات مذاكرة';

  @override
  String get badgeStudyStreak => 'مذاكرة كل يوم';

  @override
  String get badgeWorkouts => 'تمارين';

  @override
  String get badgeGymWeeks => 'أسابيع جيم ورا بعض';

  @override
  String get badgeAdhkarStreak => 'أذكار الصباح والمساء';

  @override
  String get badgeHabitStreak => 'أطول سلسلة عادة';

  @override
  String get badgeTasksDone => 'مهام خلصت';

  @override
  String get badgeChallenges => 'تحديات كسبتها';

  @override
  String get tierLocked => 'مقفول';

  @override
  String get tierBronze => 'برونزي';

  @override
  String get tierSilver => 'فضي';

  @override
  String get tierGold => 'ذهبي';

  @override
  String get tierPlatinum => 'بلاتيني';

  @override
  String get tierDiamond => 'ألماظ';

  @override
  String tierLegend(int level) {
    return 'أسطورة $level';
  }

  @override
  String get streakPrayers => 'الصلوات الخمس';

  @override
  String get streakStudy => 'المذاكرة';

  @override
  String get streakQuran => 'القرآن';

  @override
  String get streakAdhkar => 'الأذكار';

  @override
  String get streakGym => 'الجيم (أسابيع)';

  @override
  String get streakHabits => 'أطول عادة';

  @override
  String get streakGoodDays => 'أيام فوق 70%';

  @override
  String get weeklyChallenge => 'تحدي الأسبوع';

  @override
  String get acceptChallenge => 'قبلت التحدي';

  @override
  String get anotherChallenge => 'تحدي تاني';

  @override
  String get challengeDone => 'كسبت التحدي! 🏆';

  @override
  String get challengeFiveOnTime => 'صلي الخمس صلوات في وقتها 5 أيام';

  @override
  String get challengeFajr => 'الفجر في وقته كل يوم';

  @override
  String get challengeQuran => 'اقرا 50 صفحة قرآن';

  @override
  String get challengeStudy => 'ذاكر 10 ساعات';

  @override
  String get challengeWorkouts => 'اتمرن 3 مرات';

  @override
  String get challengeAdhkar => 'أذكار الصباح والمساء 5 أيام';

  @override
  String get challengeWater => 'اشرب هدفك من المية 5 أيام';

  @override
  String get challengeSleep => 'نام 7 ساعات أو أكتر 5 ليالي';

  @override
  String get challengeCongregation => 'صلي 10 صلوات جماعة';

  @override
  String get revisionTitle => 'المراجعة المتباعدة';

  @override
  String get revisionEmpty =>
      'ضيف أي درس خلصته، وهنفكرك تراجعه بعد يوم و3 و7 و21 و60 يوم عشان يثبت في دماغك.';

  @override
  String revisionSummary(int due, int learnt) {
    return '$due للمراجعة النهارده · $learnt اتثبتوا';
  }

  @override
  String revisionStage(int stage, int total) {
    return 'مراجعة $stage من $total';
  }

  @override
  String get revisionAdd => 'درس للمراجعة';

  @override
  String get revisionTopicHint => 'اسم الدرس أو الجزء';

  @override
  String get reviewedAction => 'راجعته';

  @override
  String planRevision(String topic) {
    return 'مراجعة: $topic';
  }

  @override
  String get reportTitle => 'تقرير الشهر';

  @override
  String get previousMonth => 'الشهر اللي فات';

  @override
  String get nextMonth => 'الشهر اللي بعده';

  @override
  String reportHeadline(int better, int total) {
    return 'اتحسنت في $better من $total حاجات عن الشهر اللي فات';
  }

  @override
  String reportScore(int score, int previous) {
    return 'متوسط سكورك $score% (الشهر اللي فات $previous%)';
  }

  @override
  String reportBestDay(String day, int score) {
    return 'أحسن يوم: $day بسكور $score%';
  }

  @override
  String get reportPrayersOnTime => 'الصلاة في وقتها';

  @override
  String get reportQuranPages => 'صفحات القرآن';

  @override
  String get reportStudy => 'المذاكرة';

  @override
  String get reportWorkouts => 'التمارين';

  @override
  String get reportHabits => 'العادات اللي اتعملت';

  @override
  String get reportTasks => 'المهام اللي خلصت';

  @override
  String get reportSleep => 'متوسط النوم (ساعات)';

  @override
  String get reportHint => 'قارن نفسك بنفسك بس. كل شهر أحسن من اللي قبله.';

  @override
  String beatLastTime(String kg, int reps) {
    return 'آخر مرة: $kg كجم × $reps، اكسرها!';
  }

  @override
  String insightNeverMissTwice(int count) {
    return 'فوّت $count عادة امبارح. فوّت مرة عادي، بس ماتفوّتش مرتين ورا بعض!';
  }

  @override
  String get insightReflection =>
      'آخر الأسبوع: اكتب جملة واحدة في ملاحظة النهارده، هتعمل إيه أحسن الأسبوع الجاي؟';

  @override
  String get mushafTitle => 'المصحف';

  @override
  String get openMushaf => 'افتح المصحف';

  @override
  String get surahsTab => 'السور';

  @override
  String get juzTab => 'الأجزاء';

  @override
  String get continueReading => 'كمّل القراءة';

  @override
  String mushafPageOf(String surah, int page) {
    return '$surah · صفحة $page';
  }

  @override
  String get searchSurah => 'دوّر على سورة…';

  @override
  String juzNumber(int number) {
    return 'الجزء $number';
  }

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String ayahCount(int count) {
    return '$count آية';
  }

  @override
  String pageShort(int page) {
    return 'ص $page';
  }

  @override
  String get mushafMode => 'عربي / ترجمة';

  @override
  String get textSize => 'حجم الخط';

  @override
  String get readUpToHere => 'قريت لحد هنا';

  @override
  String mushafLogged(int count) {
    return 'اتسجّل $count صفحة في وِردك';
  }

  @override
  String ayahNumber(int number) {
    return 'آية $number';
  }

  @override
  String get copyAyah => 'انسخ الآية';

  @override
  String get themeGlassLight => 'زجاجي فاتح';

  @override
  String get themeRose => 'وردي';

  @override
  String get themeLavender => 'لافندر';

  @override
  String get themeForest => 'غابة';

  @override
  String get themeMocha => 'موكا';

  @override
  String get themeNord => 'نورد';

  @override
  String get themeSunset => 'غروب';

  @override
  String get customize => 'تخصيص';

  @override
  String get cornerStyle => 'شكل الأركان';

  @override
  String get cornerSharp => 'حادة';

  @override
  String get cornerRounded => 'مدوّرة';

  @override
  String get cornerRound => 'مدوّرة جدًا';

  @override
  String textSizeValue(int percent) {
    return 'حجم الخط: $percent%';
  }

  @override
  String get reduceMotion => 'تقليل الحركة';

  @override
  String get reduceMotionHint => 'حركات أقل وأسرع في التطبيق';

  @override
  String get homeLayout => 'شكل الرئيسية';

  @override
  String get homeCardQuote => 'آية / حديث اليوم';

  @override
  String get exerciseLibrary => 'مكتبة التمارين';

  @override
  String get exerciseLibraryHint =>
      'صور كل تمرين، العضلات اللي بيشغّلها، وإزاي تعمله صح';

  @override
  String get pickExercise => 'اختار تمرين';

  @override
  String get searchExercise => 'دوّر على تمرين…';

  @override
  String get allExercises => 'الكل';

  @override
  String get groupChest => 'صدر';

  @override
  String get groupBack => 'ضهر';

  @override
  String get groupShoulders => 'أكتاف';

  @override
  String get groupArms => 'دراع';

  @override
  String get groupLegs => 'رجل';

  @override
  String get groupCore => 'بطن';

  @override
  String get groupCardio => 'كارديو';

  @override
  String get kindWeights => 'أوزان';

  @override
  String get kindBodyweight => 'وزن الجسم';

  @override
  String get kindTimed => 'بالوقت';

  @override
  String get kindCardio => 'كارديو';

  @override
  String metLabel(String value) {
    return 'MET $value';
  }

  @override
  String get yourHistory => 'سجلك في التمرين ده';

  @override
  String get noExerciseHistory => 'لسه ماعملتش التمرين ده. ضيفه لتمرينك الجاي!';

  @override
  String get howToDoIt => 'الخطوات بالتفصيل (بالإنجليزي)';

  @override
  String get addToWorkout => 'ضيفه للتمرين';

  @override
  String get addExercise => 'تمرين من المكتبة';

  @override
  String repsCount(int count) {
    return '$count عدة';
  }

  @override
  String cardioSummary(String km, int minutes) {
    return '$km كم · $minutes د';
  }

  @override
  String lastTimeBeat(String value) {
    return 'آخر مرة: $value، اكسرها!';
  }

  @override
  String get extraWeightKg => 'وزن زيادة (كجم)';

  @override
  String get holdSeconds => 'الثبات (ثانية)';

  @override
  String get distanceKm => 'المسافة (كم)';

  @override
  String get effortHint => 'التمرين كان صعب قد إيه؟';

  @override
  String effortValue(int value) {
    return 'المجهود: $value من 10';
  }

  @override
  String kcalBurned(int count) {
    return '$count سعرة اتحرقت';
  }

  @override
  String kcalBurnedEstimate(int count) {
    return 'هتحرق حوالي $count سعرة';
  }

  @override
  String get kcalEaten => 'سعرة أكلتها';

  @override
  String kcalEatenValue(int count) {
    return 'أكلت $count سعرة';
  }

  @override
  String get kcalLeft => 'سعرة فاضلة';

  @override
  String get kcalOver => 'سعرة زيادة';

  @override
  String kcalTarget(int count) {
    return 'هدف النهارده $count سعرة';
  }

  @override
  String kcalRemainingToday(int count) {
    return 'فاضلك $count سعرة النهارده';
  }

  @override
  String kcalOverToday(int count) {
    return 'عدّيت هدفك بـ $count سعرة';
  }

  @override
  String activeMinutes(int count) {
    return '$count دقيقة حركة';
  }

  @override
  String get bodyTitle => 'النشاط والجسم';

  @override
  String get energyToday => 'طاقة النهارده';

  @override
  String get energyNeedsProfile =>
      'املأ بياناتك تحت (الطول والسن) أو حدد هدف سعرات، وهنحسبلك هدف يومي.';

  @override
  String get todayActivities => 'نشاط النهارده';

  @override
  String get activitiesEmpty => 'سجّل مشي أو جري أو كورة… كل حركة بتفرق.';

  @override
  String get logActivity => 'سجّل نشاط';

  @override
  String kmValue(String km) {
    return '$km كم';
  }

  @override
  String get actWalking => 'مشي';

  @override
  String get actBriskWalking => 'مشي سريع';

  @override
  String get actRunning => 'جري';

  @override
  String get actCycling => 'عجلة';

  @override
  String get actSwimming => 'سباحة';

  @override
  String get actFootball => 'كورة قدم';

  @override
  String get actBasketball => 'باسكت';

  @override
  String get actJumpRope => 'نط حبل';

  @override
  String get actHiking => 'هايكنج';

  @override
  String get actYoga => 'يوجا / إطالة';

  @override
  String get actStairs => 'سلالم';

  @override
  String get actHousework => 'شغل بيت';

  @override
  String get actOther => 'نشاط تاني';

  @override
  String get weightTitle => 'الوزن';

  @override
  String get logWeight => 'سجّل وزنك';

  @override
  String get weightEmpty => 'سجّل وزنك عشان حساب السعرات يبقى دقيق.';

  @override
  String weightNow(String kg, String change) {
    return 'وزنك $kg كجم (اتغير $change من أول تسجيل)';
  }

  @override
  String get profileTitle => 'بياناتك';

  @override
  String get profileHint =>
      'بنستخدمها بس عشان نحسب حرق جسمك ونقترح هدف سعرات. كلها على موبايلك.';

  @override
  String bmrValue(int count) {
    return 'جسمك بيحرق حوالي $count سعرة في اليوم وهو مرتاح';
  }

  @override
  String get heightCm => 'الطول (سم)';

  @override
  String get birthYear => 'سنة الميلاد';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get goalLose => 'أخس';

  @override
  String get goalMaintain => 'أحافظ';

  @override
  String get goalGain => 'أزوّد';

  @override
  String get estimatesNote =>
      'السعرات تقديرية، كويسة عشان تتابع اتجاهك مش أرقام مظبوطة.';

  @override
  String get scoreMove => 'الحركة';

  @override
  String get activityTarget => 'حركة يومية';

  @override
  String get carbs => 'كارب';

  @override
  String get fat => 'دهون';

  @override
  String get protein => 'بروتين';

  @override
  String get carbsGrams => 'الكارب (جم)';

  @override
  String get fatGrams => 'الدهون (جم)';

  @override
  String macrosShort(int protein, int carbs, int fat) {
    return 'ب $protein · ك $carbs · د $fat جم';
  }

  @override
  String get quickAddFood => 'أكلات جاهزة';

  @override
  String get searchFood => 'دوّر على أكلة…';

  @override
  String get servings => 'الكمية (حصص)';

  @override
  String foodAdded(String name) {
    return 'اتضاف: $name';
  }

  @override
  String get foodEstimatesNote =>
      'قيم تقريبية لحصة عادية. عدّل الكمية حسب طبقك.';

  @override
  String get goToPage => 'روح لصفحة';

  @override
  String goToPageN(int page) {
    return 'روح لصفحة $page';
  }

  @override
  String get diaryTitle => 'اليوميات';

  @override
  String get diaryWrite => 'اكتب';

  @override
  String get diaryEmptyTitle => 'مساحتك الخاصة';

  @override
  String get diaryEmptyMessage =>
      'اكتب يومك، أفكارك، حاجة اتعلمتها أو حاجة شاكر عليها. كله بيفضل على موبايلك.';

  @override
  String get diarySearch => 'دوّر في يومياتك…';

  @override
  String get diaryTitleHint => 'عنوان (اختياري)';

  @override
  String get diaryBodyHint => 'النهارده كان…';

  @override
  String get diaryLocked => 'اليوميات مقفولة';

  @override
  String get diaryNewPin => 'اختار رقم سري (4 أرقام)';

  @override
  String get diaryConfirmPin => 'اكتبه تاني للتأكيد';

  @override
  String get diaryPinHint => 'مش هنقدر نرجّعه لو نسيته، فاختار حاجة تفتكرها.';

  @override
  String get diaryPinSet => 'اليوميات اتقفلت بالرقم السري';

  @override
  String get diarySetPin => 'اقفل برقم سري';

  @override
  String get diaryChangePin => 'غيّر الرقم السري';

  @override
  String get diaryRemovePin => 'شيل القفل';

  @override
  String get diaryLockNow => 'اقفل دلوقتي';

  @override
  String get diaryLockSuggestion =>
      'اقفل يومياتك برقم سري عشان محدش يقراها غيرك.';

  @override
  String get diaryShareAll => 'شارك كل اليوميات';

  @override
  String get diaryShare => 'شارك';

  @override
  String get diaryPin => 'ثبّت فوق';

  @override
  String wordCount(int count) {
    return '$count كلمة';
  }

  @override
  String indexOfTotal(int index, int total) {
    return '$index من $total';
  }

  @override
  String developedBy(String name) {
    return 'تطوير $name';
  }

  @override
  String get aboutTitle => 'عن نظام';

  @override
  String get leadDeveloper => 'المطوّر الرئيسي';

  @override
  String get developerRole => 'الفكرة والتصميم والتطوير';

  @override
  String get aboutPromise => 'وعدنا ليك';

  @override
  String get aboutPromiseBody =>
      'كل بياناتك على موبايلك وبس: من غير حساب، ومن غير إعلانات، ومن غير ما حاجة تتبعت لأي سيرفر.';

  @override
  String get builtWith => 'اتعمل بمساعدة';

  @override
  String get creditQuran =>
      'نص المصحف من مشروع تنزيل (Tanzil)، كما هو بدون أي تعديل';

  @override
  String get creditTranslation => 'الترجمة الإنجليزية: Saheeh International';

  @override
  String get creditFonts =>
      'خطوط Amiri Quran وCairo وTajawal وIBM Plex Sans Arabic (رخصة OFL)';

  @override
  String get creditExercises =>
      'صور وشروحات التمارين من free-exercise-db (ملكية عامة)';

  @override
  String get openSourceLicences => 'التراخيص';

  @override
  String get madeWithCare => 'اتعمل بحب عشان يساعدك تبقى أحسن نسخة من نفسك';

  @override
  String get skip => 'تخطّي';

  @override
  String get next => 'التالي';

  @override
  String get letsStart => 'يلا نبدأ';

  @override
  String get welcomeTitle => 'أهلاً بيك في نظام 👋';

  @override
  String get welcomeBody =>
      'رفيقك لحياة أحسن: صلاتك، مذاكرتك، عاداتك، جسمك ويومك كله في مكان واحد. اكتب اسمك عشان نرحّب بيك كل يوم.';

  @override
  String get onboardingPrayerTitle => 'مواعيد صلاتك';

  @override
  String get onboardingPrayerBody =>
      'اختار مدينتك وهنحسب مواعيد الصلاة واتجاه القبلة على موبايلك، من غير نت.';

  @override
  String get onboardingGoalsTitle => 'أهدافك اليومية';

  @override
  String get onboardingGoalsBody =>
      'اختار اللي يناسبك، وتقدر تغيّره بعدين من الإعدادات. كل هدف بيدخل في سكور يومك.';

  @override
  String get onboardingLookTitle => 'شكل التطبيق';

  @override
  String get onboardingLookBody =>
      'اختار ثيم، وفعّل الإشعارات عشان توصلك مواعيد الصلاة والتذكيرات.';

  @override
  String get enableReminders => 'فعّل الإشعارات';

  @override
  String get quickActionsTitle => 'اختصارات سريعة';

  @override
  String get quickWater => 'كوباية مية';

  @override
  String waterLogged(int count) {
    return 'اتسجلت 💧 ($count النهارده)';
  }

  @override
  String get navHealth => 'صحتي';

  @override
  String get healthTitle => 'صحتي';

  @override
  String get healthSyncNow => 'حدّث البيانات';

  @override
  String get healthSynced => 'البيانات اتحدّثت';

  @override
  String get healthSyncFailed => 'معرفناش نقرا البيانات. اتأكد من الصلاحيات.';

  @override
  String get ringSteps => 'خطوات';

  @override
  String get ringWater => 'مية';

  @override
  String get ringFood => 'سعرات';

  @override
  String get ringMove => 'حركة';

  @override
  String get connectStepsTitle => 'اربط ساعتك أو عدّاد الخطوات';

  @override
  String get connectStepsBody =>
      'نجيب خطواتك ونبضك ونومك ووزنك من ساعتك الذكية أو من الموبايل نفسه، وكلها بتفضل على موبايلك.';

  @override
  String get connectNow => 'اربط دلوقتي';

  @override
  String get recommended => 'مقترح';

  @override
  String get sourceHealthConnect => 'الساعة الذكية وتطبيقات الصحة (هيلث كونكت)';

  @override
  String get sourceHealthConnectBody =>
      'مخزن الصحة في أندرويد. بيجيب البيانات من سامسونج هيلث وجوجل فيت وفيتبت وجارمن وشاومي وغيرهم. دقيق في كل يوم وبيجيب الأيام اللي فاتت.';

  @override
  String get sourceSensor => 'حسّاس الخطوات في الموبايل';

  @override
  String get sourceSensorBody =>
      'من غير أي تطبيق تاني. بيعدّ وانت ماسك الموبايل، وبيحسب الخطوات لما تفتح التطبيق.';

  @override
  String get sourceNone => 'لسه مش متربط';

  @override
  String get healthPrivacyNote =>
      'بنقرا بس، ومش بنكتب أو نبعت أي حاجة برا موبايلك.';

  @override
  String get stepsConnected => 'اتربط! هنجيب خطواتك دلوقتي';

  @override
  String get healthConnectMissing =>
      'هيلث كونكت مش موجود. هنفتحلك صفحته عشان تنزّله.';

  @override
  String get healthConnectUpdate => 'هيلث كونكت محتاج تحديث. هنفتحلك صفحته.';

  @override
  String get healthPermissionDenied => 'محتاجين إذن قراءة الخطوات عشان نكمّل.';

  @override
  String get stepsTitle => 'الخطوات';

  @override
  String stepsOfGoal(String goal) {
    return 'من $goal خطوة';
  }

  @override
  String stepsStreak(int days) {
    return '🔥 $days يوم وصلت هدفك';
  }

  @override
  String stepsWeekAverage(String steps) {
    return 'متوسط الأسبوع: $steps';
  }

  @override
  String stepsBest(String steps) {
    return 'أحسن يوم: $steps';
  }

  @override
  String get last30Days => 'آخر 30 يوم';

  @override
  String get stepGoal => 'هدف الخطوات اليومي';

  @override
  String get stepsSource => 'مصدر البيانات';

  @override
  String lastSynced(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String get watchAppsHint =>
      'لو عندك ساعة: افتح تطبيقها (سامسونج هيلث، فيتبت، جارمن، شاومي…) وفعّل المشاركة مع هيلث كونكت، وبياناتها هتظهر هنا.';

  @override
  String get changeSource => 'غيّر المصدر';

  @override
  String get openHealthConnect => 'افتح هيلث كونكت';

  @override
  String get disconnect => 'افصل';

  @override
  String get heartRate => 'النبض';

  @override
  String restingHeartRate(int bpm) {
    return 'النبض وانت مرتاح: $bpm نبضة/دقيقة';
  }

  @override
  String averageHeartRate(int bpm) {
    return 'متوسط النهارده: $bpm نبضة/دقيقة';
  }

  @override
  String get sectionFoodHint => 'السعرات والبروتين والأكلات الجاهزة';

  @override
  String get sectionBodyHint => 'النشاط والوزن وطاقة اليوم';

  @override
  String get sectionSleepHint => 'ساعات النوم والمزاج والطاقة';

  @override
  String get sectionStepsHint => 'الهدف وآخر 30 يوم والمصدر';

  @override
  String get moneyTitle => 'الفلوس';

  @override
  String get moneyAddExpense => 'سجّل مصروف';

  @override
  String get moneyThisMonth => 'الشهر ده';

  @override
  String get moneyNoBudget => 'لسه محددتش ميزانية';

  @override
  String moneyOverBudget(Object amount) {
    return 'عدّيت الميزانية بـ $amount';
  }

  @override
  String moneyBudgetLeft(Object amount) {
    return 'فاضل $amount من الميزانية';
  }

  @override
  String get moneySetBudget => 'ميزانية الشهر';

  @override
  String get moneyBudget => 'الميزانية (جنيه)';

  @override
  String get moneyByCategory => 'الفلوس راحت فين';

  @override
  String get moneyNoExpenses => 'مفيش مصاريف متسجلة الشهر ده';

  @override
  String get moneyGoals => 'أهداف الادخار';

  @override
  String get moneyAddGoal => 'هدف ادخار جديد';

  @override
  String get moneyNoGoals => 'مفيش أهداف لسه. ضيف حاجة بتدخر لها.';

  @override
  String moneyGoalProgress(Object saved, Object target) {
    return '$saved من $target';
  }

  @override
  String get moneyGoalAdd => 'ضيف مبلغ';

  @override
  String get moneyGoalName => 'اسم الهدف';

  @override
  String get moneyGoalTarget => 'المبلغ المطلوب (جنيه)';

  @override
  String get moneyDebts => 'السلف والديون';

  @override
  String get moneyAddDebt => 'سجّل دين';

  @override
  String get moneyNoDebts => 'مفيش ديون مفتوحة. تمام.';

  @override
  String moneyDue(Object day) {
    return 'ميعادها $day';
  }

  @override
  String get moneySettle => 'اتسددت';

  @override
  String get moneyRecent => 'آخر المصاريف';

  @override
  String get moneyExpenseDeleted => 'المصروف اتمسح';

  @override
  String get moneyAmount => 'المبلغ (جنيه)';

  @override
  String get moneyNote => 'ملاحظة (اختياري)';

  @override
  String get moneyCatFood => 'أكل';

  @override
  String get moneyCatTransport => 'مواصلات';

  @override
  String get moneyCatEducation => 'مذاكرة';

  @override
  String get moneyCatEntertainment => 'ترفيه';

  @override
  String get moneyCatBills => 'فواتير';

  @override
  String get moneyCatClothes => 'هدوم';

  @override
  String get moneyCatHealth => 'صحة';

  @override
  String get moneyCatOther => 'أخرى';

  @override
  String get moneyOwedToMe => 'لي عنده';

  @override
  String get moneyIOwe => 'عليّا له';

  @override
  String get moneyDebtPerson => 'اسم الشخص';

  @override
  String get hijriTitle => 'التقويم الهجري';

  @override
  String hijriNextOccasion(Object days, Object name) {
    return '$name بعد $days يوم';
  }

  @override
  String hijriOccasionToday(Object name) {
    return '$name النهارده';
  }

  @override
  String get hijriWhiteDayToday => 'يوم أبيض: صيامه مستحب';

  @override
  String get hijriTabularNote =>
      'التواريخ بالتقويم الحسابي وقد تختلف يومًا عن التقويم المعتمد على الرؤية.';

  @override
  String get hijriOccasionMark => 'مناسبة';

  @override
  String get hijriOccasions => 'المناسبات';

  @override
  String get hijriWhiteDays => 'الأيام البيض';

  @override
  String get hijriWhiteDaysHint => '13 و14 و15 من كل شهر هجري، وصيامها مستحب.';

  @override
  String get hijriMonthMuharram => 'محرم';

  @override
  String get hijriMonthSafar => 'صفر';

  @override
  String get hijriMonthRabiAwwal => 'ربيع الأول';

  @override
  String get hijriMonthRabiThani => 'ربيع الآخر';

  @override
  String get hijriMonthJumadaAwwal => 'جمادى الأولى';

  @override
  String get hijriMonthJumadaThani => 'جمادى الآخرة';

  @override
  String get hijriMonthRajab => 'رجب';

  @override
  String get hijriMonthShaban => 'شعبان';

  @override
  String get hijriMonthRamadan => 'رمضان';

  @override
  String get hijriMonthShawwal => 'شوال';

  @override
  String get hijriMonthDhulQidah => 'ذو القعدة';

  @override
  String get hijriMonthDhulHijjah => 'ذو الحجة';

  @override
  String get hijriOccasionNewYear => 'رأس السنة الهجرية';

  @override
  String get hijriOccasionAshura => 'يوم عاشوراء';

  @override
  String get hijriOccasionMawlid => 'المولد النبوي';

  @override
  String get hijriOccasionIsraMiraj => 'الإسراء والمعراج';

  @override
  String get hijriOccasionMidShaban => 'ليلة النصف من شعبان';

  @override
  String get hijriOccasionRamadan => 'بداية رمضان';

  @override
  String get hijriOccasionLaylatAlQadr => 'ليلة القدر';

  @override
  String get hijriOccasionEidFitr => 'عيد الفطر';

  @override
  String get hijriOccasionArafah => 'يوم عرفة';

  @override
  String get hijriOccasionEidAdha => 'عيد الأضحى';

  @override
  String get fastingReminders => 'تذكير الصيام';

  @override
  String get fastingMonThu => 'الاثنين والخميس';

  @override
  String get fastingWhiteDays => 'الأيام البيض';

  @override
  String get fastingMonThuTitle => 'يوم صيام';

  @override
  String get fastingMonThuBody => 'صيام النهارده مستحب (سنة الاثنين والخميس)';

  @override
  String get fastingWhiteTitle => 'يوم أبيض';

  @override
  String get fastingWhiteBody => 'من الأيام البيض - يوم كويس للصيام';

  @override
  String get tasbeehTitle => 'المسبحة';

  @override
  String get tasbeehReset => 'تصفير الجولة';

  @override
  String get tasbeehOpenEnded => 'مفتوح';

  @override
  String tasbeehOf(Object target) {
    return 'من $target';
  }

  @override
  String get tasbeehRoundDone => 'الجولة خلصت!';

  @override
  String tasbeehTotal(Object count) {
    return 'الإجمالي $count';
  }

  @override
  String get flashcardsTitle => 'كروت المراجعة';

  @override
  String get flashcardsAdd => 'كارت جديد';

  @override
  String get flashcardsManage => 'كل الكروت';

  @override
  String get flashcardsReview => 'راجع';

  @override
  String get flashcardsEmpty => 'مفيش كروت لسه';

  @override
  String get flashcardsEmptyHint => 'ضيف سؤال وإجابته، وراجع شوية كل يوم.';

  @override
  String get flashcardsTapToReveal => 'دوس عشان تشوف الإجابة';

  @override
  String get flashcardsKnown => 'عارفها';

  @override
  String get flashcardsForgot => 'نسيتها';

  @override
  String flashcardsRemaining(Object remaining, Object reviewed) {
    return 'متبقي $remaining · خلصت $reviewed';
  }

  @override
  String get flashcardsLearnt => 'اتحفظت';

  @override
  String flashcardsStage(Object stage) {
    return 'مرحلة $stage';
  }

  @override
  String get flashcardsNoneDue => 'مفيش حاجة عليك النهارده';

  @override
  String flashcardsDueCount(Object count) {
    return 'عليك $count النهارده';
  }

  @override
  String get flashcardsQuestion => 'السؤال';

  @override
  String get flashcardsAnswer => 'الإجابة';

  @override
  String get flashcardsSubject => 'المادة (اختياري)';

  @override
  String get flashcardsNoSubject => 'من غير مادة';

  @override
  String get timetableTitle => 'جدول الأسبوع';

  @override
  String get timetableAdd => 'حصة جديدة';

  @override
  String get timetableEdit => 'تعديل الحصة';

  @override
  String get timetableEmpty => 'مفيش حصص في جدولك لسه';

  @override
  String get timetableEmptyHint =>
      'ضيف مواعيد المحاضرات والسكاشن، وهنفكرك قبل كل واحدة.';

  @override
  String timetableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حصة',
      few: '$count حصص',
      two: 'حصتين',
      one: 'حصة واحدة',
      zero: 'مفيش حصص لسه',
    );
    return '$_temp0';
  }

  @override
  String get timetableEntryTitle => 'اسم الحصة';

  @override
  String get timetableEntryTitleHint => 'مثلاً: محاضرة رياضيات';

  @override
  String get timetableLocation => 'المكان (اختياري)';

  @override
  String get timetableDay => 'اليوم';

  @override
  String get timetableStart => 'من';

  @override
  String get timetableEnd => 'لـ';

  @override
  String get timetableReminder => 'التذكير';

  @override
  String get timetableReminderNone => 'من غير تذكير';

  @override
  String timetableReminderBefore(int minutes) {
    return 'قبلها بـ $minutes دقيقة';
  }

  @override
  String timetableReminderTitle(String title) {
    return 'قرب موعد $title';
  }

  @override
  String timetableReminderBody(int minutes) {
    return 'تبدأ بعد $minutes دقيقة';
  }

  @override
  String get notesTitle => 'بنك الملاحظات';

  @override
  String get notesAdd => 'ملاحظة جديدة';

  @override
  String get notesEdit => 'تعديل الملاحظة';

  @override
  String get notesEmpty => 'مفيش ملاحظات لسه';

  @override
  String get notesNoResults => 'مفيش نتايج للبحث ده';

  @override
  String get notesEmptyHint =>
      'اكتب خلاصة كل درس، وهتلاقيها بسرعة وقت المراجعة.';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملاحظة',
      few: '$count ملاحظات',
      two: 'ملاحظتين',
      one: 'ملاحظة واحدة',
      zero: 'مفيش ملاحظات لسه',
    );
    return '$_temp0';
  }

  @override
  String get notesSearchHint => 'دوّر في الملاحظات…';

  @override
  String get notesNoteTitle => 'العنوان';

  @override
  String get notesNoteTitleHint => 'مثلاً: قوانين التفاضل';

  @override
  String get notesBody => 'الملاحظة';

  @override
  String examReminderTitle(String title) {
    return 'الامتحان قرب: $title';
  }

  @override
  String examReminderBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'فاضل $days يوم، نظم مراجعتك',
      few: 'فاضل $days أيام، نظم مراجعتك',
      two: 'فاضل يومين',
      one: 'فاضل يوم واحد، راجع الملخصات النهارده',
    );
    return '$_temp0';
  }

  @override
  String get measurementsTitle => 'المقاسات';

  @override
  String get logMeasurements => 'سجّل المقاسات';

  @override
  String get measurementsEmpty =>
      'لسه مسجلتش مقاساتك. سجّلها كل أسبوعين مثلاً وشوف التغيير.';

  @override
  String get measurementsWaist => 'الوسط';

  @override
  String get measurementsChest => 'الصدر';

  @override
  String get measurementsHips => 'الأرداف';

  @override
  String get measurementsArm => 'الذراع';

  @override
  String measurementsValue(String label, String cm) {
    return '$label: $cm سم';
  }

  @override
  String get waterReminders => 'تذكير بالمية';

  @override
  String get waterRemindersHint =>
      'فكّرك تشرب على مدار اليوم لحد ما توصل لهدفك';

  @override
  String get fajrBedtimeReminder => 'تذكير بالنوم قبل الفجر';

  @override
  String get fajrBedtimeReminderHint =>
      'يحسبلك موعد النوم عشان تصحى للفجر (8 ساعات نوم)';

  @override
  String get waterReminderTitle => 'اشرب مية 💧';

  @override
  String waterReminderBody(int remaining) {
    return 'فاضل $remaining على هدفك النهارده';
  }

  @override
  String get bedtimeReminderTitle => 'وقت النوم 🌙';

  @override
  String get bedtimeReminderBody => 'نام دلوقتي عشان تصحى للفجر منتعش';

  @override
  String get gymPlanTitle => 'خطة الأسبوع';

  @override
  String gymPlanFromLastWeek(int count) {
    return 'الأسبوع اللي فات: $count يوم';
  }

  @override
  String get gymPlanDone => 'خلّصت خطة الأسبوع ده، برافو 👏';

  @override
  String get gymPlanFullBody => 'جسم كامل';

  @override
  String get gymPlanPush => 'دفع';

  @override
  String get gymPlanPull => 'سحب';

  @override
  String get gymPlanLegs => 'رجلين';

  @override
  String get gymPlanUpper => 'علوي';

  @override
  String get gymPlanLower => 'سفلي';

  @override
  String get lifeTitle => 'الحياة';

  @override
  String get booksTitle => 'الكتب';

  @override
  String get booksAdd => 'كتاب جديد';

  @override
  String get booksEdit => 'تعديل الكتاب';

  @override
  String get booksEmpty => 'مفيش كتب في قايمتك لسه';

  @override
  String get booksEmptyHint =>
      'ضيف اللي بتقراه أو ناوي تقراه، وتابع وصلت لفين.';

  @override
  String booksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كتاب',
      few: '$count كتب',
      two: 'كتابين',
      one: 'كتاب واحد',
      zero: 'مفيش كتب',
    );
    return '$_temp0';
  }

  @override
  String booksReading(int reading, int total) {
    return 'بتقرا $reading · المجموع $total';
  }

  @override
  String get bookTitle => 'اسم الكتاب';

  @override
  String get bookAuthor => 'المؤلف (اختياري)';

  @override
  String get bookStatusWant => 'ناوي أقراه';

  @override
  String get bookStatusReading => 'بقراه';

  @override
  String get bookStatusDone => 'خلصته';

  @override
  String get bookTotalPages => 'عدد الصفحات';

  @override
  String get bookCurrentPage => 'وصلت لصفحة';

  @override
  String bookProgress(int current, int total) {
    return '$current من $total صفحة';
  }

  @override
  String get ideasTitle => 'صندوق الأفكار';

  @override
  String get ideasHint => 'اكتب الفكرة قبل ما تطير…';

  @override
  String get ideasEmpty => 'مفيش أفكار لسه';

  @override
  String get ideasEmptyHint =>
      'أي فكرة تيجي في دماغك اكتبها هنا، وارجعلها بعدين.';

  @override
  String ideasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فكرة',
      few: '$count أفكار',
      two: 'فكرتين',
      one: 'فكرة واحدة',
      zero: 'مفيش أفكار لسه',
    );
    return '$_temp0';
  }

  @override
  String get mealPlannerTitle => 'أكل الأسبوع';

  @override
  String get mealPlannerHint => 'خطط أكلك وقايمة المشتريات';

  @override
  String get mealEmpty => 'لسه متحددش';

  @override
  String get groceryTitle => 'قايمة المشتريات';

  @override
  String get groceryHint => 'ضيف حاجة تشتريها…';

  @override
  String get groceryEmpty => 'القايمة فاضية';

  @override
  String get groceryClearDone => 'امسح اللي اشتريته';

  @override
  String groceriesLeft(int count) {
    return 'فاضل $count في قايمة المشتريات';
  }

  @override
  String get yearlyGoalsTitle => 'أهداف السنة';

  @override
  String get yearlyGoalAdd => 'هدف جديد';

  @override
  String get yearlyGoalEdit => 'تعديل الهدف';

  @override
  String get yearlyGoalsEmpty => 'مفيش أهداف للسنة دي لسه';

  @override
  String get yearlyGoalsEmptyHint =>
      'حدد هدف كبير للسنة، وهنقسمهولك على الشهور والأسابيع.';

  @override
  String yearlyGoalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count هدف',
      few: '$count أهداف',
      two: 'هدفين',
      one: 'هدف واحد',
      zero: 'مفيش أهداف لسه',
    );
    return '$_temp0';
  }

  @override
  String get yearlyGoalTitle => 'الهدف';

  @override
  String get yearlyGoalTitleHint => 'مثلاً: اقرا 12 كتاب';

  @override
  String get yearlyGoalUnit => 'الوحدة';

  @override
  String get yearlyGoalUnitHint => 'كتاب، ساعة، كيلو…';

  @override
  String get yearlyGoalTarget => 'الهدف الكلي';

  @override
  String get yearlyGoalCurrent => 'وصلت لحد';

  @override
  String yearlyGoalOnTrack(int monthly, int weekly, String unit) {
    return 'ماشي كويس 👏 الهدف: $monthly $unit في الشهر · $weekly في الأسبوع';
  }

  @override
  String yearlyGoalBehind(int expected, int monthly, int weekly, String unit) {
    return 'المفروض تكون وصلت $expected $unit. الهدف: $monthly $unit في الشهر · $weekly في الأسبوع';
  }

  @override
  String get taskTopMarker => 'من الأهم';

  @override
  String get taskMakeTop => 'من أهم 3 النهارده';

  @override
  String get taskRemoveTop => 'شيلها من الأهم';

  @override
  String get taskNotToday => 'مش النهارده';

  @override
  String get taskBackToday => 'ارجعها لقايمة النهارده';

  @override
  String get taskTopFull => 'الأهم 3 مليانين، شيل واحدة الأول';

  @override
  String get taskTopToday => 'أهم 3 النهارده';

  @override
  String tasksNotToday(int count) {
    return 'مش النهارده ($count) — دوس عليها ترجع';
  }

  @override
  String get reportShareImage => 'شارك التقرير كصورة';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get appLockTitle => 'قفل التطبيق';

  @override
  String get appLockOn => 'متفعل — رقم سري عند الفتح';

  @override
  String get appLockOff => 'مش متفعل';

  @override
  String get appLocked => 'نظام مقفول';

  @override
  String get appLockEnterCurrent => 'اكتب الرقم السري الحالي';

  @override
  String get appLockNewPin => 'اختار رقم سري جديد';

  @override
  String get appLockConfirmPin => 'اكتبه تاني للتأكيد';

  @override
  String get appLockPinHint => '٤ أرقام';

  @override
  String get appLockChange => 'غيّر الرقم السري';

  @override
  String get appLockRemove => 'شيل القفل';

  @override
  String get appLockRemoved => 'اتشال قفل التطبيق';

  @override
  String get appLockSet => 'اتفعل قفل التطبيق';

  @override
  String get challengeShare => 'شارك التحدي';

  @override
  String get challengeCompare => 'قارن مع صاحبك';

  @override
  String get challengeCodeTitle => 'كود التحدي بتاعك';

  @override
  String get challengeCodeHint => 'ابعته لصاحبك وهو يدخل كوده عندك';

  @override
  String challengeShareText(String challenge, String code) {
    return 'تحدي الأسبوع في نظام: $challenge. الكود: $code';
  }

  @override
  String get challengeEnterCode => 'اكتب كود صاحبك';

  @override
  String get challengeCodeInvalid => 'الكود مش صح، اتأكد من الأرقام';

  @override
  String get challengeOtherWeek =>
      'الكود ده لأسبوع تاني، المقارنة لازم تكون في نفس الأسبوع';

  @override
  String get challengeOtherKind =>
      'كل واحد فيكم عامل تحدي مختلف، بس دي النتيجة';

  @override
  String get challengeYou => 'إنت';

  @override
  String get challengeFriend => 'صاحبك';

  @override
  String get challengeAhead => 'إنت متقدم 🎉';

  @override
  String get challengeBehind => 'صاحبك متقدم عليك';

  @override
  String get challengeTied => 'متعادلين';

  @override
  String get challengeDone2 => 'تمام';

  @override
  String get screenTimeTitle => 'وقت الشاشة';

  @override
  String get screenTimeGrantHint =>
      'عشان نعرض وقت الشاشة، فعّل صلاحية الوصول للاستخدام من إعدادات الموبايل';

  @override
  String get screenTimeGrant => 'فعّلها';

  @override
  String screenTimeToday(String duration) {
    return 'النهارده: $duration';
  }

  @override
  String screenTimeDuration(int hours, int minutes) {
    return '$hoursس $minutesد';
  }

  @override
  String get kahfReminderTitle => 'الجمعة: سورة الكهف';

  @override
  String get kahfReminderBody =>
      'اقرأ سورة الكهف النهارده، نور لك للجمعة اللي جاية';

  @override
  String get kahfReminderSwitch => 'تذكير سورة الكهف يوم الجمعة';

  @override
  String get quietHoursTitle => 'ساعات الهدوء';

  @override
  String get quietHoursSubtitle =>
      'التذكيرات في الفترة دي بتوصل من غير صوت. تنبيهات الصلاة بتفضل بصوت.';

  @override
  String get quietHoursFrom => 'من';

  @override
  String get quietHoursTo => 'إلى';

  @override
  String get dayOffToday => 'النهارده إجازة (جمّد الستريك)';

  @override
  String get dayOffClear => 'إلغاء إجازة النهارده';

  @override
  String get dayOffSet => 'تمام، النهارده إجازة. الستريك مش هيتكسر.';

  @override
  String get dayOffCleared => 'اتلغت الإجازة.';

  @override
  String get dayOffLimit => 'تقدر تجمّد يومين بس في أي 7 أيام.';

  @override
  String get appLockBiometricReason => 'افتح نظام';

  @override
  String get appLockUseBiometric => 'استخدم البصمة';

  @override
  String get appLockBiometricOn => 'الفتح بالبصمة أو الوش';

  @override
  String get appLockBiometricOff => 'إيقاف الفتح بالبصمة';

  @override
  String get appLockBiometricUnavailable =>
      'مفيش بصمة أو وش متسجّلين على الموبايل ده.';

  @override
  String get appLockBiometricEnabled =>
      'الفتح بالبصمة اتفعّل. والـ PIN لسه شغال.';

  @override
  String get appLockBiometricDisabled => 'الفتح بالبصمة اتقفل.';

  @override
  String get diaryTemplateQuickTitle => 'أسئلة سريعة';

  @override
  String get diaryQuickQ1 => 'يومي كان عامل إزاي في جملة؟';

  @override
  String get diaryQuickQ2 => 'إيه اللي مشي كويس وإيه اللي مشيش؟';

  @override
  String get diaryQuickQ3 => 'إيه حاجة هعملها أحسن بكرة؟';

  @override
  String get diaryTemplateGratitudeTitle => 'الامتنان';

  @override
  String get diaryGratitude1 => '١. أنا ممتن لـ...';

  @override
  String get diaryGratitude2 => '٢. أنا ممتن لـ...';

  @override
  String get diaryGratitude3 => '٣. أنا ممتن لـ...';

  @override
  String get weeklyReviewTitle => 'المراجعة الأسبوعية';

  @override
  String get weeklyReviewSummary => 'آخر 7 أيام';

  @override
  String get weeklyReviewScore => 'متوسط نتيجة حياتك';

  @override
  String get weeklyReviewHabits => 'تسجيلات العادات الأسبوع ده';

  @override
  String get weeklyReviewMood => 'متوسط المزاج';

  @override
  String weeklyReviewUp(int points) {
    return 'زيادة $points نقطة عن الأسبوع اللي قبله';
  }

  @override
  String weeklyReviewDown(int points) {
    return 'نقصان $points نقطة عن الأسبوع اللي قبله';
  }

  @override
  String weeklyReviewBestDay(String day, int score) {
    return 'أحسن يوم: $day ($score)';
  }

  @override
  String weeklyReviewActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم نشط',
      few: '$count أيام نشطة',
      two: 'يومين نشطين',
      one: 'يوم نشط',
      zero: 'مفيش أيام نشطة',
    );
    return '$_temp0';
  }

  @override
  String weeklyReviewSince(String date) {
    return 'الأسبوع من $date';
  }

  @override
  String moodYearTitle(int year) {
    return 'المزاج في $year';
  }

  @override
  String get moodLow => 'وحش';

  @override
  String get moodHigh => 'حلو';

  @override
  String get bestStudyTimeTitle => 'أفضل وقت للمذاكرة';

  @override
  String get bestStudyTimeEmpty =>
      'سجّل كام جلسة مذاكرة كمان وأقولك إمتى بتركز أحسن.';

  @override
  String bestStudyTimeBody(String from, String to, int percent) {
    return 'أكتر وقت بتذاكر فيه من $from لـ $to ($percent% من وقتك). حاول تحط أصعب مادة فيه.';
  }

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportCsvHint =>
      'ملف جدول لكل نوع بيانات (يفتح في Excel أو Sheets)';

  @override
  String get exportPdf => 'تقرير PDF';

  @override
  String get exportPdfHint => 'ملخص من صفحة واحدة لآخر 30 يوم';

  @override
  String get exportNothing => 'مفيش بيانات تتصدّر لسه.';

  @override
  String get pdfTitle => 'نظام: آخر 30 يوم';

  @override
  String get pdfPrayers => 'صلوات اتصلت';

  @override
  String get pdfQuran => 'صفحات القرآن';

  @override
  String get pdfStudy => 'دقائق المذاكرة';

  @override
  String get pdfWorkouts => 'تمارين';

  @override
  String get pdfHabits => 'تسجيلات العادات';

  @override
  String get pdfTasks => 'مهام اتنجزت';

  @override
  String get pdfSleep => 'متوسط النوم (ساعات)';

  @override
  String get pdfMood => 'متوسط المزاج (من 1 لـ 5)';

  @override
  String get pdfWater => 'أكواب المية';

  @override
  String get thirtyDayTitle => 'تحديات 30 يوم';

  @override
  String get thirtyDayNew => 'تحدي جديد';

  @override
  String get thirtyDayEmptyTitle => 'اختار تحدي 30 يوم';

  @override
  String get thirtyDayEmptyMessage =>
      'علامة كل يوم لمدة 30 يوم. وشارات عند 7 و14 و21 و30.';

  @override
  String get thirtyDayDone => 'مبروك! خلصت الـ30 يوم كلهم.';

  @override
  String thirtyDayProgress(int done, int streak) {
    return '$done من 30 يوم، السلسلة $streak';
  }

  @override
  String get thirtyDayTickToday => 'عملتها النهارده';

  @override
  String get thirtyDayTickedToday => 'اتعملت النهارده';

  @override
  String get goalBreakDown => 'قسّمه لمهام';

  @override
  String goalBreakDownDone(int count) {
    return 'اتضافت مهمة فيها $count خطوة شهرية';
  }

  @override
  String goalStepTitle(int month, int total, String unit) {
    return 'شهر $month: وصّل لـ $total $unit';
  }

  @override
  String get searchHint => 'ابحث في المهام والأفكار والكتب والأهداف';

  @override
  String get searchNoResults => 'مفيش نتايج';

  @override
  String get searchTitle => 'بحث';

  @override
  String get quickAddNotifTitle => 'إضافة مهمة سريعة';

  @override
  String get quickAddNotifSubtitle => 'إشعار دايم تكتب فيه مهمة وتتضاف';

  @override
  String get quickAddNotifHint => 'عنوان المهمة';

  @override
  String get quickAddNotifButton => 'أضف مهمة';

  @override
  String get ramadanTitle => 'وضع رمضان';

  @override
  String get ramadanFasted => 'صمت';

  @override
  String get ramadanTaraweeh => 'تراويح';

  @override
  String ramadanDayLabel(int day) {
    return 'يوم $day';
  }

  @override
  String ramadanDayOf(int day) {
    return 'النهاردة يوم $day من رمضان';
  }

  @override
  String ramadanStartsIn(int days) {
    return 'رمضان باقي عليه $days يوم';
  }

  @override
  String ramadanSummary(int fasted, int taraweeh) {
    return 'صمت $fasted يوم، وصليت التراويح $taraweeh ليلة';
  }

  @override
  String get zakatTitle => 'حاسبة الزكاة';

  @override
  String get zakatIntro =>
      'اكتب اللي معاك من سنة هجرية كاملة. سعر الدهب بالجرام النهاردة.';

  @override
  String get zakatCash => 'الكاش والمدخرات';

  @override
  String get zakatGoldGrams => 'الدهب (جرام)';

  @override
  String get zakatGoldPrice => 'سعر جرام الدهب';

  @override
  String get zakatOther => 'أصول تانية (بضاعة، استثمارات)';

  @override
  String get zakatDebts => 'ديون عليك دلوقتي';

  @override
  String get zakatNeedPrice => 'اكتب سعر جرام الدهب عشان النصاب يتحسب';

  @override
  String zakatDue(String amount) {
    return 'الزكاة المستحقة: $amount';
  }

  @override
  String zakatBelowNisab(String nisab) {
    return 'أقل من النصاب ($nisab). مفيش زكاة.';
  }

  @override
  String get zakatNote =>
      'النصاب 85 جرام دهب والنسبة 2.5%. ده تقدير، واسأل أهل العلم في الحالات الخاصة.';

  @override
  String get windDownTitle => 'روتين قبل النوم';

  @override
  String get windDownSubtitle => 'تذكير كل ليلة تبدأ تهدّي يومك';

  @override
  String get windDownOpen => 'وقت التذكير';

  @override
  String get windDownChecklist => 'افتح قايمة الليلة';

  @override
  String get windDownIntro => 'كام خطوة صغيرة عشان تنام أسهل.';

  @override
  String get windDownScreens => 'سيب الموبايل والشاشات';

  @override
  String get windDownLights => 'قلل الإضاءة';

  @override
  String get windDownWudu => 'اتوضى';

  @override
  String get windDownAdhkar => 'أذكار النوم';

  @override
  String get windDownAlarm => 'ظبط منبه بكرة';

  @override
  String get windDownReminderTitle => 'وقت تهدّي وتجهز للنوم';

  @override
  String get windDownReminderBody => 'سيب الشاشة وابدأ روتين النوم.';

  @override
  String get widgetNoTasks => 'مفيش مهام النهاردة';

  @override
  String get voiceNoteRecord => 'سجّل ملاحظة صوتية';

  @override
  String get voiceNoteStop => 'وقف';

  @override
  String get voiceNoteFailed => 'معرفتش أسجل. اتأكد من إذن المايك.';

  @override
  String voiceNotesCount(int count) {
    return '$count ملاحظة صوتية';
  }

  @override
  String voiceNoteLabel(int n) {
    return 'ملاحظة صوتية $n';
  }

  @override
  String get moneyThisWeek => 'الأسبوع ده';

  @override
  String get moneySetWeeklyBudget => 'ميزانية الأسبوع';

  @override
  String get moneyDisabled => 'قسم الفلوس مقفول. شغّله من إعدادات الفلوس.';

  @override
  String get sectionsTitle => 'الأقسام';

  @override
  String get sectionsSubtitle => 'اختار الأقسام اللي تظهر في التطبيق';

  @override
  String get sectionsHint =>
      'اقفل أي قسم مش محتاجه. بياناتك مش بتتمسح وترجع لما تفتحه تاني.';

  @override
  String get financeSettingsTitle => 'إعدادات الفلوس';

  @override
  String get financeSettingsSubtitle =>
      'ميزانية أسبوعية أو شهرية، حدود، وإيه اللي يظهر';

  @override
  String get financeEnable => 'قسم الفلوس';

  @override
  String get financeEnableHint => 'اقفله لو مش عايز تتابع فلوسك';

  @override
  String get financeBudgetMode => 'نظام الميزانية';

  @override
  String get financeModeMonthly => 'شهرية';

  @override
  String get financeModeWeekly => 'أسبوعية';

  @override
  String get financeModeNone => 'من غير';

  @override
  String get financeNoBudgetHint =>
      'من غير ميزانية: مفيش كارت ميزانية ولا شريط تقدم.';

  @override
  String get financeWeekStart => 'الأسبوع يبدأ يوم';

  @override
  String get financeCategoryLimits => 'حد لكل فئة (اختياري)';

  @override
  String get financeNoLimit => 'من غير حد';

  @override
  String get financeDisplay => 'إيه اللي يظهر';

  @override
  String get financeShowBudget => 'كارت الميزانية';

  @override
  String get financeShowChart => 'الصرف حسب الفئة';

  @override
  String get financeShowGoals => 'أهداف الادخار';

  @override
  String get financeShowDebts => 'السلف والديون';

  @override
  String get financeShowRecent => 'آخر المصاريف';

  @override
  String get recoveryTitle => 'الإقلاع';

  @override
  String get recoveryUrgeNow => 'عندي رغبة دلوقتي';

  @override
  String get recoveryStreakLabel => 'السلسلة الحالية';

  @override
  String get recoveryBestStreak => 'أحسن سلسلة';

  @override
  String recoveryDaysCount(int days) {
    return '$days يوم';
  }

  @override
  String get recoveryThisWeek => 'الأسبوع ده';

  @override
  String recoveryUrgesCount(int count) {
    return '$count رغبة';
  }

  @override
  String recoverySlipsCount(int count) {
    return '$count مرة وقعت';
  }

  @override
  String get recoveryResistedShare => 'عدّت من غير ما تقع';

  @override
  String get recoveryPatterns => 'أنماطك';

  @override
  String recoveryRiskyHour(String hour) {
    return 'أكتر وقت خطر: $hour';
  }

  @override
  String get recoveryTopTriggers => 'أكتر حاجة بتسبقها';

  @override
  String get recoveryNotEnoughData =>
      'لسه محتاج تسجل كام مرة عشان تطلع الأنماط';

  @override
  String get recoveryPlan => 'خطتك';

  @override
  String get recoveryReasons => 'ليه بطلت';

  @override
  String get recoveryAddReason => 'ضيف سبب';

  @override
  String get recoveryReasonsHint =>
      'اكتب سببك بكلامك، هيظهرلك في اللحظة الصعبة.';

  @override
  String get recoveryActions => 'بدائل أقل من دقيقة';

  @override
  String get recoveryAddAction => 'ضيف بديل';

  @override
  String get recoveryActionsHint =>
      'أي حاجة تعملها في أقل من دقيقة وتكسر اللحظة.';

  @override
  String recoveryHelpedTimes(int count) {
    return 'نفع $count مرة';
  }

  @override
  String get recoveryFriction => 'قلل الوصول';

  @override
  String get recoveryFrictionHint => 'خطوات تعملها مرة واحدة تخلي الوصول أصعب.';

  @override
  String recoveryFrictionProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get recoveryHistory => 'السجل';

  @override
  String get recoveryHistoryEmpty => 'مفيش حاجة متسجلة لسه';

  @override
  String get recoveryUrgeTitle => 'لحظة رغبة';

  @override
  String get recoveryTriggerQuestion => 'إيه اللي جاي في دماغك؟';

  @override
  String get recoveryTriggerSkip => 'مش مهم دلوقتي';

  @override
  String get recoveryBreatheTitle => 'خد 90 ثانية';

  @override
  String get recoveryBreatheHint =>
      'شهيق 4 ثواني، حبس 4، زفير 6. العداد بيخلص لوحده.';

  @override
  String get recoveryBreatheDone => 'خلصت';

  @override
  String get recoveryPickAction => 'اعمل حاجة منهم دلوقتي';

  @override
  String get recoveryActionDone => 'عملتها';

  @override
  String get recoveryHowIsIt => 'الرغبة راحت؟';

  @override
  String get recoveryPassed => 'عدّت';

  @override
  String get recoveryStillThere => 'لسه موجودة';

  @override
  String get recoverySlipped => 'وقعت';

  @override
  String get recoveryLogSlip => 'سجل إنك وقعت';

  @override
  String get recoverySlipLogged => 'متسجل. بكرة يوم جديد.';

  @override
  String get recoveryUrgeLogged => 'متسجل';

  @override
  String get recoveryEmergency => 'لو الرغبة قوية';

  @override
  String get recoveryRememberThis => 'افتكر ده';

  @override
  String get recoveryNoReasonYet => 'لسه مفيش سبب مكتوب. اكتب واحد في القسم.';

  @override
  String get recoveryNightReminder => 'تذكير وقت الخطر';

  @override
  String get recoveryNightReminderHint =>
      'تنبيه يومي في الوقت اللي بيطلع من سجلك إنه أخطر.';

  @override
  String get recoveryDisabled => 'قسم الإقلاع مقفول من الإعدادات';

  @override
  String get recoveryPrivacyHint =>
      'كل حاجة هنا على الموبايل بس. لو حابب، اقفل التطبيق ببصمة أو PIN من الإعدادات.';

  @override
  String get recoveryOpenPrivacy => 'افتح الإعدادات';

  @override
  String get recoveryToday => 'النهارده';

  @override
  String get recoveryDelete => 'امسح';

  @override
  String get recoveryIntensityQuestion => 'قوية قد إيه؟';

  @override
  String get recoveryIntensityLight => 'خفيفة';

  @override
  String get recoveryIntensityMedium => 'متوسطة';

  @override
  String get recoveryIntensityStrong => 'قوية';

  @override
  String get recoveryNoteHint => 'ملاحظة (اختياري)';

  @override
  String get recoverySave => 'حفظ';

  @override
  String get recoveryCancel => 'إلغاء';

  @override
  String get recoveryStartFresh => 'ابدأ من جديد';

  @override
  String get recoveryStreakRestart =>
      'السلسلة بتبدأ من جديد من هنا. مفيش كلام محاضرات.';

  @override
  String get recoveryHoursTitle => 'الرغبات على مدار اليوم';

  @override
  String get recoveryNoLogsYet =>
      'لسه مفيش سجل. أول ما تسجل، الأنماط هتظهر هنا.';

  @override
  String recoveryLoggedAt(String when) {
    return '$when';
  }

  @override
  String get recoveryAddOwn => 'ضيف بتاعك';

  @override
  String get recoveryTriggerAlone => 'لوحدي';

  @override
  String get recoveryTriggerBored => 'ملل';

  @override
  String get recoveryTriggerStressed => 'توتر';

  @override
  String get recoveryTriggerLateNight => 'وقت متأخر';

  @override
  String get recoveryTriggerPhoneInBed => 'الموبايل في السرير';

  @override
  String get recoveryTriggerImages => 'صور أو فيديوهات';

  @override
  String get recoveryTriggerSocialMedia => 'سوشيال ميديا';

  @override
  String get recoveryTriggerTired => 'تعبان';

  @override
  String get recoveryTriggerOther => 'حاجة تانية';

  @override
  String get recoveryActionWater => 'كوباية مية ساقعة';

  @override
  String get recoveryActionLeave => 'اقفل الموبايل واقعد في أوضة تانية';

  @override
  String get recoveryActionPushups => '10 ضغط';

  @override
  String get recoveryActionWudu => 'اتوضي وصلي ركعتين';

  @override
  String get recoveryActionWalk => 'اخرج مشي 5 دقايق';

  @override
  String get recoveryActionShower => 'دش بمية ساقعة';

  @override
  String get recoveryActionWrite => 'اكتب اللي حاسه في اليوميات';

  @override
  String get recoveryActionCall => 'كلم حد من صحابك';

  @override
  String get recoveryStepAppTimers =>
      'حط وقت استخدام لتطبيقات السوشيال من إعدادات الموبايل';

  @override
  String get recoveryStepBlockSites =>
      'فعّل فلتر عائلي (زي Cloudflare Family أو NextDNS) على الموبايل والواي فاي';

  @override
  String get recoveryStepGrayscale => 'شغّل الوضع الرمادي، بيقلل الإغراء';

  @override
  String get recoveryStepPhoneOut => 'خلّي الموبايل بره أوضة النوم وانزل منبه';

  @override
  String get recoveryStepSafeSearch => 'اقفل البحث الآمن في جوجل ويوتيوب';

  @override
  String get recoveryStepCleanFeed =>
      'امسح أو خبّي الحسابات والجروبات اللي بتفتح الباب';

  @override
  String get recoveryStepTellSomeone =>
      'قول لحد تثق فيه إنك بتحاول، واتفقوا إنه يسألك';

  @override
  String get reminderHealthTitle => 'تذكيرات مش متسجلة';

  @override
  String reminderHealthLine(String channel) {
    return 'تذكير «$channel» مش بيتسجل على الموبايل';
  }

  @override
  String get reminderHealthHint =>
      'اتأكد إن الإشعارات مسموحة من إعدادات الموبايل، وبعدين جرّب تاني.';

  @override
  String get reminderHealthRetry => 'جرّب تاني';
}
