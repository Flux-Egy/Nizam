import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'نظام'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In ar, this message translates to:
  /// **'رفيقك لحياة أحسن'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get navTasks;

  /// No description provided for @navHabits.
  ///
  /// In ar, this message translates to:
  /// **'العادات'**
  String get navHabits;

  /// No description provided for @navSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettings;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get add;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @enable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل'**
  String get enable;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get seeAll;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة. جرّب تاني.'**
  String get genericError;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'بكرة'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'امبارح'**
  String get yesterday;

  /// No description provided for @noDate.
  ///
  /// In ar, this message translates to:
  /// **'من غير ميعاد'**
  String get noDate;

  /// No description provided for @daysCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{0 يوم} =1{يوم واحد} =2{يومين} few{{count} أيام} many{{count} يوم} other{{count} يوم}}'**
  String daysCount(int count);

  /// No description provided for @weeksCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{0 أسبوع} =1{أسبوع واحد} =2{أسبوعين} few{{count} أسابيع} many{{count} أسبوع} other{{count} أسبوع}}'**
  String weeksCount(int count);

  /// No description provided for @greetingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الفل'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In ar, this message translates to:
  /// **'نهارك سعيد'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In ar, this message translates to:
  /// **'{greeting} يا {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @lifeScoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'سكور يومك'**
  String get lifeScoreTitle;

  /// No description provided for @scoreEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مهمة أو عادة وابدأ يومك'**
  String get scoreEmpty;

  /// No description provided for @scoreZero.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ.. أول خطوة أهم خطوة'**
  String get scoreZero;

  /// No description provided for @scoreStarted.
  ///
  /// In ar, this message translates to:
  /// **'بداية حلوة، كمّل'**
  String get scoreStarted;

  /// No description provided for @scoreGood.
  ///
  /// In ar, this message translates to:
  /// **'ماشي كويس، شد حيلك'**
  String get scoreGood;

  /// No description provided for @scoreGreat.
  ///
  /// In ar, this message translates to:
  /// **'يوم جامد! قرّبت تقفّله'**
  String get scoreGreat;

  /// No description provided for @scorePerfect.
  ///
  /// In ar, this message translates to:
  /// **'يوم مثالي.. عاش يا بطل'**
  String get scorePerfect;

  /// No description provided for @quoteAyah.
  ///
  /// In ar, this message translates to:
  /// **'آية اليوم'**
  String get quoteAyah;

  /// No description provided for @quoteHadith.
  ///
  /// In ar, this message translates to:
  /// **'حديث اليوم'**
  String get quoteHadith;

  /// No description provided for @quoteWisdom.
  ///
  /// In ar, this message translates to:
  /// **'كلمة اليوم'**
  String get quoteWisdom;

  /// No description provided for @quoteAnother.
  ///
  /// In ar, this message translates to:
  /// **'واحدة تانية'**
  String get quoteAnother;

  /// No description provided for @todayTasksTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام النهارده'**
  String get todayTasksTitle;

  /// No description provided for @todayHabitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'عادات النهارده'**
  String get todayHabitsTitle;

  /// No description provided for @noHabitsToday.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عادات مطلوبة النهارده. ارتاح شوية.'**
  String get noHabitsToday;

  /// No description provided for @andMore.
  ///
  /// In ar, this message translates to:
  /// **'و{count} كمان'**
  String andMore(int count);

  /// No description provided for @streakOf.
  ///
  /// In ar, this message translates to:
  /// **'مستمر بقالك {streak}'**
  String streakOf(String streak);

  /// No description provided for @tasksTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get tasksTitle;

  /// No description provided for @tabToday.
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get tabToday;

  /// No description provided for @tabUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'الجاي'**
  String get tabUpcoming;

  /// No description provided for @tabMatrix.
  ///
  /// In ar, this message translates to:
  /// **'المصفوفة'**
  String get tabMatrix;

  /// No description provided for @tabCompleted.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get tabCompleted;

  /// No description provided for @quickAddHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مهمة سريعة…'**
  String get quickAddHint;

  /// No description provided for @newTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المهمة'**
  String get editTask;

  /// No description provided for @taskTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'هتعمل إيه؟'**
  String get taskTitleHint;

  /// No description provided for @taskNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get taskNotesHint;

  /// No description provided for @addDate.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد'**
  String get addDate;

  /// No description provided for @addTime.
  ///
  /// In ar, this message translates to:
  /// **'ساعة'**
  String get addTime;

  /// No description provided for @priority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get priority;

  /// No description provided for @priorityNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get priorityNone;

  /// No description provided for @priorityLow.
  ///
  /// In ar, this message translates to:
  /// **'قليلة'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In ar, this message translates to:
  /// **'عالية'**
  String get priorityHigh;

  /// No description provided for @category.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get category;

  /// No description provided for @categoryStudy.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة'**
  String get categoryStudy;

  /// No description provided for @categoryGym.
  ///
  /// In ar, this message translates to:
  /// **'جيم'**
  String get categoryGym;

  /// No description provided for @categoryHome.
  ///
  /// In ar, this message translates to:
  /// **'البيت'**
  String get categoryHome;

  /// No description provided for @categoryPersonal.
  ///
  /// In ar, this message translates to:
  /// **'شخصي'**
  String get categoryPersonal;

  /// No description provided for @categoryDeen.
  ///
  /// In ar, this message translates to:
  /// **'دين'**
  String get categoryDeen;

  /// No description provided for @matrixSection.
  ///
  /// In ar, this message translates to:
  /// **'مصفوفة أيزنهاور'**
  String get matrixSection;

  /// No description provided for @urgent.
  ///
  /// In ar, this message translates to:
  /// **'مستعجلة'**
  String get urgent;

  /// No description provided for @important.
  ///
  /// In ar, this message translates to:
  /// **'مهمة'**
  String get important;

  /// No description provided for @repeat.
  ///
  /// In ar, this message translates to:
  /// **'التكرار'**
  String get repeat;

  /// No description provided for @repeatNone.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get repeatDaily;

  /// No description provided for @repeatWeekdays.
  ///
  /// In ar, this message translates to:
  /// **'أيام محددة'**
  String get repeatWeekdays;

  /// No description provided for @repeatWeekly.
  ///
  /// In ar, this message translates to:
  /// **'كل أسبوع'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In ar, this message translates to:
  /// **'كل شهر'**
  String get repeatMonthly;

  /// No description provided for @reminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير'**
  String get reminder;

  /// No description provided for @reminderNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get reminderNone;

  /// No description provided for @reminderAtTime.
  ///
  /// In ar, this message translates to:
  /// **'في الميعاد'**
  String get reminderAtTime;

  /// No description provided for @reminder10Min.
  ///
  /// In ar, this message translates to:
  /// **'قبلها بـ10 دقايق'**
  String get reminder10Min;

  /// No description provided for @reminder30Min.
  ///
  /// In ar, this message translates to:
  /// **'قبلها بنص ساعة'**
  String get reminder30Min;

  /// No description provided for @reminder1Hour.
  ///
  /// In ar, this message translates to:
  /// **'قبلها بساعة'**
  String get reminder1Hour;

  /// No description provided for @reminder1Day.
  ///
  /// In ar, this message translates to:
  /// **'قبلها بيوم'**
  String get reminder1Day;

  /// No description provided for @reminderNeedsDate.
  ///
  /// In ar, this message translates to:
  /// **'حدد ميعاد للمهمة عشان تقدر تضيف تذكير.'**
  String get reminderNeedsDate;

  /// No description provided for @subtasks.
  ///
  /// In ar, this message translates to:
  /// **'خطوات المهمة'**
  String get subtasks;

  /// No description provided for @addSubtaskHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف خطوة…'**
  String get addSubtaskHint;

  /// No description provided for @taskCompletedMessage.
  ///
  /// In ar, this message translates to:
  /// **'عاش! المهمة خلصت'**
  String get taskCompletedMessage;

  /// No description provided for @taskDeletedMessage.
  ///
  /// In ar, this message translates to:
  /// **'المهمة اتمسحت'**
  String get taskDeletedMessage;

  /// No description provided for @taskDoneAction.
  ///
  /// In ar, this message translates to:
  /// **'خلّص المهمة'**
  String get taskDoneAction;

  /// No description provided for @tasksProgress.
  ///
  /// In ar, this message translates to:
  /// **'خلصت {done} من {total}'**
  String tasksProgress(int done, int total);

  /// No description provided for @todayEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مهام النهارده'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مهام للنهارده لسه.'**
  String get todayEmptyMessage;

  /// No description provided for @todayAllDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلصت كل مهام النهارده!'**
  String get todayAllDoneTitle;

  /// No description provided for @todayAllDoneMessage.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{خلصت مهمة واحدة النهارده. عاش!} =2{خلصت مهمتين النهارده. عاش!} few{خلصت {count} مهام النهارده. عاش!} many{خلصت {count} مهمة النهارده. عاش!} other{خلصت {count} مهمة النهارده. عاش!}}'**
  String todayAllDoneMessage(int count);

  /// No description provided for @upcomingEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة جاية'**
  String get upcomingEmptyTitle;

  /// No description provided for @upcomingEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'المهام اللي ميعادها بعد النهارده أو من غير ميعاد هتظهر هنا.'**
  String get upcomingEmptyMessage;

  /// No description provided for @completedEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش مهام خلصت'**
  String get completedEmptyTitle;

  /// No description provided for @completedEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'كل مهمة تخلّصها هتلاقيها هنا.'**
  String get completedEmptyMessage;

  /// No description provided for @clearCompleted.
  ///
  /// In ar, this message translates to:
  /// **'امسح الكل'**
  String get clearCompleted;

  /// No description provided for @clearCompletedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تمسح المهام اللي خلصت؟'**
  String get clearCompletedTitle;

  /// No description provided for @clearCompletedMessage.
  ///
  /// In ar, this message translates to:
  /// **'كل المهام اللي خلصت هتتمسح نهائي.'**
  String get clearCompletedMessage;

  /// No description provided for @quadrantDoNow.
  ///
  /// In ar, this message translates to:
  /// **'مهم ومستعجل'**
  String get quadrantDoNow;

  /// No description provided for @quadrantDoNowHint.
  ///
  /// In ar, this message translates to:
  /// **'اعملها دلوقتي'**
  String get quadrantDoNowHint;

  /// No description provided for @quadrantSchedule.
  ///
  /// In ar, this message translates to:
  /// **'مهم مش مستعجل'**
  String get quadrantSchedule;

  /// No description provided for @quadrantScheduleHint.
  ///
  /// In ar, this message translates to:
  /// **'حدد لها وقت'**
  String get quadrantScheduleHint;

  /// No description provided for @quadrantQuick.
  ///
  /// In ar, this message translates to:
  /// **'مستعجل مش مهم'**
  String get quadrantQuick;

  /// No description provided for @quadrantQuickHint.
  ///
  /// In ar, this message translates to:
  /// **'خلّصها بسرعة'**
  String get quadrantQuickHint;

  /// No description provided for @quadrantLater.
  ///
  /// In ar, this message translates to:
  /// **'لا مهم ولا مستعجل'**
  String get quadrantLater;

  /// No description provided for @quadrantLaterHint.
  ///
  /// In ar, this message translates to:
  /// **'سيبها لبعدين'**
  String get quadrantLaterHint;

  /// No description provided for @matrixDragHint.
  ///
  /// In ar, this message translates to:
  /// **'دوس مطوّل على المهمة واسحبها لمربع تاني.'**
  String get matrixDragHint;

  /// No description provided for @taskReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'ميعادها: {when}'**
  String taskReminderBody(String when);

  /// No description provided for @habitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'العادات'**
  String get habitsTitle;

  /// No description provided for @newHabit.
  ///
  /// In ar, this message translates to:
  /// **'عادة جديدة'**
  String get newHabit;

  /// No description provided for @editHabit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العادة'**
  String get editHabit;

  /// No description provided for @habitsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول عادة'**
  String get habitsEmptyTitle;

  /// No description provided for @habitsEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'العادات الصغيرة هي اللي بتغيّر حياتك. ضيف عادة وابدأ.'**
  String get habitsEmptyMessage;

  /// No description provided for @habitsGoodSection.
  ///
  /// In ar, this message translates to:
  /// **'عادات بكسبها'**
  String get habitsGoodSection;

  /// No description provided for @habitsBadSection.
  ///
  /// In ar, this message translates to:
  /// **'عادات ببطّلها'**
  String get habitsBadSection;

  /// No description provided for @habitKindGood.
  ///
  /// In ar, this message translates to:
  /// **'أكسبها'**
  String get habitKindGood;

  /// No description provided for @habitKindBad.
  ///
  /// In ar, this message translates to:
  /// **'أبطّلها'**
  String get habitKindBad;

  /// No description provided for @badHabitLabel.
  ///
  /// In ar, this message translates to:
  /// **'عادة ببطّلها'**
  String get badHabitLabel;

  /// No description provided for @habitNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم العادة'**
  String get habitNameHint;

  /// No description provided for @suggestions.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات'**
  String get suggestions;

  /// No description provided for @frequency.
  ///
  /// In ar, this message translates to:
  /// **'كام مرة؟'**
  String get frequency;

  /// No description provided for @frequencyDaily.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get frequencyDaily;

  /// No description provided for @frequencySpecificDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام محددة'**
  String get frequencySpecificDays;

  /// No description provided for @frequencyTimesPerWeek.
  ///
  /// In ar, this message translates to:
  /// **'مرات في الأسبوع'**
  String get frequencyTimesPerWeek;

  /// No description provided for @timesPerWeek.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مرة في الأسبوع} =2{مرتين في الأسبوع} few{{count} مرات في الأسبوع} many{{count} مرة في الأسبوع} other{{count} مرة في الأسبوع}}'**
  String timesPerWeek(int count);

  /// No description provided for @weekProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {target} الأسبوع ده'**
  String weekProgress(int done, int target);

  /// No description provided for @icon.
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get color;

  /// No description provided for @dailyReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير'**
  String get dailyReminder;

  /// No description provided for @changeTime.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الوقت'**
  String get changeTime;

  /// No description provided for @reminderAt.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الساعة {time}'**
  String reminderAt(String time);

  /// No description provided for @trackingSince.
  ///
  /// In ar, this message translates to:
  /// **'بدأت من {date}'**
  String trackingSince(String date);

  /// No description provided for @habitDoneAction.
  ///
  /// In ar, this message translates to:
  /// **'علّم إنها اتعملت'**
  String get habitDoneAction;

  /// No description provided for @logSlip.
  ///
  /// In ar, this message translates to:
  /// **'وقعت'**
  String get logSlip;

  /// No description provided for @slippedToday.
  ///
  /// In ar, this message translates to:
  /// **'وقعت النهارده.. بكرة بداية جديدة'**
  String get slippedToday;

  /// No description provided for @daysClean.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{أول يوم.. شد حيلك} =1{يوم واحد نضيف} =2{يومين نضيف} few{{count} أيام نضيف} many{{count} يوم نضيف} other{{count} يوم نضيف}}'**
  String daysClean(int count);

  /// No description provided for @archive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In ar, this message translates to:
  /// **'رجّعها'**
  String get unarchive;

  /// No description provided for @archivedHabits.
  ///
  /// In ar, this message translates to:
  /// **'العادات المؤرشفة'**
  String get archivedHabits;

  /// No description provided for @archiveEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الأرشيف فاضي'**
  String get archiveEmpty;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In ar, this message translates to:
  /// **'تمسح العادة؟'**
  String get deleteHabitTitle;

  /// No description provided for @deleteHabitMessage.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» وكل سجلها هيتمسحوا. متأكد؟'**
  String deleteHabitMessage(String name);

  /// No description provided for @currentStreak.
  ///
  /// In ar, this message translates to:
  /// **'مستمر بقالك'**
  String get currentStreak;

  /// No description provided for @cleanStreak.
  ///
  /// In ar, this message translates to:
  /// **'نضيف بقالك'**
  String get cleanStreak;

  /// No description provided for @bestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أحسن رقم'**
  String get bestStreak;

  /// No description provided for @completionRate.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام (آخر 30 يوم)'**
  String get completionRate;

  /// No description provided for @cleanRate.
  ///
  /// In ar, this message translates to:
  /// **'أيام نضيفة (آخر 30 يوم)'**
  String get cleanRate;

  /// No description provided for @totalDone.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المرات'**
  String get totalDone;

  /// No description provided for @totalSlips.
  ///
  /// In ar, this message translates to:
  /// **'مرات الوقوع'**
  String get totalSlips;

  /// No description provided for @history.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get history;

  /// No description provided for @heatmapHintGood.
  ///
  /// In ar, this message translates to:
  /// **'دوس على أي يوم عشان تعلّمه أو تشيل العلامة.'**
  String get heatmapHintGood;

  /// No description provided for @heatmapHintBad.
  ///
  /// In ar, this message translates to:
  /// **'دوس على اليوم اللي وقعت فيه عشان تسجّله.'**
  String get heatmapHintBad;

  /// No description provided for @habitReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'وقت عادتك.. خليك مستمر 💪'**
  String get habitReminderBody;

  /// No description provided for @habitReminderBodyBad.
  ///
  /// In ar, this message translates to:
  /// **'افتكر هدفك.. انت قدّها 💪'**
  String get habitReminderBodyBad;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get settingsProfile;

  /// No description provided for @yourName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك'**
  String get yourName;

  /// No description provided for @yourNameHint.
  ///
  /// In ar, this message translates to:
  /// **'عشان نناديك بيه'**
  String get yourNameHint;

  /// No description provided for @settingsAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsAppearance;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'الثيم'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @settingsNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsNotifications;

  /// No description provided for @notificationsBlocked.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مقفولة'**
  String get notificationsBlocked;

  /// No description provided for @notificationsBlockedHint.
  ///
  /// In ar, this message translates to:
  /// **'فعّلها عشان التذكيرات توصلك.'**
  String get notificationsBlockedHint;

  /// No description provided for @taskReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير المهام'**
  String get taskReminders;

  /// No description provided for @taskRemindersHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار في ميعاد المهمة أو قبلها'**
  String get taskRemindersHint;

  /// No description provided for @habitReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير العادات'**
  String get habitReminders;

  /// No description provided for @habitRemindersHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار يومي في وقت كل عادة'**
  String get habitRemindersHint;

  /// No description provided for @settingsBackup.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get settingsBackup;

  /// No description provided for @backupShare.
  ///
  /// In ar, this message translates to:
  /// **'شارك نسخة احتياطية'**
  String get backupShare;

  /// No description provided for @backupShareHint.
  ///
  /// In ar, this message translates to:
  /// **'ابعتها لجوجل درايف أو واتساب أو إيميل'**
  String get backupShareHint;

  /// No description provided for @backupSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ نسخة على الموبايل'**
  String get backupSave;

  /// No description provided for @backupSaveHint.
  ///
  /// In ar, this message translates to:
  /// **'ملف JSON فيه كل بياناتك'**
  String get backupSaveHint;

  /// No description provided for @backupSaved.
  ///
  /// In ar, this message translates to:
  /// **'النسخة اتحفظت'**
  String get backupSaved;

  /// No description provided for @backupRestore.
  ///
  /// In ar, this message translates to:
  /// **'استرجع من نسخة'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In ar, this message translates to:
  /// **'بيستبدل البيانات الحالية ببيانات الملف'**
  String get backupRestoreHint;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسترجع نسخة احتياطية؟'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmMessage.
  ///
  /// In ar, this message translates to:
  /// **'كل البيانات الموجودة دلوقتي هتتبدل ببيانات النسخة، ومش هينفع ترجع في الخطوة دي.'**
  String get restoreConfirmMessage;

  /// No description provided for @chooseFile.
  ///
  /// In ar, this message translates to:
  /// **'اختار الملف'**
  String get chooseFile;

  /// No description provided for @restoreDone.
  ///
  /// In ar, this message translates to:
  /// **'تم استرجاع {count} عنصر'**
  String restoreDone(int count);

  /// No description provided for @restoreInvalidFile.
  ///
  /// In ar, this message translates to:
  /// **'الملف ده مش نسخة احتياطية سليمة من نظام.'**
  String get restoreInvalidFile;

  /// No description provided for @restoreNewerVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة دي معمولة بإصدار أحدث من التطبيق. حدّث التطبيق الأول.'**
  String get restoreNewerVersion;

  /// No description provided for @settingsAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get settingsAbout;

  /// No description provided for @versionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String versionLabel(String version);

  /// No description provided for @offlineFirst.
  ///
  /// In ar, this message translates to:
  /// **'بيشتغل من غير نت'**
  String get offlineFirst;

  /// No description provided for @offlineFirstHint.
  ///
  /// In ar, this message translates to:
  /// **'كل بياناتك متخزنة على موبايلك.'**
  String get offlineFirstHint;

  /// No description provided for @appearanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الثيم والألوان'**
  String get appearanceTitle;

  /// No description provided for @themeAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeAuto;

  /// No description provided for @themeClassicLight.
  ///
  /// In ar, this message translates to:
  /// **'كلاسيك فاتح'**
  String get themeClassicLight;

  /// No description provided for @themeClassicDark.
  ///
  /// In ar, this message translates to:
  /// **'كلاسيك غامق'**
  String get themeClassicDark;

  /// No description provided for @themeGlass.
  ///
  /// In ar, this message translates to:
  /// **'زجاجي'**
  String get themeGlass;

  /// No description provided for @themeMidnight.
  ///
  /// In ar, this message translates to:
  /// **'منتصف الليل'**
  String get themeMidnight;

  /// No description provided for @themeSand.
  ///
  /// In ar, this message translates to:
  /// **'رملي'**
  String get themeSand;

  /// No description provided for @themeOcean.
  ///
  /// In ar, this message translates to:
  /// **'المحيط'**
  String get themeOcean;

  /// No description provided for @accentColor.
  ///
  /// In ar, this message translates to:
  /// **'لون التمييز'**
  String get accentColor;

  /// No description provided for @accentDefault.
  ///
  /// In ar, this message translates to:
  /// **'لون الثيم الأصلي'**
  String get accentDefault;

  /// No description provided for @accentWallpaper.
  ///
  /// In ar, this message translates to:
  /// **'ألوان خلفية الموبايل'**
  String get accentWallpaper;

  /// No description provided for @accentWallpaperHint.
  ///
  /// In ar, this message translates to:
  /// **'Material You: اللون بييجي من خلفية موبايلك'**
  String get accentWallpaperHint;

  /// No description provided for @accentWallpaperUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'متاحة على أندرويد 12 وأحدث'**
  String get accentWallpaperUnavailable;

  /// No description provided for @font.
  ///
  /// In ar, this message translates to:
  /// **'الخط'**
  String get font;

  /// No description provided for @fontSample.
  ///
  /// In ar, this message translates to:
  /// **'نظّم يومك، تكسب حياتك'**
  String get fontSample;

  /// No description provided for @performance.
  ///
  /// In ar, this message translates to:
  /// **'الأداء'**
  String get performance;

  /// No description provided for @reduceBlur.
  ///
  /// In ar, this message translates to:
  /// **'تقليل التمويه'**
  String get reduceBlur;

  /// No description provided for @reduceBlurHint.
  ///
  /// In ar, this message translates to:
  /// **'شغّله لو الثيم الزجاجي تقيل على موبايلك'**
  String get reduceBlurHint;

  /// No description provided for @previewTask.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة'**
  String get previewTask;

  /// No description provided for @previewDetail.
  ///
  /// In ar, this message translates to:
  /// **'النهارده · 5:00 م'**
  String get previewDetail;

  /// No description provided for @navDeen.
  ///
  /// In ar, this message translates to:
  /// **'العبادات'**
  String get navDeen;

  /// No description provided for @deenTitle.
  ///
  /// In ar, this message translates to:
  /// **'عباداتي'**
  String get deenTitle;

  /// No description provided for @settingsWorship.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة والعبادات'**
  String get settingsWorship;

  /// No description provided for @scorePrayers.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة'**
  String get scorePrayers;

  /// No description provided for @scoreQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get scoreQuran;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerJumuah.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get prayerJumuah;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @nextPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة الجاية'**
  String get nextPrayer;

  /// No description provided for @timeLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {time}'**
  String timeLeft(String time);

  /// No description provided for @minutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String minutesShort(int minutes);

  /// No description provided for @hoursMinutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String hoursMinutesShort(int hours, int minutes);

  /// No description provided for @todayPrayersTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلوات النهارده'**
  String get todayPrayersTitle;

  /// No description provided for @prayersProgress.
  ///
  /// In ar, this message translates to:
  /// **'صليت {done} من {total}'**
  String prayersProgress(int done, int total);

  /// No description provided for @prayerStatusOnTime.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها'**
  String get prayerStatusOnTime;

  /// No description provided for @prayerOnTimeInCongregation.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها، جماعة'**
  String get prayerOnTimeInCongregation;

  /// No description provided for @prayerStatusLate.
  ///
  /// In ar, this message translates to:
  /// **'قضاء (متأخر)'**
  String get prayerStatusLate;

  /// No description provided for @prayerStatusMissed.
  ///
  /// In ar, this message translates to:
  /// **'فاتتني'**
  String get prayerStatusMissed;

  /// No description provided for @prayerNotLogged.
  ///
  /// In ar, this message translates to:
  /// **'لسه متسجلتش'**
  String get prayerNotLogged;

  /// No description provided for @prayerNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه وقتها مجاش'**
  String get prayerNotYet;

  /// No description provided for @prayerClear.
  ///
  /// In ar, this message translates to:
  /// **'امسح التسجيل'**
  String get prayerClear;

  /// No description provided for @prayerMarkPrayed.
  ///
  /// In ar, this message translates to:
  /// **'علّم إنك صليت'**
  String get prayerMarkPrayed;

  /// No description provided for @prayerRecordTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلاة {prayer}'**
  String prayerRecordTitle(String prayer);

  /// No description provided for @inCongregation.
  ///
  /// In ar, this message translates to:
  /// **'جماعة'**
  String get inCongregation;

  /// No description provided for @inCongregationHint.
  ///
  /// In ar, this message translates to:
  /// **'صليتها في جماعة أو في المسجد'**
  String get inCongregationHint;

  /// No description provided for @prayerWeekTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get prayerWeekTitle;

  /// No description provided for @prayerWeekSummary.
  ///
  /// In ar, this message translates to:
  /// **'صليت {prayed} من {total}، منهم {onTime} في وقتها'**
  String prayerWeekSummary(int prayed, int total, int onTime);

  /// No description provided for @prayerSetupTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعرف مواعيد الصلاة'**
  String get prayerSetupTitle;

  /// No description provided for @prayerSetupMessage.
  ///
  /// In ar, this message translates to:
  /// **'اختار مدينتك أو استخدم موقعك، والمواعيد بتتحسب على الموبايل من غير نت.'**
  String get prayerSetupMessage;

  /// No description provided for @chooseCity.
  ///
  /// In ar, this message translates to:
  /// **'اختار مدينتك'**
  String get chooseCity;

  /// No description provided for @noLocationYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه ماختارتش مكان'**
  String get noLocationYet;

  /// No description provided for @prayerSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد الصلاة'**
  String get prayerSettingsTitle;

  /// No description provided for @location.
  ///
  /// In ar, this message translates to:
  /// **'المكان'**
  String get location;

  /// No description provided for @useMyLocation.
  ///
  /// In ar, this message translates to:
  /// **'استخدم موقعي'**
  String get useMyLocation;

  /// No description provided for @useMyLocationHint.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة بس، والمكان بيتحفظ على موبايلك'**
  String get useMyLocationHint;

  /// No description provided for @myLocation.
  ///
  /// In ar, this message translates to:
  /// **'موقعي'**
  String get myLocation;

  /// No description provided for @findingLocation.
  ///
  /// In ar, this message translates to:
  /// **'بندوّر على موقعك…'**
  String get findingLocation;

  /// No description provided for @locationFailed.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نحدد موقعك. اتأكد إن الموقع شغال، أو اختار مدينتك.'**
  String get locationFailed;

  /// No description provided for @searchCity.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على مدينة…'**
  String get searchCity;

  /// No description provided for @calculationMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get calculationMethod;

  /// No description provided for @methodEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'الهيئة المصرية العامة للمساحة'**
  String get methodEgyptian;

  /// No description provided for @methodMwl.
  ///
  /// In ar, this message translates to:
  /// **'رابطة العالم الإسلامي'**
  String get methodMwl;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In ar, this message translates to:
  /// **'أم القرى (مكة المكرمة)'**
  String get methodUmmAlQura;

  /// No description provided for @methodKarachi.
  ///
  /// In ar, this message translates to:
  /// **'جامعة العلوم الإسلامية، كراتشي'**
  String get methodKarachi;

  /// No description provided for @methodIsna.
  ///
  /// In ar, this message translates to:
  /// **'أمريكا الشمالية (ISNA)'**
  String get methodIsna;

  /// No description provided for @asrMethod.
  ///
  /// In ar, this message translates to:
  /// **'حساب العصر'**
  String get asrMethod;

  /// No description provided for @asrStandard.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور'**
  String get asrStandard;

  /// No description provided for @asrHanafi.
  ///
  /// In ar, this message translates to:
  /// **'الحنفي'**
  String get asrHanafi;

  /// No description provided for @todayTimes.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد النهارده'**
  String get todayTimes;

  /// No description provided for @prayerReminders.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه الصلاة'**
  String get prayerReminders;

  /// No description provided for @prayerRemindersHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار أول ما يدخل وقت كل صلاة'**
  String get prayerRemindersHint;

  /// No description provided for @adhkarReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الأذكار'**
  String get adhkarReminders;

  /// No description provided for @adhkarRemindersHint.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح بعد الفجر، وأذكار المسا بعد العصر'**
  String get adhkarRemindersHint;

  /// No description provided for @prayerReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'حان الآن موعد صلاة {prayer}'**
  String prayerReminderTitle(String prayer);

  /// No description provided for @prayerReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'حسب توقيت {place}'**
  String prayerReminderBody(String place);

  /// No description provided for @adhkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get adhkarMorning;

  /// No description provided for @adhkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get adhkarEvening;

  /// No description provided for @adhkarReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'دقايق بسيطة تحفظك طول اليوم'**
  String get adhkarReminderBody;

  /// No description provided for @adhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get adhkarTitle;

  /// No description provided for @adhkarAfterPrayer.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد الصلاة'**
  String get adhkarAfterPrayer;

  /// No description provided for @adhkarSleep.
  ///
  /// In ar, this message translates to:
  /// **'أذكار النوم'**
  String get adhkarSleep;

  /// No description provided for @adhkarRestart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من الأول'**
  String get adhkarRestart;

  /// No description provided for @adhkarCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تقبّل الله منك 🤍'**
  String get adhkarCompleted;

  /// No description provided for @adhkarDoneToday.
  ///
  /// In ar, this message translates to:
  /// **'خلصتها النهارده، تقبّل الله'**
  String get adhkarDoneToday;

  /// No description provided for @adhkarProgress.
  ///
  /// In ar, this message translates to:
  /// **'خلصت {done} من {total}، دوس على الذكر عشان تعدّ'**
  String adhkarProgress(int done, int total);

  /// No description provided for @adhkarCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {total}'**
  String adhkarCountLabel(int count, int total);

  /// No description provided for @adhkarDoneCount.
  ///
  /// In ar, this message translates to:
  /// **'خلصت {count} من 4 النهارده'**
  String adhkarDoneCount(int count);

  /// No description provided for @quranTitle.
  ///
  /// In ar, this message translates to:
  /// **'وِردي من القرآن'**
  String get quranTitle;

  /// No description provided for @quranNoGoal.
  ///
  /// In ar, this message translates to:
  /// **'حدد وِرد يومي عشان تتابعه'**
  String get quranNoGoal;

  /// No description provided for @quranTodayProgress.
  ///
  /// In ar, this message translates to:
  /// **'قريت {done} من {goal} صفحة النهارده'**
  String quranTodayProgress(int done, int goal);

  /// No description provided for @quranContinueFrom.
  ///
  /// In ar, this message translates to:
  /// **'تكمّل من: {surah} · جزء {juz} · صفحة {page}'**
  String quranContinueFrom(String surah, int juz, int page);

  /// No description provided for @quranLogAction.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءة'**
  String get quranLogAction;

  /// No description provided for @quranLogTitle.
  ///
  /// In ar, this message translates to:
  /// **'قريت كام صفحة؟'**
  String get quranLogTitle;

  /// No description provided for @quranFromPage.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة'**
  String get quranFromPage;

  /// No description provided for @quranPagesRead.
  ///
  /// In ar, this message translates to:
  /// **'عدد الصفحات'**
  String get quranPagesRead;

  /// No description provided for @quranRangeSummary.
  ///
  /// In ar, this message translates to:
  /// **'{fromSurah} ص {fromPage} ← {toSurah} ص {toPage}'**
  String quranRangeSummary(
    String fromSurah,
    int fromPage,
    String toSurah,
    int toPage,
  );

  /// No description provided for @quranPagesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة واحدة} =2{صفحتين} few{{count} صفحات} other{{count} صفحة}}'**
  String quranPagesCount(int count);

  /// No description provided for @quranDailyGoal.
  ///
  /// In ar, this message translates to:
  /// **'الوِرد اليومي (صفحات)'**
  String get quranDailyGoal;

  /// No description provided for @quranGoalNone.
  ///
  /// In ar, this message translates to:
  /// **'من غير'**
  String get quranGoalNone;

  /// No description provided for @quranGoalNoneHint.
  ///
  /// In ar, this message translates to:
  /// **'مفيش هدف يومي، والقرآن مش بيدخل في سكور يومك.'**
  String get quranGoalNoneHint;

  /// No description provided for @quranGoalHint.
  ///
  /// In ar, this message translates to:
  /// **'{pages} صفحة في اليوم = ختمة كل {days} يوم تقريبًا'**
  String quranGoalHint(int pages, int days);

  /// No description provided for @quranKhatmaProgress.
  ///
  /// In ar, this message translates to:
  /// **'الختمة الحالية'**
  String get quranKhatmaProgress;

  /// No description provided for @quranKhatmas.
  ///
  /// In ar, this message translates to:
  /// **'ختمات'**
  String get quranKhatmas;

  /// No description provided for @quranStreak.
  ///
  /// In ar, this message translates to:
  /// **'أيام ورا بعض'**
  String get quranStreak;

  /// No description provided for @quranNoReadings.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش قراءات متسجلة.'**
  String get quranNoReadings;

  /// No description provided for @increase.
  ///
  /// In ar, this message translates to:
  /// **'زوّد'**
  String get increase;

  /// No description provided for @decrease.
  ///
  /// In ar, this message translates to:
  /// **'قلّل'**
  String get decrease;

  /// No description provided for @qiblaTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه القبلة'**
  String get qiblaTitle;

  /// No description provided for @qiblaNeedsLocation.
  ///
  /// In ar, this message translates to:
  /// **'اختار مدينتك الأول عشان نحسب اتجاه القبلة.'**
  String get qiblaNeedsLocation;

  /// No description provided for @qiblaBearing.
  ///
  /// In ar, this message translates to:
  /// **'{degrees}° من الشمال'**
  String qiblaBearing(int degrees);

  /// No description provided for @qiblaDistance.
  ///
  /// In ar, this message translates to:
  /// **'مكة على بعد {km} كم من {place}'**
  String qiblaDistance(int km, String place);

  /// No description provided for @qiblaWaiting.
  ///
  /// In ar, this message translates to:
  /// **'حط الموبايل مفرود قدامك…'**
  String get qiblaWaiting;

  /// No description provided for @qiblaFacing.
  ///
  /// In ar, this message translates to:
  /// **'إنت متجه للقبلة ✓'**
  String get qiblaFacing;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In ar, this message translates to:
  /// **'لف يمين {degrees}°'**
  String qiblaTurnRight(int degrees);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In ar, this message translates to:
  /// **'لف شمال {degrees}°'**
  String qiblaTurnLeft(int degrees);

  /// No description provided for @qiblaNoCompass.
  ///
  /// In ar, this message translates to:
  /// **'موبايلك مفيهوش بوصلة. استخدم الزاوية اللي تحت مع بوصلة أو خريطة.'**
  String get qiblaNoCompass;

  /// No description provided for @qiblaCalibrate.
  ///
  /// In ar, this message translates to:
  /// **'البوصلة محتاجة معايرة: حرّك الموبايل على شكل رقم 8 كام مرة.'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaHint.
  ///
  /// In ar, this message translates to:
  /// **'ابعد عن الحديد والأجهزة الكهربا عشان البوصلة تبقى دقيقة.'**
  String get qiblaHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
