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
}
