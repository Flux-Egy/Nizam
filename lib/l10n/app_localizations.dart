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

  /// No description provided for @backupProtected.
  ///
  /// In ar, this message translates to:
  /// **'نسخة محمية بكلمة سر'**
  String get backupProtected;

  /// No description provided for @backupProtectedHint.
  ///
  /// In ar, this message translates to:
  /// **'الملف يتقفل بكلمة سر قبل ما يطلع من التطبيق'**
  String get backupProtectedHint;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر النسخة'**
  String get backupPasswordTitle;

  /// No description provided for @backupPasswordMessage.
  ///
  /// In ar, this message translates to:
  /// **'من غير كلمة السر دي محدش يفتح الملف. لو نسيتها مفيش طريقة نرجّع النسخة، فخزّنها في مكان تعرفه.'**
  String get backupPasswordMessage;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordConfirmLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتبها تاني'**
  String get backupPasswordConfirmLabel;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر 8 حروف على الأقل'**
  String get backupPasswordTooShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الكلمتين مش زي بعض'**
  String get backupPasswordMismatch;

  /// No description provided for @restorePasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخة محمية بكلمة سر'**
  String get restorePasswordTitle;

  /// No description provided for @restorePasswordMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة السر اللي عملت بيها النسخة.'**
  String get restorePasswordMessage;

  /// No description provided for @restoreWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر غلط، جرّب تاني'**
  String get restoreWrongPassword;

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

  /// No description provided for @modulesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أقسامك'**
  String get modulesTitle;

  /// No description provided for @plannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة اليوم'**
  String get plannerTitle;

  /// No description provided for @studyTitle.
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة'**
  String get studyTitle;

  /// No description provided for @gymTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجيم'**
  String get gymTitle;

  /// No description provided for @nutritionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأكل والمية'**
  String get nutritionTitle;

  /// No description provided for @sleepMoodTitle.
  ///
  /// In ar, this message translates to:
  /// **'النوم والمزاج'**
  String get sleepMoodTitle;

  /// No description provided for @statsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get statsTitle;

  /// No description provided for @scoreStudy.
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة'**
  String get scoreStudy;

  /// No description provided for @scoreWater.
  ///
  /// In ar, this message translates to:
  /// **'المية'**
  String get scoreWater;

  /// No description provided for @plannerEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة تتخطط'**
  String get plannerEmptyTitle;

  /// No description provided for @plannerEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مهام النهارده، أو حدد هدف مذاكرة أو وِرد قرآن، أو اختار مدينتك عشان الصلوات تظهر في الخطة.'**
  String get plannerEmptyMessage;

  /// No description provided for @plannerSummary.
  ///
  /// In ar, this message translates to:
  /// **'متخطط لك {time} شغل حوالين الصلوات'**
  String plannerSummary(String time);

  /// No description provided for @plannerNoRoom.
  ///
  /// In ar, this message translates to:
  /// **'مش هيلحق النهارده'**
  String get plannerNoRoom;

  /// No description provided for @plannerNoRoomHint.
  ///
  /// In ar, this message translates to:
  /// **'مفيش وقت فاضي كفاية في يومك لدول. أجّل حاجة أو مدّ يومك من الأهداف.'**
  String get plannerNoRoomHint;

  /// No description provided for @planStudy.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة'**
  String get planStudy;

  /// No description provided for @planQuran.
  ///
  /// In ar, this message translates to:
  /// **'وِرد القرآن ({pages} صفحة)'**
  String planQuran(int pages);

  /// No description provided for @planRest.
  ///
  /// In ar, this message translates to:
  /// **'راحة {minutes} د'**
  String planRest(int minutes);

  /// No description provided for @thisWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده'**
  String get thisWeek;

  /// No description provided for @studyStreak.
  ///
  /// In ar, this message translates to:
  /// **'أيام ورا بعض'**
  String get studyStreak;

  /// No description provided for @logStudyTime.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وقت مذاكرة'**
  String get logStudyTime;

  /// No description provided for @subjects.
  ///
  /// In ar, this message translates to:
  /// **'المواد'**
  String get subjects;

  /// No description provided for @subjectsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ضيف المواد اللي بتذاكرها عشان نحسب وقتك لكل مادة.'**
  String get subjectsEmpty;

  /// No description provided for @addSubject.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مادة'**
  String get addSubject;

  /// No description provided for @editSubject.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المادة'**
  String get editSubject;

  /// No description provided for @subjectNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المادة'**
  String get subjectNameHint;

  /// No description provided for @weeklyGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدف الأسبوع'**
  String get weeklyGoal;

  /// No description provided for @minutesOfGoal.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} من {goal} د'**
  String minutesOfGoal(int minutes, int goal);

  /// No description provided for @exams.
  ///
  /// In ar, this message translates to:
  /// **'الامتحانات'**
  String get exams;

  /// No description provided for @examsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش امتحانات جاية.'**
  String get examsEmpty;

  /// No description provided for @addExam.
  ///
  /// In ar, this message translates to:
  /// **'ضيف امتحان'**
  String get addExam;

  /// No description provided for @examTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'امتحان إيه؟'**
  String get examTitleHint;

  /// No description provided for @examIn.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =0{النهارده!} =1{بكرة} =2{بعد يومين} few{بعد {days} أيام} other{بعد {days} يوم}}'**
  String examIn(int days);

  /// No description provided for @studyNoSessions.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش مذاكرة متسجلة.'**
  String get studyNoSessions;

  /// No description provided for @minutesLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدقايق'**
  String get minutesLabel;

  /// No description provided for @startFocus.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ تركيز'**
  String get startFocus;

  /// No description provided for @focusTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت التركيز'**
  String get focusTitle;

  /// No description provided for @focusReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get focusReady;

  /// No description provided for @focusRunning.
  ///
  /// In ar, this message translates to:
  /// **'ركّز…'**
  String get focusRunning;

  /// No description provided for @restRunning.
  ///
  /// In ar, this message translates to:
  /// **'استريح'**
  String get restRunning;

  /// No description provided for @focusBlocksDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصت {count} جلسة النهارده في الشاشة دي'**
  String focusBlocksDone(int count);

  /// No description provided for @stopAndSave.
  ///
  /// In ar, this message translates to:
  /// **'وقّف واحفظ'**
  String get stopAndSave;

  /// No description provided for @skipRest.
  ///
  /// In ar, this message translates to:
  /// **'اقطع الراحة'**
  String get skipRest;

  /// No description provided for @focusHint.
  ///
  /// In ar, this message translates to:
  /// **'{focus} دقيقة تركيز، بعدها {rest} دقايق راحة. الوقت بيتسجل لوحده.'**
  String focusHint(int focus, int rest);

  /// No description provided for @focusDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلصت جلسة التركيز 🎉'**
  String get focusDoneTitle;

  /// No description provided for @focusDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'خد راحة قصيرة، اشرب مية وحرّك جسمك.'**
  String get focusDoneBody;

  /// No description provided for @restDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'الراحة خلصت'**
  String get restDoneTitle;

  /// No description provided for @restDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'يلا جلسة كمان؟'**
  String get restDoneBody;

  /// No description provided for @newWorkout.
  ///
  /// In ar, this message translates to:
  /// **'تمرين جديد'**
  String get newWorkout;

  /// No description provided for @editWorkout.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التمرين'**
  String get editWorkout;

  /// No description provided for @workoutNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم التمرين (Push، رجل…)'**
  String get workoutNameHint;

  /// No description provided for @templates.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من جاهز'**
  String get templates;

  /// No description provided for @durationLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get durationLabel;

  /// No description provided for @exerciseHint.
  ///
  /// In ar, this message translates to:
  /// **'التمرين'**
  String get exerciseHint;

  /// No description provided for @reps.
  ///
  /// In ar, this message translates to:
  /// **'العدات'**
  String get reps;

  /// No description provided for @weightKg.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get weightKg;

  /// No description provided for @addSet.
  ///
  /// In ar, this message translates to:
  /// **'ضيف سِت'**
  String get addSet;

  /// No description provided for @workoutsThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه مفيش تمرين الأسبوع ده} =1{تمرين واحد الأسبوع ده} =2{تمرينين الأسبوع ده} few{{count} تمارين الأسبوع ده} other{{count} تمرين الأسبوع ده}}'**
  String workoutsThisWeek(int count);

  /// No description provided for @volumeThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'حجم التمرين: {kg} كجم'**
  String volumeThisWeek(String kg);

  /// No description provided for @personalRecords.
  ///
  /// In ar, this message translates to:
  /// **'أرقامك القياسية'**
  String get personalRecords;

  /// No description provided for @setLabel.
  ///
  /// In ar, this message translates to:
  /// **'{kg} كجم × {reps}'**
  String setLabel(String kg, int reps);

  /// No description provided for @setsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} سِت'**
  String setsCount(int count);

  /// No description provided for @workoutsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش تمارين. ابدأ أول تمرين ليك!'**
  String get workoutsEmpty;

  /// No description provided for @water.
  ///
  /// In ar, this message translates to:
  /// **'المية'**
  String get water;

  /// No description provided for @glasses.
  ///
  /// In ar, this message translates to:
  /// **'كوبايات'**
  String get glasses;

  /// No description provided for @glassesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} كوباية'**
  String glassesCount(int count);

  /// No description provided for @addGlass.
  ///
  /// In ar, this message translates to:
  /// **'كوباية كمان'**
  String get addGlass;

  /// No description provided for @todayFood.
  ///
  /// In ar, this message translates to:
  /// **'أكل النهارده'**
  String get todayFood;

  /// No description provided for @caloriesTotal.
  ///
  /// In ar, this message translates to:
  /// **'{count} سعرة'**
  String caloriesTotal(int count);

  /// No description provided for @caloriesOfTarget.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {target} سعرة'**
  String caloriesOfTarget(int count, int target);

  /// No description provided for @proteinTotal.
  ///
  /// In ar, this message translates to:
  /// **'{grams} جم بروتين'**
  String proteinTotal(int grams);

  /// No description provided for @proteinOfTarget.
  ///
  /// In ar, this message translates to:
  /// **'{grams} من {target} جم بروتين'**
  String proteinOfTarget(int grams, int target);

  /// No description provided for @mealsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مسجلتش أكل النهارده.'**
  String get mealsEmpty;

  /// No description provided for @addMeal.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أكلة'**
  String get addMeal;

  /// No description provided for @mealNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: كشري'**
  String get mealNameHint;

  /// No description provided for @mealBreakfast.
  ///
  /// In ar, this message translates to:
  /// **'فطار'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In ar, this message translates to:
  /// **'غدا'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In ar, this message translates to:
  /// **'عشا'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In ar, this message translates to:
  /// **'سناك'**
  String get mealSnack;

  /// No description provided for @calories.
  ///
  /// In ar, this message translates to:
  /// **'السعرات'**
  String get calories;

  /// No description provided for @proteinGrams.
  ///
  /// In ar, this message translates to:
  /// **'البروتين (جم)'**
  String get proteinGrams;

  /// No description provided for @lastNightSleep.
  ///
  /// In ar, this message translates to:
  /// **'نوم امبارح'**
  String get lastNightSleep;

  /// No description provided for @bedtime.
  ///
  /// In ar, this message translates to:
  /// **'نمت'**
  String get bedtime;

  /// No description provided for @wakeTime.
  ///
  /// In ar, this message translates to:
  /// **'صحيت'**
  String get wakeTime;

  /// No description provided for @sleptHours.
  ///
  /// In ar, this message translates to:
  /// **'نمت {hours} ساعة'**
  String sleptHours(String hours);

  /// No description provided for @sleepQuality.
  ///
  /// In ar, this message translates to:
  /// **'جودة النوم'**
  String get sleepQuality;

  /// No description provided for @howAreYou.
  ///
  /// In ar, this message translates to:
  /// **'عامل إيه النهارده؟'**
  String get howAreYou;

  /// No description provided for @mood.
  ///
  /// In ar, this message translates to:
  /// **'المزاج'**
  String get mood;

  /// No description provided for @energy.
  ///
  /// In ar, this message translates to:
  /// **'الطاقة'**
  String get energy;

  /// No description provided for @dayNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'حاجة عايز تفتكرها عن النهارده؟'**
  String get dayNoteHint;

  /// No description provided for @sleepHoursChart.
  ///
  /// In ar, this message translates to:
  /// **'ساعات النوم'**
  String get sleepHoursChart;

  /// No description provided for @moodChart.
  ///
  /// In ar, this message translates to:
  /// **'المزاج'**
  String get moodChart;

  /// No description provided for @goalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهدافي'**
  String get goalsTitle;

  /// No description provided for @goalsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة والمية والأكل وخطة اليوم'**
  String get goalsSubtitle;

  /// No description provided for @goalsHint.
  ///
  /// In ar, this message translates to:
  /// **'كل هدف بتحدده بيدخل في سكور يومك. سيبه \'من غير\' لو مش عايز تتابعه.'**
  String get goalsHint;

  /// No description provided for @goalsDaily.
  ///
  /// In ar, this message translates to:
  /// **'أهداف كل يوم'**
  String get goalsDaily;

  /// No description provided for @studyDailyGoal.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة'**
  String get studyDailyGoal;

  /// No description provided for @waterTarget.
  ///
  /// In ar, this message translates to:
  /// **'مية'**
  String get waterTarget;

  /// No description provided for @calorieTarget.
  ///
  /// In ar, this message translates to:
  /// **'سعرات'**
  String get calorieTarget;

  /// No description provided for @proteinTarget.
  ///
  /// In ar, this message translates to:
  /// **'بروتين'**
  String get proteinTarget;

  /// No description provided for @focusLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة التركيز'**
  String get focusLength;

  /// No description provided for @breakLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة الراحة'**
  String get breakLength;

  /// No description provided for @dayStarts.
  ///
  /// In ar, this message translates to:
  /// **'يومي بيبدأ'**
  String get dayStarts;

  /// No description provided for @dayEnds.
  ///
  /// In ar, this message translates to:
  /// **'يومي بيخلص'**
  String get dayEnds;

  /// No description provided for @dailyReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get dailyReview;

  /// No description provided for @dailyReviewHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار بالليل تشوف فيه يومك ونصايح لبكرة'**
  String get dailyReviewHint;

  /// No description provided for @reminderTime.
  ///
  /// In ar, this message translates to:
  /// **'الميعاد'**
  String get reminderTime;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع يومك 🌙'**
  String get reviewTitle;

  /// No description provided for @reviewBody.
  ///
  /// In ar, this message translates to:
  /// **'شوف عملت إيه النهارده وجهّز لبكرة.'**
  String get reviewBody;

  /// No description provided for @insightsTitle.
  ///
  /// In ar, this message translates to:
  /// **'نصايح ليك'**
  String get insightsTitle;

  /// No description provided for @insightsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل كام يوم كمان وهنبدأ نديك ملاحظات عن نفسك.'**
  String get insightsEmpty;

  /// No description provided for @insightSleepMood.
  ///
  /// In ar, this message translates to:
  /// **'مزاجك في الأيام اللي بتنام فيها 7 ساعات أو أكتر {good}/5، وفي الباقي {bad}/5. النوم بيفرق معاك!'**
  String insightSleepMood(String good, String bad);

  /// No description provided for @insightPrayersUp.
  ///
  /// In ar, this message translates to:
  /// **'صليت {now} صلاة في وقتها الأسبوع ده مقابل {before} اللي قبله. ما شاء الله، كمّل!'**
  String insightPrayersUp(int now, int before);

  /// No description provided for @insightPrayersDown.
  ///
  /// In ar, this message translates to:
  /// **'صلوات الوقت قلّت: {now} الأسبوع ده مقابل {before}. فعّل تنبيه الصلاة وحاول تتوضى أول ما الأذان يأذن.'**
  String insightPrayersDown(int now, int before);

  /// No description provided for @insightStudyBelow.
  ///
  /// In ar, this message translates to:
  /// **'متوسط مذاكرتك {avg} دقيقة في اليوم من هدف {goal}. جرّب جلسة تركيز زيادة الصبح بدري.'**
  String insightStudyBelow(int avg, int goal);

  /// No description provided for @insightStudyStreak.
  ///
  /// In ar, this message translates to:
  /// **'بقالك {days} يوم بتذاكر ورا بعض. ماتقطعش السلسلة!'**
  String insightStudyStreak(int days);

  /// No description provided for @insightBestDay.
  ///
  /// In ar, this message translates to:
  /// **'أحسن يوم ليك الأسبوع ده كان {day} بسكور {score}%. إيه اللي عملته وتقدر تكرره؟'**
  String insightBestDay(String day, int score);

  /// No description provided for @insightLateBedtime.
  ///
  /// In ar, this message translates to:
  /// **'متوسط نومك الساعة {time}. النوم بدري بيسهّل الفجر ويقوّي تركيزك.'**
  String insightLateBedtime(String time);

  /// No description provided for @insightNoWorkout.
  ///
  /// In ar, this message translates to:
  /// **'لسه متمرنتش الأسبوع ده. حتى 20 دقيقة في البيت تفرق.'**
  String get insightNoWorkout;

  /// No description provided for @insightLowWater.
  ///
  /// In ar, this message translates to:
  /// **'بتشرب {avg} كوبايات في المتوسط من هدف {target}. خلّي إزازة مية جنبك وانت بتذاكر.'**
  String insightLowWater(int avg, int target);

  /// No description provided for @insightHabitsAtRisk.
  ///
  /// In ar, this message translates to:
  /// **'لسه فاضل {count} عادة النهارده. لسه فيه وقت تحافظ على السلسلة!'**
  String insightHabitsAtRisk(int count);

  /// No description provided for @insightSteadyWeek.
  ///
  /// In ar, this message translates to:
  /// **'{days} أيام الأسبوع ده بمتوسط {score}%. ثبات جامد!'**
  String insightSteadyWeek(int days, int score);

  /// No description provided for @averageScore.
  ///
  /// In ar, this message translates to:
  /// **'متوسط سكورك الأسبوع ده {score}%'**
  String averageScore(int score);

  /// No description provided for @statsNoScores.
  ///
  /// In ar, this message translates to:
  /// **'السكور بيتسجل كل يوم من النهارده.'**
  String get statsNoScores;

  /// No description provided for @onTimeThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {total} صلاة في وقتها آخر 7 أيام'**
  String onTimeThisWeek(int count, int total);

  /// No description provided for @studyThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'ذاكرت {time} الأسبوع ده'**
  String studyThisWeek(String time);

  /// No description provided for @statsNoSleep.
  ///
  /// In ar, this message translates to:
  /// **'سجّل نومك من \'النوم والمزاج\'.'**
  String get statsNoSleep;

  /// No description provided for @averageSleep.
  ///
  /// In ar, this message translates to:
  /// **'متوسط نومك {hours} ساعة'**
  String averageSleep(String hours);

  /// No description provided for @averageMood.
  ///
  /// In ar, this message translates to:
  /// **'متوسط مزاجك {mood}/5'**
  String averageMood(String mood);

  /// No description provided for @habitsRate.
  ///
  /// In ar, this message translates to:
  /// **'التزامك بالعادات آخر 30 يوم {rate}%'**
  String habitsRate(int rate);

  /// No description provided for @achievementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievementsTitle;

  /// No description provided for @streaksTitle.
  ///
  /// In ar, this message translates to:
  /// **'سلاسلك'**
  String get streaksTitle;

  /// No description provided for @bestStreakValue.
  ///
  /// In ar, this message translates to:
  /// **'أحسن: {value}'**
  String bestStreakValue(String value);

  /// No description provided for @badgesUnlocked.
  ///
  /// In ar, this message translates to:
  /// **'فتحت {count} من {total} وسام'**
  String badgesUnlocked(int count, int total);

  /// No description provided for @progressOf.
  ///
  /// In ar, this message translates to:
  /// **'{value} / {target}'**
  String progressOf(String value, String target);

  /// No description provided for @hoursCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ساعة} =2{ساعتين} few{{count} ساعات} other{{count} ساعة}}'**
  String hoursCount(int count);

  /// No description provided for @badgePrayerStreak.
  ///
  /// In ar, this message translates to:
  /// **'الصلوات الخمس ورا بعض'**
  String get badgePrayerStreak;

  /// No description provided for @badgePrayersOnTime.
  ///
  /// In ar, this message translates to:
  /// **'صلوات في وقتها'**
  String get badgePrayersOnTime;

  /// No description provided for @badgeCongregation.
  ///
  /// In ar, this message translates to:
  /// **'صلاة الجماعة'**
  String get badgeCongregation;

  /// No description provided for @badgeKhatmas.
  ///
  /// In ar, this message translates to:
  /// **'ختمات القرآن'**
  String get badgeKhatmas;

  /// No description provided for @badgeStudyHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات مذاكرة'**
  String get badgeStudyHours;

  /// No description provided for @badgeStudyStreak.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة كل يوم'**
  String get badgeStudyStreak;

  /// No description provided for @badgeWorkouts.
  ///
  /// In ar, this message translates to:
  /// **'تمارين'**
  String get badgeWorkouts;

  /// No description provided for @badgeGymWeeks.
  ///
  /// In ar, this message translates to:
  /// **'أسابيع جيم ورا بعض'**
  String get badgeGymWeeks;

  /// No description provided for @badgeAdhkarStreak.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح والمساء'**
  String get badgeAdhkarStreak;

  /// No description provided for @badgeHabitStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول سلسلة عادة'**
  String get badgeHabitStreak;

  /// No description provided for @badgeTasksDone.
  ///
  /// In ar, this message translates to:
  /// **'مهام خلصت'**
  String get badgeTasksDone;

  /// No description provided for @badgeChallenges.
  ///
  /// In ar, this message translates to:
  /// **'تحديات كسبتها'**
  String get badgeChallenges;

  /// No description provided for @tierLocked.
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get tierLocked;

  /// No description provided for @tierBronze.
  ///
  /// In ar, this message translates to:
  /// **'برونزي'**
  String get tierBronze;

  /// No description provided for @tierSilver.
  ///
  /// In ar, this message translates to:
  /// **'فضي'**
  String get tierSilver;

  /// No description provided for @tierGold.
  ///
  /// In ar, this message translates to:
  /// **'ذهبي'**
  String get tierGold;

  /// No description provided for @tierPlatinum.
  ///
  /// In ar, this message translates to:
  /// **'بلاتيني'**
  String get tierPlatinum;

  /// No description provided for @tierDiamond.
  ///
  /// In ar, this message translates to:
  /// **'ألماظ'**
  String get tierDiamond;

  /// No description provided for @tierLegend.
  ///
  /// In ar, this message translates to:
  /// **'أسطورة {level}'**
  String tierLegend(int level);

  /// No description provided for @streakPrayers.
  ///
  /// In ar, this message translates to:
  /// **'الصلوات الخمس'**
  String get streakPrayers;

  /// No description provided for @streakStudy.
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة'**
  String get streakStudy;

  /// No description provided for @streakQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get streakQuran;

  /// No description provided for @streakAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get streakAdhkar;

  /// No description provided for @streakGym.
  ///
  /// In ar, this message translates to:
  /// **'الجيم (أسابيع)'**
  String get streakGym;

  /// No description provided for @streakHabits.
  ///
  /// In ar, this message translates to:
  /// **'أطول عادة'**
  String get streakHabits;

  /// No description provided for @streakGoodDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام فوق 70%'**
  String get streakGoodDays;

  /// No description provided for @weeklyChallenge.
  ///
  /// In ar, this message translates to:
  /// **'تحدي الأسبوع'**
  String get weeklyChallenge;

  /// No description provided for @acceptChallenge.
  ///
  /// In ar, this message translates to:
  /// **'قبلت التحدي'**
  String get acceptChallenge;

  /// No description provided for @anotherChallenge.
  ///
  /// In ar, this message translates to:
  /// **'تحدي تاني'**
  String get anotherChallenge;

  /// No description provided for @challengeDone.
  ///
  /// In ar, this message translates to:
  /// **'كسبت التحدي! 🏆'**
  String get challengeDone;

  /// No description provided for @challengeFiveOnTime.
  ///
  /// In ar, this message translates to:
  /// **'صلي الخمس صلوات في وقتها 5 أيام'**
  String get challengeFiveOnTime;

  /// No description provided for @challengeFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر في وقته كل يوم'**
  String get challengeFajr;

  /// No description provided for @challengeQuran.
  ///
  /// In ar, this message translates to:
  /// **'اقرا 50 صفحة قرآن'**
  String get challengeQuran;

  /// No description provided for @challengeStudy.
  ///
  /// In ar, this message translates to:
  /// **'ذاكر 10 ساعات'**
  String get challengeStudy;

  /// No description provided for @challengeWorkouts.
  ///
  /// In ar, this message translates to:
  /// **'اتمرن 3 مرات'**
  String get challengeWorkouts;

  /// No description provided for @challengeAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح والمساء 5 أيام'**
  String get challengeAdhkar;

  /// No description provided for @challengeWater.
  ///
  /// In ar, this message translates to:
  /// **'اشرب هدفك من المية 5 أيام'**
  String get challengeWater;

  /// No description provided for @challengeSleep.
  ///
  /// In ar, this message translates to:
  /// **'نام 7 ساعات أو أكتر 5 ليالي'**
  String get challengeSleep;

  /// No description provided for @challengeCongregation.
  ///
  /// In ar, this message translates to:
  /// **'صلي 10 صلوات جماعة'**
  String get challengeCongregation;

  /// No description provided for @revisionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة المتباعدة'**
  String get revisionTitle;

  /// No description provided for @revisionEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ضيف أي درس خلصته، وهنفكرك تراجعه بعد يوم و3 و7 و21 و60 يوم عشان يثبت في دماغك.'**
  String get revisionEmpty;

  /// No description provided for @revisionSummary.
  ///
  /// In ar, this message translates to:
  /// **'{due} للمراجعة النهارده · {learnt} اتثبتوا'**
  String revisionSummary(int due, int learnt);

  /// No description provided for @revisionStage.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة {stage} من {total}'**
  String revisionStage(int stage, int total);

  /// No description provided for @revisionAdd.
  ///
  /// In ar, this message translates to:
  /// **'درس للمراجعة'**
  String get revisionAdd;

  /// No description provided for @revisionTopicHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم الدرس أو الجزء'**
  String get revisionTopicHint;

  /// No description provided for @reviewedAction.
  ///
  /// In ar, this message translates to:
  /// **'راجعته'**
  String get reviewedAction;

  /// No description provided for @planRevision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة: {topic}'**
  String planRevision(String topic);

  /// No description provided for @reportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الشهر'**
  String get reportTitle;

  /// No description provided for @previousMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي بعده'**
  String get nextMonth;

  /// No description provided for @reportHeadline.
  ///
  /// In ar, this message translates to:
  /// **'اتحسنت في {better} من {total} حاجات عن الشهر اللي فات'**
  String reportHeadline(int better, int total);

  /// No description provided for @reportScore.
  ///
  /// In ar, this message translates to:
  /// **'متوسط سكورك {score}% (الشهر اللي فات {previous}%)'**
  String reportScore(int score, int previous);

  /// No description provided for @reportBestDay.
  ///
  /// In ar, this message translates to:
  /// **'أحسن يوم: {day} بسكور {score}%'**
  String reportBestDay(String day, int score);

  /// No description provided for @reportPrayersOnTime.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة في وقتها'**
  String get reportPrayersOnTime;

  /// No description provided for @reportQuranPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات القرآن'**
  String get reportQuranPages;

  /// No description provided for @reportStudy.
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة'**
  String get reportStudy;

  /// No description provided for @reportWorkouts.
  ///
  /// In ar, this message translates to:
  /// **'التمارين'**
  String get reportWorkouts;

  /// No description provided for @reportHabits.
  ///
  /// In ar, this message translates to:
  /// **'العادات اللي اتعملت'**
  String get reportHabits;

  /// No description provided for @reportTasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام اللي خلصت'**
  String get reportTasks;

  /// No description provided for @reportSleep.
  ///
  /// In ar, this message translates to:
  /// **'متوسط النوم (ساعات)'**
  String get reportSleep;

  /// No description provided for @reportHint.
  ///
  /// In ar, this message translates to:
  /// **'قارن نفسك بنفسك بس. كل شهر أحسن من اللي قبله.'**
  String get reportHint;

  /// No description provided for @beatLastTime.
  ///
  /// In ar, this message translates to:
  /// **'آخر مرة: {kg} كجم × {reps}، اكسرها!'**
  String beatLastTime(String kg, int reps);

  /// No description provided for @insightNeverMissTwice.
  ///
  /// In ar, this message translates to:
  /// **'فوّت {count} عادة امبارح. فوّت مرة عادي، بس ماتفوّتش مرتين ورا بعض!'**
  String insightNeverMissTwice(int count);

  /// No description provided for @insightReflection.
  ///
  /// In ar, this message translates to:
  /// **'آخر الأسبوع: اكتب جملة واحدة في ملاحظة النهارده، هتعمل إيه أحسن الأسبوع الجاي؟'**
  String get insightReflection;

  /// No description provided for @mushafTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get mushafTitle;

  /// No description provided for @openMushaf.
  ///
  /// In ar, this message translates to:
  /// **'افتح المصحف'**
  String get openMushaf;

  /// No description provided for @surahsTab.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get surahsTab;

  /// No description provided for @juzTab.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get juzTab;

  /// No description provided for @continueReading.
  ///
  /// In ar, this message translates to:
  /// **'كمّل القراءة'**
  String get continueReading;

  /// No description provided for @mushafPageOf.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · صفحة {page}'**
  String mushafPageOf(String surah, int page);

  /// No description provided for @searchSurah.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على سورة…'**
  String get searchSurah;

  /// No description provided for @juzNumber.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {number}'**
  String juzNumber(int number);

  /// No description provided for @meccan.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get medinan;

  /// No description provided for @ayahCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} آية'**
  String ayahCount(int count);

  /// No description provided for @pageShort.
  ///
  /// In ar, this message translates to:
  /// **'ص {page}'**
  String pageShort(int page);

  /// No description provided for @mushafMode.
  ///
  /// In ar, this message translates to:
  /// **'عربي / ترجمة'**
  String get mushafMode;

  /// No description provided for @textSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get textSize;

  /// No description provided for @readUpToHere.
  ///
  /// In ar, this message translates to:
  /// **'قريت لحد هنا'**
  String get readUpToHere;

  /// No description provided for @mushafLogged.
  ///
  /// In ar, this message translates to:
  /// **'اتسجّل {count} صفحة في وِردك'**
  String mushafLogged(int count);

  /// No description provided for @ayahNumber.
  ///
  /// In ar, this message translates to:
  /// **'آية {number}'**
  String ayahNumber(int number);

  /// No description provided for @copyAyah.
  ///
  /// In ar, this message translates to:
  /// **'انسخ الآية'**
  String get copyAyah;

  /// No description provided for @themeGlassLight.
  ///
  /// In ar, this message translates to:
  /// **'زجاجي فاتح'**
  String get themeGlassLight;

  /// No description provided for @themeRose.
  ///
  /// In ar, this message translates to:
  /// **'وردي'**
  String get themeRose;

  /// No description provided for @themeLavender.
  ///
  /// In ar, this message translates to:
  /// **'لافندر'**
  String get themeLavender;

  /// No description provided for @themeForest.
  ///
  /// In ar, this message translates to:
  /// **'غابة'**
  String get themeForest;

  /// No description provided for @themeMocha.
  ///
  /// In ar, this message translates to:
  /// **'موكا'**
  String get themeMocha;

  /// No description provided for @themeNord.
  ///
  /// In ar, this message translates to:
  /// **'نورد'**
  String get themeNord;

  /// No description provided for @themeSunset.
  ///
  /// In ar, this message translates to:
  /// **'غروب'**
  String get themeSunset;

  /// No description provided for @customize.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص'**
  String get customize;

  /// No description provided for @cornerStyle.
  ///
  /// In ar, this message translates to:
  /// **'شكل الأركان'**
  String get cornerStyle;

  /// No description provided for @cornerSharp.
  ///
  /// In ar, this message translates to:
  /// **'حادة'**
  String get cornerSharp;

  /// No description provided for @cornerRounded.
  ///
  /// In ar, this message translates to:
  /// **'مدوّرة'**
  String get cornerRounded;

  /// No description provided for @cornerRound.
  ///
  /// In ar, this message translates to:
  /// **'مدوّرة جدًا'**
  String get cornerRound;

  /// No description provided for @textSizeValue.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط: {percent}%'**
  String textSizeValue(int percent);

  /// No description provided for @reduceMotion.
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة'**
  String get reduceMotion;

  /// No description provided for @reduceMotionHint.
  ///
  /// In ar, this message translates to:
  /// **'حركات أقل وأسرع في التطبيق'**
  String get reduceMotionHint;

  /// No description provided for @homeLayout.
  ///
  /// In ar, this message translates to:
  /// **'شكل الرئيسية'**
  String get homeLayout;

  /// No description provided for @homeCardQuote.
  ///
  /// In ar, this message translates to:
  /// **'آية / حديث اليوم'**
  String get homeCardQuote;

  /// No description provided for @exerciseLibrary.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة التمارين'**
  String get exerciseLibrary;

  /// No description provided for @exerciseLibraryHint.
  ///
  /// In ar, this message translates to:
  /// **'صور كل تمرين، العضلات اللي بيشغّلها، وإزاي تعمله صح'**
  String get exerciseLibraryHint;

  /// No description provided for @pickExercise.
  ///
  /// In ar, this message translates to:
  /// **'اختار تمرين'**
  String get pickExercise;

  /// No description provided for @searchExercise.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على تمرين…'**
  String get searchExercise;

  /// No description provided for @allExercises.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allExercises;

  /// No description provided for @groupChest.
  ///
  /// In ar, this message translates to:
  /// **'صدر'**
  String get groupChest;

  /// No description provided for @groupBack.
  ///
  /// In ar, this message translates to:
  /// **'ضهر'**
  String get groupBack;

  /// No description provided for @groupShoulders.
  ///
  /// In ar, this message translates to:
  /// **'أكتاف'**
  String get groupShoulders;

  /// No description provided for @groupArms.
  ///
  /// In ar, this message translates to:
  /// **'دراع'**
  String get groupArms;

  /// No description provided for @groupLegs.
  ///
  /// In ar, this message translates to:
  /// **'رجل'**
  String get groupLegs;

  /// No description provided for @groupCore.
  ///
  /// In ar, this message translates to:
  /// **'بطن'**
  String get groupCore;

  /// No description provided for @groupCardio.
  ///
  /// In ar, this message translates to:
  /// **'كارديو'**
  String get groupCardio;

  /// No description provided for @kindWeights.
  ///
  /// In ar, this message translates to:
  /// **'أوزان'**
  String get kindWeights;

  /// No description provided for @kindBodyweight.
  ///
  /// In ar, this message translates to:
  /// **'وزن الجسم'**
  String get kindBodyweight;

  /// No description provided for @kindTimed.
  ///
  /// In ar, this message translates to:
  /// **'بالوقت'**
  String get kindTimed;

  /// No description provided for @kindCardio.
  ///
  /// In ar, this message translates to:
  /// **'كارديو'**
  String get kindCardio;

  /// No description provided for @metLabel.
  ///
  /// In ar, this message translates to:
  /// **'MET {value}'**
  String metLabel(String value);

  /// No description provided for @yourHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجلك في التمرين ده'**
  String get yourHistory;

  /// No description provided for @noExerciseHistory.
  ///
  /// In ar, this message translates to:
  /// **'لسه ماعملتش التمرين ده. ضيفه لتمرينك الجاي!'**
  String get noExerciseHistory;

  /// No description provided for @howToDoIt.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات بالتفصيل (بالإنجليزي)'**
  String get howToDoIt;

  /// No description provided for @addToWorkout.
  ///
  /// In ar, this message translates to:
  /// **'ضيفه للتمرين'**
  String get addToWorkout;

  /// No description provided for @addExercise.
  ///
  /// In ar, this message translates to:
  /// **'تمرين من المكتبة'**
  String get addExercise;

  /// No description provided for @repsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} عدة'**
  String repsCount(int count);

  /// No description provided for @cardioSummary.
  ///
  /// In ar, this message translates to:
  /// **'{km} كم · {minutes} د'**
  String cardioSummary(String km, int minutes);

  /// No description provided for @lastTimeBeat.
  ///
  /// In ar, this message translates to:
  /// **'آخر مرة: {value}، اكسرها!'**
  String lastTimeBeat(String value);

  /// No description provided for @extraWeightKg.
  ///
  /// In ar, this message translates to:
  /// **'وزن زيادة (كجم)'**
  String get extraWeightKg;

  /// No description provided for @holdSeconds.
  ///
  /// In ar, this message translates to:
  /// **'الثبات (ثانية)'**
  String get holdSeconds;

  /// No description provided for @distanceKm.
  ///
  /// In ar, this message translates to:
  /// **'المسافة (كم)'**
  String get distanceKm;

  /// No description provided for @effortHint.
  ///
  /// In ar, this message translates to:
  /// **'التمرين كان صعب قد إيه؟'**
  String get effortHint;

  /// No description provided for @effortValue.
  ///
  /// In ar, this message translates to:
  /// **'المجهود: {value} من 10'**
  String effortValue(int value);

  /// No description provided for @kcalBurned.
  ///
  /// In ar, this message translates to:
  /// **'{count} سعرة اتحرقت'**
  String kcalBurned(int count);

  /// No description provided for @kcalBurnedEstimate.
  ///
  /// In ar, this message translates to:
  /// **'هتحرق حوالي {count} سعرة'**
  String kcalBurnedEstimate(int count);

  /// No description provided for @kcalEaten.
  ///
  /// In ar, this message translates to:
  /// **'سعرة أكلتها'**
  String get kcalEaten;

  /// No description provided for @kcalEatenValue.
  ///
  /// In ar, this message translates to:
  /// **'أكلت {count} سعرة'**
  String kcalEatenValue(int count);

  /// No description provided for @kcalLeft.
  ///
  /// In ar, this message translates to:
  /// **'سعرة فاضلة'**
  String get kcalLeft;

  /// No description provided for @kcalOver.
  ///
  /// In ar, this message translates to:
  /// **'سعرة زيادة'**
  String get kcalOver;

  /// No description provided for @kcalTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدف النهارده {count} سعرة'**
  String kcalTarget(int count);

  /// No description provided for @kcalRemainingToday.
  ///
  /// In ar, this message translates to:
  /// **'فاضلك {count} سعرة النهارده'**
  String kcalRemainingToday(int count);

  /// No description provided for @kcalOverToday.
  ///
  /// In ar, this message translates to:
  /// **'عدّيت هدفك بـ {count} سعرة'**
  String kcalOverToday(int count);

  /// No description provided for @activeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة حركة'**
  String activeMinutes(int count);

  /// No description provided for @bodyTitle.
  ///
  /// In ar, this message translates to:
  /// **'النشاط والجسم'**
  String get bodyTitle;

  /// No description provided for @energyToday.
  ///
  /// In ar, this message translates to:
  /// **'طاقة النهارده'**
  String get energyToday;

  /// No description provided for @energyNeedsProfile.
  ///
  /// In ar, this message translates to:
  /// **'املأ بياناتك تحت (الطول والسن) أو حدد هدف سعرات، وهنحسبلك هدف يومي.'**
  String get energyNeedsProfile;

  /// No description provided for @todayActivities.
  ///
  /// In ar, this message translates to:
  /// **'نشاط النهارده'**
  String get todayActivities;

  /// No description provided for @activitiesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مشي أو جري أو كورة… كل حركة بتفرق.'**
  String get activitiesEmpty;

  /// No description provided for @logActivity.
  ///
  /// In ar, this message translates to:
  /// **'سجّل نشاط'**
  String get logActivity;

  /// No description provided for @kmValue.
  ///
  /// In ar, this message translates to:
  /// **'{km} كم'**
  String kmValue(String km);

  /// No description provided for @actWalking.
  ///
  /// In ar, this message translates to:
  /// **'مشي'**
  String get actWalking;

  /// No description provided for @actBriskWalking.
  ///
  /// In ar, this message translates to:
  /// **'مشي سريع'**
  String get actBriskWalking;

  /// No description provided for @actRunning.
  ///
  /// In ar, this message translates to:
  /// **'جري'**
  String get actRunning;

  /// No description provided for @actCycling.
  ///
  /// In ar, this message translates to:
  /// **'عجلة'**
  String get actCycling;

  /// No description provided for @actSwimming.
  ///
  /// In ar, this message translates to:
  /// **'سباحة'**
  String get actSwimming;

  /// No description provided for @actFootball.
  ///
  /// In ar, this message translates to:
  /// **'كورة قدم'**
  String get actFootball;

  /// No description provided for @actBasketball.
  ///
  /// In ar, this message translates to:
  /// **'باسكت'**
  String get actBasketball;

  /// No description provided for @actJumpRope.
  ///
  /// In ar, this message translates to:
  /// **'نط حبل'**
  String get actJumpRope;

  /// No description provided for @actHiking.
  ///
  /// In ar, this message translates to:
  /// **'هايكنج'**
  String get actHiking;

  /// No description provided for @actYoga.
  ///
  /// In ar, this message translates to:
  /// **'يوجا / إطالة'**
  String get actYoga;

  /// No description provided for @actStairs.
  ///
  /// In ar, this message translates to:
  /// **'سلالم'**
  String get actStairs;

  /// No description provided for @actHousework.
  ///
  /// In ar, this message translates to:
  /// **'شغل بيت'**
  String get actHousework;

  /// No description provided for @actOther.
  ///
  /// In ar, this message translates to:
  /// **'نشاط تاني'**
  String get actOther;

  /// No description provided for @weightTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get weightTitle;

  /// No description provided for @logWeight.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وزنك'**
  String get logWeight;

  /// No description provided for @weightEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وزنك عشان حساب السعرات يبقى دقيق.'**
  String get weightEmpty;

  /// No description provided for @weightNow.
  ///
  /// In ar, this message translates to:
  /// **'وزنك {kg} كجم (اتغير {change} من أول تسجيل)'**
  String weightNow(String kg, String change);

  /// No description provided for @profileTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get profileTitle;

  /// No description provided for @profileHint.
  ///
  /// In ar, this message translates to:
  /// **'بنستخدمها بس عشان نحسب حرق جسمك ونقترح هدف سعرات. كلها على موبايلك.'**
  String get profileHint;

  /// No description provided for @bmrValue.
  ///
  /// In ar, this message translates to:
  /// **'جسمك بيحرق حوالي {count} سعرة في اليوم وهو مرتاح'**
  String bmrValue(int count);

  /// No description provided for @heightCm.
  ///
  /// In ar, this message translates to:
  /// **'الطول (سم)'**
  String get heightCm;

  /// No description provided for @birthYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة الميلاد'**
  String get birthYear;

  /// No description provided for @male.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get male;

  /// No description provided for @female.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get female;

  /// No description provided for @goalLose.
  ///
  /// In ar, this message translates to:
  /// **'أخس'**
  String get goalLose;

  /// No description provided for @goalMaintain.
  ///
  /// In ar, this message translates to:
  /// **'أحافظ'**
  String get goalMaintain;

  /// No description provided for @goalGain.
  ///
  /// In ar, this message translates to:
  /// **'أزوّد'**
  String get goalGain;

  /// No description provided for @estimatesNote.
  ///
  /// In ar, this message translates to:
  /// **'السعرات تقديرية، كويسة عشان تتابع اتجاهك مش أرقام مظبوطة.'**
  String get estimatesNote;

  /// No description provided for @scoreMove.
  ///
  /// In ar, this message translates to:
  /// **'الحركة'**
  String get scoreMove;

  /// No description provided for @activityTarget.
  ///
  /// In ar, this message translates to:
  /// **'حركة يومية'**
  String get activityTarget;

  /// No description provided for @carbs.
  ///
  /// In ar, this message translates to:
  /// **'كارب'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In ar, this message translates to:
  /// **'دهون'**
  String get fat;

  /// No description provided for @protein.
  ///
  /// In ar, this message translates to:
  /// **'بروتين'**
  String get protein;

  /// No description provided for @carbsGrams.
  ///
  /// In ar, this message translates to:
  /// **'الكارب (جم)'**
  String get carbsGrams;

  /// No description provided for @fatGrams.
  ///
  /// In ar, this message translates to:
  /// **'الدهون (جم)'**
  String get fatGrams;

  /// No description provided for @macrosShort.
  ///
  /// In ar, this message translates to:
  /// **'ب {protein} · ك {carbs} · د {fat} جم'**
  String macrosShort(int protein, int carbs, int fat);

  /// No description provided for @quickAddFood.
  ///
  /// In ar, this message translates to:
  /// **'أكلات جاهزة'**
  String get quickAddFood;

  /// No description provided for @searchFood.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على أكلة…'**
  String get searchFood;

  /// No description provided for @servings.
  ///
  /// In ar, this message translates to:
  /// **'الكمية (حصص)'**
  String get servings;

  /// No description provided for @foodAdded.
  ///
  /// In ar, this message translates to:
  /// **'اتضاف: {name}'**
  String foodAdded(String name);

  /// No description provided for @foodEstimatesNote.
  ///
  /// In ar, this message translates to:
  /// **'قيم تقريبية لحصة عادية. عدّل الكمية حسب طبقك.'**
  String get foodEstimatesNote;

  /// No description provided for @goToPage.
  ///
  /// In ar, this message translates to:
  /// **'روح لصفحة'**
  String get goToPage;

  /// No description provided for @goToPageN.
  ///
  /// In ar, this message translates to:
  /// **'روح لصفحة {page}'**
  String goToPageN(int page);

  /// No description provided for @diaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'اليوميات'**
  String get diaryTitle;

  /// No description provided for @diaryWrite.
  ///
  /// In ar, this message translates to:
  /// **'اكتب'**
  String get diaryWrite;

  /// No description provided for @diaryEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'مساحتك الخاصة'**
  String get diaryEmptyTitle;

  /// No description provided for @diaryEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب يومك، أفكارك، حاجة اتعلمتها أو حاجة شاكر عليها. كله بيفضل على موبايلك.'**
  String get diaryEmptyMessage;

  /// No description provided for @diarySearch.
  ///
  /// In ar, this message translates to:
  /// **'دوّر في يومياتك…'**
  String get diarySearch;

  /// No description provided for @diaryTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'عنوان (اختياري)'**
  String get diaryTitleHint;

  /// No description provided for @diaryBodyHint.
  ///
  /// In ar, this message translates to:
  /// **'النهارده كان…'**
  String get diaryBodyHint;

  /// No description provided for @diaryLocked.
  ///
  /// In ar, this message translates to:
  /// **'اليوميات مقفولة'**
  String get diaryLocked;

  /// No description provided for @diaryNewPin.
  ///
  /// In ar, this message translates to:
  /// **'اختار رقم سري (4 أرقام)'**
  String get diaryNewPin;

  /// No description provided for @diaryConfirmPin.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه تاني للتأكيد'**
  String get diaryConfirmPin;

  /// No description provided for @diaryPinHint.
  ///
  /// In ar, this message translates to:
  /// **'مش هنقدر نرجّعه لو نسيته، فاختار حاجة تفتكرها.'**
  String get diaryPinHint;

  /// No description provided for @diaryPinSet.
  ///
  /// In ar, this message translates to:
  /// **'اليوميات اتقفلت بالرقم السري'**
  String get diaryPinSet;

  /// No description provided for @diarySetPin.
  ///
  /// In ar, this message translates to:
  /// **'اقفل برقم سري'**
  String get diarySetPin;

  /// No description provided for @diaryChangePin.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الرقم السري'**
  String get diaryChangePin;

  /// No description provided for @diaryRemovePin.
  ///
  /// In ar, this message translates to:
  /// **'شيل القفل'**
  String get diaryRemovePin;

  /// No description provided for @diaryLockNow.
  ///
  /// In ar, this message translates to:
  /// **'اقفل دلوقتي'**
  String get diaryLockNow;

  /// No description provided for @diaryLockSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقفل يومياتك برقم سري عشان محدش يقراها غيرك.'**
  String get diaryLockSuggestion;

  /// No description provided for @diaryShareAll.
  ///
  /// In ar, this message translates to:
  /// **'شارك كل اليوميات'**
  String get diaryShareAll;

  /// No description provided for @diaryShare.
  ///
  /// In ar, this message translates to:
  /// **'شارك'**
  String get diaryShare;

  /// No description provided for @diaryPin.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت فوق'**
  String get diaryPin;

  /// No description provided for @wordCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} كلمة'**
  String wordCount(int count);

  /// No description provided for @indexOfTotal.
  ///
  /// In ar, this message translates to:
  /// **'{index} من {total}'**
  String indexOfTotal(int index, int total);

  /// No description provided for @developedBy.
  ///
  /// In ar, this message translates to:
  /// **'تطوير {name}'**
  String developedBy(String name);

  /// No description provided for @aboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن نظام'**
  String get aboutTitle;

  /// No description provided for @leadDeveloper.
  ///
  /// In ar, this message translates to:
  /// **'المطوّر الرئيسي'**
  String get leadDeveloper;

  /// No description provided for @developerRole.
  ///
  /// In ar, this message translates to:
  /// **'الفكرة والتصميم والتطوير'**
  String get developerRole;

  /// No description provided for @aboutPromise.
  ///
  /// In ar, this message translates to:
  /// **'وعدنا ليك'**
  String get aboutPromise;

  /// No description provided for @aboutPromiseBody.
  ///
  /// In ar, this message translates to:
  /// **'كل بياناتك على موبايلك وبس: من غير حساب، ومن غير إعلانات، ومن غير ما حاجة تتبعت لأي سيرفر.'**
  String get aboutPromiseBody;

  /// No description provided for @builtWith.
  ///
  /// In ar, this message translates to:
  /// **'اتعمل بمساعدة'**
  String get builtWith;

  /// No description provided for @creditQuran.
  ///
  /// In ar, this message translates to:
  /// **'نص المصحف من مشروع تنزيل (Tanzil)، كما هو بدون أي تعديل'**
  String get creditQuran;

  /// No description provided for @creditTranslation.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة الإنجليزية: Saheeh International'**
  String get creditTranslation;

  /// No description provided for @creditFonts.
  ///
  /// In ar, this message translates to:
  /// **'خطوط Amiri Quran وCairo وTajawal وIBM Plex Sans Arabic (رخصة OFL)'**
  String get creditFonts;

  /// No description provided for @creditExercises.
  ///
  /// In ar, this message translates to:
  /// **'صور وشروحات التمارين من free-exercise-db (ملكية عامة)'**
  String get creditExercises;

  /// No description provided for @openSourceLicences.
  ///
  /// In ar, this message translates to:
  /// **'التراخيص'**
  String get openSourceLicences;

  /// No description provided for @madeWithCare.
  ///
  /// In ar, this message translates to:
  /// **'اتعمل بحب عشان يساعدك تبقى أحسن نسخة من نفسك'**
  String get madeWithCare;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطّي'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @letsStart.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ'**
  String get letsStart;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك في نظام 👋'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'رفيقك لحياة أحسن: صلاتك، مذاكرتك، عاداتك، جسمك ويومك كله في مكان واحد. اكتب اسمك عشان نرحّب بيك كل يوم.'**
  String get welcomeBody;

  /// No description provided for @onboardingPrayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد صلاتك'**
  String get onboardingPrayerTitle;

  /// No description provided for @onboardingPrayerBody.
  ///
  /// In ar, this message translates to:
  /// **'اختار مدينتك وهنحسب مواعيد الصلاة واتجاه القبلة على موبايلك، من غير نت.'**
  String get onboardingPrayerBody;

  /// No description provided for @onboardingGoalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهدافك اليومية'**
  String get onboardingGoalsTitle;

  /// No description provided for @onboardingGoalsBody.
  ///
  /// In ar, this message translates to:
  /// **'اختار اللي يناسبك، وتقدر تغيّره بعدين من الإعدادات. كل هدف بيدخل في سكور يومك.'**
  String get onboardingGoalsBody;

  /// No description provided for @onboardingLookTitle.
  ///
  /// In ar, this message translates to:
  /// **'شكل التطبيق'**
  String get onboardingLookTitle;

  /// No description provided for @onboardingLookBody.
  ///
  /// In ar, this message translates to:
  /// **'اختار ثيم، وفعّل الإشعارات عشان توصلك مواعيد الصلاة والتذكيرات.'**
  String get onboardingLookBody;

  /// No description provided for @enableReminders.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات'**
  String get enableReminders;

  /// No description provided for @quickActionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختصارات سريعة'**
  String get quickActionsTitle;

  /// No description provided for @quickWater.
  ///
  /// In ar, this message translates to:
  /// **'كوباية مية'**
  String get quickWater;

  /// No description provided for @waterLogged.
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت 💧 ({count} النهارده)'**
  String waterLogged(int count);

  /// No description provided for @navHealth.
  ///
  /// In ar, this message translates to:
  /// **'صحتي'**
  String get navHealth;

  /// No description provided for @healthTitle.
  ///
  /// In ar, this message translates to:
  /// **'صحتي'**
  String get healthTitle;

  /// No description provided for @healthSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'حدّث البيانات'**
  String get healthSyncNow;

  /// No description provided for @healthSynced.
  ///
  /// In ar, this message translates to:
  /// **'البيانات اتحدّثت'**
  String get healthSynced;

  /// No description provided for @healthSyncFailed.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نقرا البيانات. اتأكد من الصلاحيات.'**
  String get healthSyncFailed;

  /// No description provided for @ringSteps.
  ///
  /// In ar, this message translates to:
  /// **'خطوات'**
  String get ringSteps;

  /// No description provided for @ringWater.
  ///
  /// In ar, this message translates to:
  /// **'مية'**
  String get ringWater;

  /// No description provided for @ringFood.
  ///
  /// In ar, this message translates to:
  /// **'سعرات'**
  String get ringFood;

  /// No description provided for @ringMove.
  ///
  /// In ar, this message translates to:
  /// **'حركة'**
  String get ringMove;

  /// No description provided for @connectStepsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اربط ساعتك أو عدّاد الخطوات'**
  String get connectStepsTitle;

  /// No description provided for @connectStepsBody.
  ///
  /// In ar, this message translates to:
  /// **'نجيب خطواتك ونبضك ونومك ووزنك من ساعتك الذكية أو من الموبايل نفسه، وكلها بتفضل على موبايلك.'**
  String get connectStepsBody;

  /// No description provided for @connectNow.
  ///
  /// In ar, this message translates to:
  /// **'اربط دلوقتي'**
  String get connectNow;

  /// No description provided for @recommended.
  ///
  /// In ar, this message translates to:
  /// **'مقترح'**
  String get recommended;

  /// No description provided for @sourceHealthConnect.
  ///
  /// In ar, this message translates to:
  /// **'الساعة الذكية وتطبيقات الصحة (هيلث كونكت)'**
  String get sourceHealthConnect;

  /// No description provided for @sourceHealthConnectBody.
  ///
  /// In ar, this message translates to:
  /// **'مخزن الصحة في أندرويد. بيجيب البيانات من سامسونج هيلث وجوجل فيت وفيتبت وجارمن وشاومي وغيرهم. دقيق في كل يوم وبيجيب الأيام اللي فاتت.'**
  String get sourceHealthConnectBody;

  /// No description provided for @sourceSensor.
  ///
  /// In ar, this message translates to:
  /// **'حسّاس الخطوات في الموبايل'**
  String get sourceSensor;

  /// No description provided for @sourceSensorBody.
  ///
  /// In ar, this message translates to:
  /// **'من غير أي تطبيق تاني. بيعدّ وانت ماسك الموبايل، وبيحسب الخطوات لما تفتح التطبيق.'**
  String get sourceSensorBody;

  /// No description provided for @sourceNone.
  ///
  /// In ar, this message translates to:
  /// **'لسه مش متربط'**
  String get sourceNone;

  /// No description provided for @healthPrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'بنقرا بس، ومش بنكتب أو نبعت أي حاجة برا موبايلك.'**
  String get healthPrivacyNote;

  /// No description provided for @stepsConnected.
  ///
  /// In ar, this message translates to:
  /// **'اتربط! هنجيب خطواتك دلوقتي'**
  String get stepsConnected;

  /// No description provided for @healthConnectMissing.
  ///
  /// In ar, this message translates to:
  /// **'هيلث كونكت مش موجود. هنفتحلك صفحته عشان تنزّله.'**
  String get healthConnectMissing;

  /// No description provided for @healthConnectUpdate.
  ///
  /// In ar, this message translates to:
  /// **'هيلث كونكت محتاج تحديث. هنفتحلك صفحته.'**
  String get healthConnectUpdate;

  /// No description provided for @healthPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'محتاجين إذن قراءة الخطوات عشان نكمّل.'**
  String get healthPermissionDenied;

  /// No description provided for @stepsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات'**
  String get stepsTitle;

  /// No description provided for @stepsOfGoal.
  ///
  /// In ar, this message translates to:
  /// **'من {goal} خطوة'**
  String stepsOfGoal(String goal);

  /// No description provided for @stepsStreak.
  ///
  /// In ar, this message translates to:
  /// **'🔥 {days} يوم وصلت هدفك'**
  String stepsStreak(int days);

  /// No description provided for @stepsWeekAverage.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الأسبوع: {steps}'**
  String stepsWeekAverage(String steps);

  /// No description provided for @stepsBest.
  ///
  /// In ar, this message translates to:
  /// **'أحسن يوم: {steps}'**
  String stepsBest(String steps);

  /// No description provided for @last30Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يوم'**
  String get last30Days;

  /// No description provided for @stepGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدف الخطوات اليومي'**
  String get stepGoal;

  /// No description provided for @stepsSource.
  ///
  /// In ar, this message translates to:
  /// **'مصدر البيانات'**
  String get stepsSource;

  /// No description provided for @lastSynced.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {time}'**
  String lastSynced(String time);

  /// No description provided for @watchAppsHint.
  ///
  /// In ar, this message translates to:
  /// **'لو عندك ساعة: افتح تطبيقها (سامسونج هيلث، فيتبت، جارمن، شاومي…) وفعّل المشاركة مع هيلث كونكت، وبياناتها هتظهر هنا.'**
  String get watchAppsHint;

  /// No description provided for @changeSource.
  ///
  /// In ar, this message translates to:
  /// **'غيّر المصدر'**
  String get changeSource;

  /// No description provided for @openHealthConnect.
  ///
  /// In ar, this message translates to:
  /// **'افتح هيلث كونكت'**
  String get openHealthConnect;

  /// No description provided for @disconnect.
  ///
  /// In ar, this message translates to:
  /// **'افصل'**
  String get disconnect;

  /// No description provided for @heartRate.
  ///
  /// In ar, this message translates to:
  /// **'النبض'**
  String get heartRate;

  /// No description provided for @restingHeartRate.
  ///
  /// In ar, this message translates to:
  /// **'النبض وانت مرتاح: {bpm} نبضة/دقيقة'**
  String restingHeartRate(int bpm);

  /// No description provided for @averageHeartRate.
  ///
  /// In ar, this message translates to:
  /// **'متوسط النهارده: {bpm} نبضة/دقيقة'**
  String averageHeartRate(int bpm);

  /// No description provided for @sectionFoodHint.
  ///
  /// In ar, this message translates to:
  /// **'السعرات والبروتين والأكلات الجاهزة'**
  String get sectionFoodHint;

  /// No description provided for @sectionBodyHint.
  ///
  /// In ar, this message translates to:
  /// **'النشاط والوزن وطاقة اليوم'**
  String get sectionBodyHint;

  /// No description provided for @sectionSleepHint.
  ///
  /// In ar, this message translates to:
  /// **'ساعات النوم والمزاج والطاقة'**
  String get sectionSleepHint;

  /// No description provided for @sectionStepsHint.
  ///
  /// In ar, this message translates to:
  /// **'الهدف وآخر 30 يوم والمصدر'**
  String get sectionStepsHint;

  /// No description provided for @moneyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس'**
  String get moneyTitle;

  /// No description provided for @moneyAddExpense.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مصروف'**
  String get moneyAddExpense;

  /// No description provided for @moneyThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get moneyThisMonth;

  /// No description provided for @moneyNoBudget.
  ///
  /// In ar, this message translates to:
  /// **'لسه محددتش ميزانية'**
  String get moneyNoBudget;

  /// No description provided for @moneyOverBudget.
  ///
  /// In ar, this message translates to:
  /// **'عدّيت الميزانية بـ {amount}'**
  String moneyOverBudget(Object amount);

  /// No description provided for @moneyBudgetLeft.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {amount} من الميزانية'**
  String moneyBudgetLeft(Object amount);

  /// No description provided for @moneySetBudget.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية الشهر'**
  String get moneySetBudget;

  /// No description provided for @moneyBudget.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية (جنيه)'**
  String get moneyBudget;

  /// No description provided for @moneyByCategory.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس راحت فين'**
  String get moneyByCategory;

  /// No description provided for @moneyNoExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مصاريف متسجلة الشهر ده'**
  String get moneyNoExpenses;

  /// No description provided for @moneyGoals.
  ///
  /// In ar, this message translates to:
  /// **'أهداف الادخار'**
  String get moneyGoals;

  /// No description provided for @moneyAddGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدف ادخار جديد'**
  String get moneyAddGoal;

  /// No description provided for @moneyNoGoals.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أهداف لسه. ضيف حاجة بتدخر لها.'**
  String get moneyNoGoals;

  /// No description provided for @moneyGoalProgress.
  ///
  /// In ar, this message translates to:
  /// **'{saved} من {target}'**
  String moneyGoalProgress(Object saved, Object target);

  /// No description provided for @moneyGoalAdd.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مبلغ'**
  String get moneyGoalAdd;

  /// No description provided for @moneyGoalName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الهدف'**
  String get moneyGoalName;

  /// No description provided for @moneyGoalTarget.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المطلوب (جنيه)'**
  String get moneyGoalTarget;

  /// No description provided for @moneyDebts.
  ///
  /// In ar, this message translates to:
  /// **'السلف والديون'**
  String get moneyDebts;

  /// No description provided for @moneyAddDebt.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دين'**
  String get moneyAddDebt;

  /// No description provided for @moneyNoDebts.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ديون مفتوحة. تمام.'**
  String get moneyNoDebts;

  /// No description provided for @moneyDue.
  ///
  /// In ar, this message translates to:
  /// **'ميعادها {day}'**
  String moneyDue(Object day);

  /// No description provided for @moneySettle.
  ///
  /// In ar, this message translates to:
  /// **'اتسددت'**
  String get moneySettle;

  /// No description provided for @moneyRecent.
  ///
  /// In ar, this message translates to:
  /// **'آخر المصاريف'**
  String get moneyRecent;

  /// No description provided for @moneyExpenseDeleted.
  ///
  /// In ar, this message translates to:
  /// **'المصروف اتمسح'**
  String get moneyExpenseDeleted;

  /// No description provided for @moneyAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ (جنيه)'**
  String get moneyAmount;

  /// No description provided for @moneyNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get moneyNote;

  /// No description provided for @moneyCatFood.
  ///
  /// In ar, this message translates to:
  /// **'أكل'**
  String get moneyCatFood;

  /// No description provided for @moneyCatTransport.
  ///
  /// In ar, this message translates to:
  /// **'مواصلات'**
  String get moneyCatTransport;

  /// No description provided for @moneyCatEducation.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة'**
  String get moneyCatEducation;

  /// No description provided for @moneyCatEntertainment.
  ///
  /// In ar, this message translates to:
  /// **'ترفيه'**
  String get moneyCatEntertainment;

  /// No description provided for @moneyCatBills.
  ///
  /// In ar, this message translates to:
  /// **'فواتير'**
  String get moneyCatBills;

  /// No description provided for @moneyCatClothes.
  ///
  /// In ar, this message translates to:
  /// **'هدوم'**
  String get moneyCatClothes;

  /// No description provided for @moneyCatHealth.
  ///
  /// In ar, this message translates to:
  /// **'صحة'**
  String get moneyCatHealth;

  /// No description provided for @moneyCatOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get moneyCatOther;

  /// No description provided for @moneyOwedToMe.
  ///
  /// In ar, this message translates to:
  /// **'لي عنده'**
  String get moneyOwedToMe;

  /// No description provided for @moneyIOwe.
  ///
  /// In ar, this message translates to:
  /// **'عليّا له'**
  String get moneyIOwe;

  /// No description provided for @moneyDebtPerson.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشخص'**
  String get moneyDebtPerson;

  /// No description provided for @hijriTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقويم الهجري'**
  String get hijriTitle;

  /// No description provided for @hijriNextOccasion.
  ///
  /// In ar, this message translates to:
  /// **'{name} بعد {days} يوم'**
  String hijriNextOccasion(Object days, Object name);

  /// No description provided for @hijriOccasionToday.
  ///
  /// In ar, this message translates to:
  /// **'{name} النهارده'**
  String hijriOccasionToday(Object name);

  /// No description provided for @hijriWhiteDayToday.
  ///
  /// In ar, this message translates to:
  /// **'يوم أبيض: صيامه مستحب'**
  String get hijriWhiteDayToday;

  /// No description provided for @hijriTabularNote.
  ///
  /// In ar, this message translates to:
  /// **'التواريخ بالتقويم الحسابي وقد تختلف يومًا عن التقويم المعتمد على الرؤية.'**
  String get hijriTabularNote;

  /// No description provided for @hijriOccasionMark.
  ///
  /// In ar, this message translates to:
  /// **'مناسبة'**
  String get hijriOccasionMark;

  /// No description provided for @hijriOccasions.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات'**
  String get hijriOccasions;

  /// No description provided for @hijriWhiteDays.
  ///
  /// In ar, this message translates to:
  /// **'الأيام البيض'**
  String get hijriWhiteDays;

  /// No description provided for @hijriWhiteDaysHint.
  ///
  /// In ar, this message translates to:
  /// **'13 و14 و15 من كل شهر هجري، وصيامها مستحب.'**
  String get hijriWhiteDaysHint;

  /// No description provided for @hijriMonthMuharram.
  ///
  /// In ar, this message translates to:
  /// **'محرم'**
  String get hijriMonthMuharram;

  /// No description provided for @hijriMonthSafar.
  ///
  /// In ar, this message translates to:
  /// **'صفر'**
  String get hijriMonthSafar;

  /// No description provided for @hijriMonthRabiAwwal.
  ///
  /// In ar, this message translates to:
  /// **'ربيع الأول'**
  String get hijriMonthRabiAwwal;

  /// No description provided for @hijriMonthRabiThani.
  ///
  /// In ar, this message translates to:
  /// **'ربيع الآخر'**
  String get hijriMonthRabiThani;

  /// No description provided for @hijriMonthJumadaAwwal.
  ///
  /// In ar, this message translates to:
  /// **'جمادى الأولى'**
  String get hijriMonthJumadaAwwal;

  /// No description provided for @hijriMonthJumadaThani.
  ///
  /// In ar, this message translates to:
  /// **'جمادى الآخرة'**
  String get hijriMonthJumadaThani;

  /// No description provided for @hijriMonthRajab.
  ///
  /// In ar, this message translates to:
  /// **'رجب'**
  String get hijriMonthRajab;

  /// No description provided for @hijriMonthShaban.
  ///
  /// In ar, this message translates to:
  /// **'شعبان'**
  String get hijriMonthShaban;

  /// No description provided for @hijriMonthRamadan.
  ///
  /// In ar, this message translates to:
  /// **'رمضان'**
  String get hijriMonthRamadan;

  /// No description provided for @hijriMonthShawwal.
  ///
  /// In ar, this message translates to:
  /// **'شوال'**
  String get hijriMonthShawwal;

  /// No description provided for @hijriMonthDhulQidah.
  ///
  /// In ar, this message translates to:
  /// **'ذو القعدة'**
  String get hijriMonthDhulQidah;

  /// No description provided for @hijriMonthDhulHijjah.
  ///
  /// In ar, this message translates to:
  /// **'ذو الحجة'**
  String get hijriMonthDhulHijjah;

  /// No description provided for @hijriOccasionNewYear.
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الهجرية'**
  String get hijriOccasionNewYear;

  /// No description provided for @hijriOccasionAshura.
  ///
  /// In ar, this message translates to:
  /// **'يوم عاشوراء'**
  String get hijriOccasionAshura;

  /// No description provided for @hijriOccasionMawlid.
  ///
  /// In ar, this message translates to:
  /// **'المولد النبوي'**
  String get hijriOccasionMawlid;

  /// No description provided for @hijriOccasionIsraMiraj.
  ///
  /// In ar, this message translates to:
  /// **'الإسراء والمعراج'**
  String get hijriOccasionIsraMiraj;

  /// No description provided for @hijriOccasionMidShaban.
  ///
  /// In ar, this message translates to:
  /// **'ليلة النصف من شعبان'**
  String get hijriOccasionMidShaban;

  /// No description provided for @hijriOccasionRamadan.
  ///
  /// In ar, this message translates to:
  /// **'بداية رمضان'**
  String get hijriOccasionRamadan;

  /// No description provided for @hijriOccasionLaylatAlQadr.
  ///
  /// In ar, this message translates to:
  /// **'ليلة القدر'**
  String get hijriOccasionLaylatAlQadr;

  /// No description provided for @hijriOccasionEidFitr.
  ///
  /// In ar, this message translates to:
  /// **'عيد الفطر'**
  String get hijriOccasionEidFitr;

  /// No description provided for @hijriOccasionArafah.
  ///
  /// In ar, this message translates to:
  /// **'يوم عرفة'**
  String get hijriOccasionArafah;

  /// No description provided for @hijriOccasionEidAdha.
  ///
  /// In ar, this message translates to:
  /// **'عيد الأضحى'**
  String get hijriOccasionEidAdha;

  /// No description provided for @fastingReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الصيام'**
  String get fastingReminders;

  /// No description provided for @fastingMonThu.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين والخميس'**
  String get fastingMonThu;

  /// No description provided for @fastingWhiteDays.
  ///
  /// In ar, this message translates to:
  /// **'الأيام البيض'**
  String get fastingWhiteDays;

  /// No description provided for @fastingMonThuTitle.
  ///
  /// In ar, this message translates to:
  /// **'يوم صيام'**
  String get fastingMonThuTitle;

  /// No description provided for @fastingMonThuBody.
  ///
  /// In ar, this message translates to:
  /// **'صيام النهارده مستحب (سنة الاثنين والخميس)'**
  String get fastingMonThuBody;

  /// No description provided for @fastingWhiteTitle.
  ///
  /// In ar, this message translates to:
  /// **'يوم أبيض'**
  String get fastingWhiteTitle;

  /// No description provided for @fastingWhiteBody.
  ///
  /// In ar, this message translates to:
  /// **'من الأيام البيض - يوم كويس للصيام'**
  String get fastingWhiteBody;

  /// No description provided for @tasbeehTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get tasbeehTitle;

  /// No description provided for @tasbeehReset.
  ///
  /// In ar, this message translates to:
  /// **'تصفير الجولة'**
  String get tasbeehReset;

  /// No description provided for @tasbeehOpenEnded.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get tasbeehOpenEnded;

  /// No description provided for @tasbeehOf.
  ///
  /// In ar, this message translates to:
  /// **'من {target}'**
  String tasbeehOf(Object target);

  /// No description provided for @tasbeehRoundDone.
  ///
  /// In ar, this message translates to:
  /// **'الجولة خلصت!'**
  String get tasbeehRoundDone;

  /// No description provided for @tasbeehTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي {count}'**
  String tasbeehTotal(Object count);

  /// No description provided for @flashcardsTitle.
  ///
  /// In ar, this message translates to:
  /// **'كروت المراجعة'**
  String get flashcardsTitle;

  /// No description provided for @flashcardsAdd.
  ///
  /// In ar, this message translates to:
  /// **'كارت جديد'**
  String get flashcardsAdd;

  /// No description provided for @flashcardsManage.
  ///
  /// In ar, this message translates to:
  /// **'كل الكروت'**
  String get flashcardsManage;

  /// No description provided for @flashcardsReview.
  ///
  /// In ar, this message translates to:
  /// **'راجع'**
  String get flashcardsReview;

  /// No description provided for @flashcardsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش كروت لسه'**
  String get flashcardsEmpty;

  /// No description provided for @flashcardsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف سؤال وإجابته، وراجع شوية كل يوم.'**
  String get flashcardsEmptyHint;

  /// No description provided for @flashcardsTapToReveal.
  ///
  /// In ar, this message translates to:
  /// **'دوس عشان تشوف الإجابة'**
  String get flashcardsTapToReveal;

  /// No description provided for @flashcardsKnown.
  ///
  /// In ar, this message translates to:
  /// **'عارفها'**
  String get flashcardsKnown;

  /// No description provided for @flashcardsForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيتها'**
  String get flashcardsForgot;

  /// No description provided for @flashcardsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {remaining} · خلصت {reviewed}'**
  String flashcardsRemaining(Object remaining, Object reviewed);

  /// No description provided for @flashcardsLearnt.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظت'**
  String get flashcardsLearnt;

  /// No description provided for @flashcardsStage.
  ///
  /// In ar, this message translates to:
  /// **'مرحلة {stage}'**
  String flashcardsStage(Object stage);

  /// No description provided for @flashcardsNoneDue.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة عليك النهارده'**
  String get flashcardsNoneDue;

  /// No description provided for @flashcardsDueCount.
  ///
  /// In ar, this message translates to:
  /// **'عليك {count} النهارده'**
  String flashcardsDueCount(Object count);

  /// No description provided for @flashcardsQuestion.
  ///
  /// In ar, this message translates to:
  /// **'السؤال'**
  String get flashcardsQuestion;

  /// No description provided for @flashcardsAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة'**
  String get flashcardsAnswer;

  /// No description provided for @flashcardsSubject.
  ///
  /// In ar, this message translates to:
  /// **'المادة (اختياري)'**
  String get flashcardsSubject;

  /// No description provided for @flashcardsNoSubject.
  ///
  /// In ar, this message translates to:
  /// **'من غير مادة'**
  String get flashcardsNoSubject;

  /// No description provided for @timetableTitle.
  ///
  /// In ar, this message translates to:
  /// **'جدول الأسبوع'**
  String get timetableTitle;

  /// No description provided for @timetableAdd.
  ///
  /// In ar, this message translates to:
  /// **'حصة جديدة'**
  String get timetableAdd;

  /// No description provided for @timetableEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحصة'**
  String get timetableEdit;

  /// No description provided for @timetableEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص في جدولك لسه'**
  String get timetableEmpty;

  /// No description provided for @timetableEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف مواعيد المحاضرات والسكاشن، وهنفكرك قبل كل واحدة.'**
  String get timetableEmptyHint;

  /// No description provided for @timetableCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش حصص لسه} =1{حصة واحدة} =2{حصتين} few{{count} حصص} other{{count} حصة}}'**
  String timetableCount(int count);

  /// No description provided for @timetableEntryTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحصة'**
  String get timetableEntryTitle;

  /// No description provided for @timetableEntryTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: محاضرة رياضيات'**
  String get timetableEntryTitleHint;

  /// No description provided for @timetableLocation.
  ///
  /// In ar, this message translates to:
  /// **'المكان (اختياري)'**
  String get timetableLocation;

  /// No description provided for @timetableDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get timetableDay;

  /// No description provided for @timetableStart.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get timetableStart;

  /// No description provided for @timetableEnd.
  ///
  /// In ar, this message translates to:
  /// **'لـ'**
  String get timetableEnd;

  /// No description provided for @timetableReminder.
  ///
  /// In ar, this message translates to:
  /// **'التذكير'**
  String get timetableReminder;

  /// No description provided for @timetableReminderNone.
  ///
  /// In ar, this message translates to:
  /// **'من غير تذكير'**
  String get timetableReminderNone;

  /// No description provided for @timetableReminderBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبلها بـ {minutes} دقيقة'**
  String timetableReminderBefore(int minutes);

  /// No description provided for @timetableReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'قرب موعد {title}'**
  String timetableReminderTitle(String title);

  /// No description provided for @timetableReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ بعد {minutes} دقيقة'**
  String timetableReminderBody(int minutes);

  /// No description provided for @notesTitle.
  ///
  /// In ar, this message translates to:
  /// **'بنك الملاحظات'**
  String get notesTitle;

  /// No description provided for @notesAdd.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة جديدة'**
  String get notesAdd;

  /// No description provided for @notesEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملاحظة'**
  String get notesEdit;

  /// No description provided for @notesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ملاحظات لسه'**
  String get notesEmpty;

  /// No description provided for @notesNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نتايج للبحث ده'**
  String get notesNoResults;

  /// No description provided for @notesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب خلاصة كل درس، وهتلاقيها بسرعة وقت المراجعة.'**
  String get notesEmptyHint;

  /// No description provided for @notesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش ملاحظات لسه} =1{ملاحظة واحدة} =2{ملاحظتين} few{{count} ملاحظات} other{{count} ملاحظة}}'**
  String notesCount(int count);

  /// No description provided for @notesSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'دوّر في الملاحظات…'**
  String get notesSearchHint;

  /// No description provided for @notesNoteTitle.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get notesNoteTitle;

  /// No description provided for @notesNoteTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: قوانين التفاضل'**
  String get notesNoteTitleHint;

  /// No description provided for @notesBody.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get notesBody;

  /// No description provided for @examReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'الامتحان قرب: {title}'**
  String examReminderTitle(String title);

  /// No description provided for @examReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{فاضل يوم واحد، راجع الملخصات النهارده} =2{فاضل يومين} few{فاضل {days} أيام، نظم مراجعتك} other{فاضل {days} يوم، نظم مراجعتك}}'**
  String examReminderBody(int days);

  /// No description provided for @measurementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المقاسات'**
  String get measurementsTitle;

  /// No description provided for @logMeasurements.
  ///
  /// In ar, this message translates to:
  /// **'سجّل المقاسات'**
  String get logMeasurements;

  /// No description provided for @measurementsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مسجلتش مقاساتك. سجّلها كل أسبوعين مثلاً وشوف التغيير.'**
  String get measurementsEmpty;

  /// No description provided for @measurementsWaist.
  ///
  /// In ar, this message translates to:
  /// **'الوسط'**
  String get measurementsWaist;

  /// No description provided for @measurementsChest.
  ///
  /// In ar, this message translates to:
  /// **'الصدر'**
  String get measurementsChest;

  /// No description provided for @measurementsHips.
  ///
  /// In ar, this message translates to:
  /// **'الأرداف'**
  String get measurementsHips;

  /// No description provided for @measurementsArm.
  ///
  /// In ar, this message translates to:
  /// **'الذراع'**
  String get measurementsArm;

  /// No description provided for @measurementsValue.
  ///
  /// In ar, this message translates to:
  /// **'{label}: {cm} سم'**
  String measurementsValue(String label, String cm);

  /// No description provided for @waterReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بالمية'**
  String get waterReminders;

  /// No description provided for @waterRemindersHint.
  ///
  /// In ar, this message translates to:
  /// **'فكّرك تشرب على مدار اليوم لحد ما توصل لهدفك'**
  String get waterRemindersHint;

  /// No description provided for @fajrBedtimeReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بالنوم قبل الفجر'**
  String get fajrBedtimeReminder;

  /// No description provided for @fajrBedtimeReminderHint.
  ///
  /// In ar, this message translates to:
  /// **'يحسبلك موعد النوم عشان تصحى للفجر (8 ساعات نوم)'**
  String get fajrBedtimeReminderHint;

  /// No description provided for @waterReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'اشرب مية 💧'**
  String get waterReminderTitle;

  /// No description provided for @waterReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {remaining} على هدفك النهارده'**
  String waterReminderBody(int remaining);

  /// No description provided for @bedtimeReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'وقت النوم 🌙'**
  String get bedtimeReminderTitle;

  /// No description provided for @bedtimeReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'نام دلوقتي عشان تصحى للفجر منتعش'**
  String get bedtimeReminderBody;

  /// No description provided for @gymPlanTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة الأسبوع'**
  String get gymPlanTitle;

  /// No description provided for @gymPlanFromLastWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع اللي فات: {count} يوم'**
  String gymPlanFromLastWeek(int count);

  /// No description provided for @gymPlanDone.
  ///
  /// In ar, this message translates to:
  /// **'خلّصت خطة الأسبوع ده، برافو 👏'**
  String get gymPlanDone;

  /// No description provided for @gymPlanFullBody.
  ///
  /// In ar, this message translates to:
  /// **'جسم كامل'**
  String get gymPlanFullBody;

  /// No description provided for @gymPlanPush.
  ///
  /// In ar, this message translates to:
  /// **'دفع'**
  String get gymPlanPush;

  /// No description provided for @gymPlanPull.
  ///
  /// In ar, this message translates to:
  /// **'سحب'**
  String get gymPlanPull;

  /// No description provided for @gymPlanLegs.
  ///
  /// In ar, this message translates to:
  /// **'رجلين'**
  String get gymPlanLegs;

  /// No description provided for @gymPlanUpper.
  ///
  /// In ar, this message translates to:
  /// **'علوي'**
  String get gymPlanUpper;

  /// No description provided for @gymPlanLower.
  ///
  /// In ar, this message translates to:
  /// **'سفلي'**
  String get gymPlanLower;

  /// No description provided for @lifeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحياة'**
  String get lifeTitle;

  /// No description provided for @booksTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكتب'**
  String get booksTitle;

  /// No description provided for @booksAdd.
  ///
  /// In ar, this message translates to:
  /// **'كتاب جديد'**
  String get booksAdd;

  /// No description provided for @booksEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الكتاب'**
  String get booksEdit;

  /// No description provided for @booksEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش كتب في قايمتك لسه'**
  String get booksEmpty;

  /// No description provided for @booksEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف اللي بتقراه أو ناوي تقراه، وتابع وصلت لفين.'**
  String get booksEmptyHint;

  /// No description provided for @booksCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش كتب} =1{كتاب واحد} =2{كتابين} few{{count} كتب} other{{count} كتاب}}'**
  String booksCount(int count);

  /// No description provided for @booksReading.
  ///
  /// In ar, this message translates to:
  /// **'بتقرا {reading} · المجموع {total}'**
  String booksReading(int reading, int total);

  /// No description provided for @bookTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم الكتاب'**
  String get bookTitle;

  /// No description provided for @bookAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المؤلف (اختياري)'**
  String get bookAuthor;

  /// No description provided for @bookStatusWant.
  ///
  /// In ar, this message translates to:
  /// **'ناوي أقراه'**
  String get bookStatusWant;

  /// No description provided for @bookStatusReading.
  ///
  /// In ar, this message translates to:
  /// **'بقراه'**
  String get bookStatusReading;

  /// No description provided for @bookStatusDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصته'**
  String get bookStatusDone;

  /// No description provided for @bookTotalPages.
  ///
  /// In ar, this message translates to:
  /// **'عدد الصفحات'**
  String get bookTotalPages;

  /// No description provided for @bookCurrentPage.
  ///
  /// In ar, this message translates to:
  /// **'وصلت لصفحة'**
  String get bookCurrentPage;

  /// No description provided for @bookProgress.
  ///
  /// In ar, this message translates to:
  /// **'{current} من {total} صفحة'**
  String bookProgress(int current, int total);

  /// No description provided for @ideasTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الأفكار'**
  String get ideasTitle;

  /// No description provided for @ideasHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الفكرة قبل ما تطير…'**
  String get ideasHint;

  /// No description provided for @ideasEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أفكار لسه'**
  String get ideasEmpty;

  /// No description provided for @ideasEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'أي فكرة تيجي في دماغك اكتبها هنا، وارجعلها بعدين.'**
  String get ideasEmptyHint;

  /// No description provided for @ideasCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش أفكار لسه} =1{فكرة واحدة} =2{فكرتين} few{{count} أفكار} other{{count} فكرة}}'**
  String ideasCount(int count);

  /// No description provided for @mealPlannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكل الأسبوع'**
  String get mealPlannerTitle;

  /// No description provided for @mealPlannerHint.
  ///
  /// In ar, this message translates to:
  /// **'خطط أكلك وقايمة المشتريات'**
  String get mealPlannerHint;

  /// No description provided for @mealEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه متحددش'**
  String get mealEmpty;

  /// No description provided for @groceryTitle.
  ///
  /// In ar, this message translates to:
  /// **'قايمة المشتريات'**
  String get groceryTitle;

  /// No description provided for @groceryHint.
  ///
  /// In ar, this message translates to:
  /// **'ضيف حاجة تشتريها…'**
  String get groceryHint;

  /// No description provided for @groceryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'القايمة فاضية'**
  String get groceryEmpty;

  /// No description provided for @groceryClearDone.
  ///
  /// In ar, this message translates to:
  /// **'امسح اللي اشتريته'**
  String get groceryClearDone;

  /// No description provided for @groceriesLeft.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {count} في قايمة المشتريات'**
  String groceriesLeft(int count);

  /// No description provided for @yearlyGoalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهداف السنة'**
  String get yearlyGoalsTitle;

  /// No description provided for @yearlyGoalAdd.
  ///
  /// In ar, this message translates to:
  /// **'هدف جديد'**
  String get yearlyGoalAdd;

  /// No description provided for @yearlyGoalEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الهدف'**
  String get yearlyGoalEdit;

  /// No description provided for @yearlyGoalsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أهداف للسنة دي لسه'**
  String get yearlyGoalsEmpty;

  /// No description provided for @yearlyGoalsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'حدد هدف كبير للسنة، وهنقسمهولك على الشهور والأسابيع.'**
  String get yearlyGoalsEmptyHint;

  /// No description provided for @yearlyGoalsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش أهداف لسه} =1{هدف واحد} =2{هدفين} few{{count} أهداف} other{{count} هدف}}'**
  String yearlyGoalsCount(int count);

  /// No description provided for @yearlyGoalTitle.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get yearlyGoalTitle;

  /// No description provided for @yearlyGoalTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: اقرا 12 كتاب'**
  String get yearlyGoalTitleHint;

  /// No description provided for @yearlyGoalUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get yearlyGoalUnit;

  /// No description provided for @yearlyGoalUnitHint.
  ///
  /// In ar, this message translates to:
  /// **'كتاب، ساعة، كيلو…'**
  String get yearlyGoalUnitHint;

  /// No description provided for @yearlyGoalTarget.
  ///
  /// In ar, this message translates to:
  /// **'الهدف الكلي'**
  String get yearlyGoalTarget;

  /// No description provided for @yearlyGoalCurrent.
  ///
  /// In ar, this message translates to:
  /// **'وصلت لحد'**
  String get yearlyGoalCurrent;

  /// No description provided for @yearlyGoalOnTrack.
  ///
  /// In ar, this message translates to:
  /// **'ماشي كويس 👏 الهدف: {monthly} {unit} في الشهر · {weekly} في الأسبوع'**
  String yearlyGoalOnTrack(int monthly, int weekly, String unit);

  /// No description provided for @yearlyGoalBehind.
  ///
  /// In ar, this message translates to:
  /// **'المفروض تكون وصلت {expected} {unit}. الهدف: {monthly} {unit} في الشهر · {weekly} في الأسبوع'**
  String yearlyGoalBehind(int expected, int monthly, int weekly, String unit);

  /// No description provided for @taskTopMarker.
  ///
  /// In ar, this message translates to:
  /// **'من الأهم'**
  String get taskTopMarker;

  /// No description provided for @taskMakeTop.
  ///
  /// In ar, this message translates to:
  /// **'من أهم 3 النهارده'**
  String get taskMakeTop;

  /// No description provided for @taskRemoveTop.
  ///
  /// In ar, this message translates to:
  /// **'شيلها من الأهم'**
  String get taskRemoveTop;

  /// No description provided for @taskNotToday.
  ///
  /// In ar, this message translates to:
  /// **'مش النهارده'**
  String get taskNotToday;

  /// No description provided for @taskBackToday.
  ///
  /// In ar, this message translates to:
  /// **'ارجعها لقايمة النهارده'**
  String get taskBackToday;

  /// No description provided for @taskTopFull.
  ///
  /// In ar, this message translates to:
  /// **'الأهم 3 مليانين، شيل واحدة الأول'**
  String get taskTopFull;

  /// No description provided for @taskTopToday.
  ///
  /// In ar, this message translates to:
  /// **'أهم 3 النهارده'**
  String get taskTopToday;

  /// No description provided for @tasksNotToday.
  ///
  /// In ar, this message translates to:
  /// **'مش النهارده ({count}) — دوس عليها ترجع'**
  String tasksNotToday(int count);

  /// No description provided for @reportShareImage.
  ///
  /// In ar, this message translates to:
  /// **'شارك التقرير كصورة'**
  String get reportShareImage;

  /// No description provided for @settingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get settingsPrivacy;

  /// No description provided for @appLockTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get appLockTitle;

  /// No description provided for @appLockOn.
  ///
  /// In ar, this message translates to:
  /// **'متفعل — رقم سري عند الفتح'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In ar, this message translates to:
  /// **'مش متفعل'**
  String get appLockOff;

  /// No description provided for @appLocked.
  ///
  /// In ar, this message translates to:
  /// **'نظام مقفول'**
  String get appLocked;

  /// No description provided for @appLockEnterCurrent.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرقم السري الحالي'**
  String get appLockEnterCurrent;

  /// No description provided for @appLockNewPin.
  ///
  /// In ar, this message translates to:
  /// **'اختار رقم سري جديد'**
  String get appLockNewPin;

  /// No description provided for @appLockConfirmPin.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه تاني للتأكيد'**
  String get appLockConfirmPin;

  /// No description provided for @appLockPinHint.
  ///
  /// In ar, this message translates to:
  /// **'٤ أرقام'**
  String get appLockPinHint;

  /// No description provided for @appLockChange.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الرقم السري'**
  String get appLockChange;

  /// No description provided for @appLockRemove.
  ///
  /// In ar, this message translates to:
  /// **'شيل القفل'**
  String get appLockRemove;

  /// No description provided for @appLockRemoved.
  ///
  /// In ar, this message translates to:
  /// **'اتشال قفل التطبيق'**
  String get appLockRemoved;

  /// No description provided for @appLockSet.
  ///
  /// In ar, this message translates to:
  /// **'اتفعل قفل التطبيق'**
  String get appLockSet;

  /// No description provided for @challengeShare.
  ///
  /// In ar, this message translates to:
  /// **'شارك التحدي'**
  String get challengeShare;

  /// No description provided for @challengeCompare.
  ///
  /// In ar, this message translates to:
  /// **'قارن مع صاحبك'**
  String get challengeCompare;

  /// No description provided for @challengeCodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كود التحدي بتاعك'**
  String get challengeCodeTitle;

  /// No description provided for @challengeCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'ابعته لصاحبك وهو يدخل كوده عندك'**
  String get challengeCodeHint;

  /// No description provided for @challengeShareText.
  ///
  /// In ar, this message translates to:
  /// **'تحدي الأسبوع في نظام: {challenge}. الكود: {code}'**
  String challengeShareText(String challenge, String code);

  /// No description provided for @challengeEnterCode.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود صاحبك'**
  String get challengeEnterCode;

  /// No description provided for @challengeCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش صح، اتأكد من الأرقام'**
  String get challengeCodeInvalid;

  /// No description provided for @challengeOtherWeek.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده لأسبوع تاني، المقارنة لازم تكون في نفس الأسبوع'**
  String get challengeOtherWeek;

  /// No description provided for @challengeOtherKind.
  ///
  /// In ar, this message translates to:
  /// **'كل واحد فيكم عامل تحدي مختلف، بس دي النتيجة'**
  String get challengeOtherKind;

  /// No description provided for @challengeYou.
  ///
  /// In ar, this message translates to:
  /// **'إنت'**
  String get challengeYou;

  /// No description provided for @challengeFriend.
  ///
  /// In ar, this message translates to:
  /// **'صاحبك'**
  String get challengeFriend;

  /// No description provided for @challengeAhead.
  ///
  /// In ar, this message translates to:
  /// **'إنت متقدم 🎉'**
  String get challengeAhead;

  /// No description provided for @challengeBehind.
  ///
  /// In ar, this message translates to:
  /// **'صاحبك متقدم عليك'**
  String get challengeBehind;

  /// No description provided for @challengeTied.
  ///
  /// In ar, this message translates to:
  /// **'متعادلين'**
  String get challengeTied;

  /// No description provided for @challengeDone2.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get challengeDone2;

  /// No description provided for @screenTimeTitle.
  ///
  /// In ar, this message translates to:
  /// **'وقت الشاشة'**
  String get screenTimeTitle;

  /// No description provided for @screenTimeGrantHint.
  ///
  /// In ar, this message translates to:
  /// **'عشان نعرض وقت الشاشة، فعّل صلاحية الوصول للاستخدام من إعدادات الموبايل'**
  String get screenTimeGrantHint;

  /// No description provided for @screenTimeGrant.
  ///
  /// In ar, this message translates to:
  /// **'فعّلها'**
  String get screenTimeGrant;

  /// No description provided for @screenTimeToday.
  ///
  /// In ar, this message translates to:
  /// **'النهارده: {duration}'**
  String screenTimeToday(String duration);

  /// No description provided for @screenTimeDuration.
  ///
  /// In ar, this message translates to:
  /// **'{hours}س {minutes}د'**
  String screenTimeDuration(int hours, int minutes);

  /// No description provided for @kahfReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة: سورة الكهف'**
  String get kahfReminderTitle;

  /// No description provided for @kahfReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ سورة الكهف النهارده، نور لك للجمعة اللي جاية'**
  String get kahfReminderBody;

  /// No description provided for @kahfReminderSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تذكير سورة الكهف يوم الجمعة'**
  String get kahfReminderSwitch;

  /// No description provided for @quietHoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساعات الهدوء'**
  String get quietHoursTitle;

  /// No description provided for @quietHoursSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات في الفترة دي بتوصل من غير صوت. تنبيهات الصلاة بتفضل بصوت.'**
  String get quietHoursSubtitle;

  /// No description provided for @quietHoursFrom.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get quietHoursFrom;

  /// No description provided for @quietHoursTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get quietHoursTo;

  /// No description provided for @dayOffToday.
  ///
  /// In ar, this message translates to:
  /// **'النهارده إجازة (جمّد الستريك)'**
  String get dayOffToday;

  /// No description provided for @dayOffClear.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء إجازة النهارده'**
  String get dayOffClear;

  /// No description provided for @dayOffSet.
  ///
  /// In ar, this message translates to:
  /// **'تمام، النهارده إجازة. الستريك مش هيتكسر.'**
  String get dayOffSet;

  /// No description provided for @dayOffCleared.
  ///
  /// In ar, this message translates to:
  /// **'اتلغت الإجازة.'**
  String get dayOffCleared;

  /// No description provided for @dayOffLimit.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تجمّد يومين بس في أي 7 أيام.'**
  String get dayOffLimit;

  /// No description provided for @appLockBiometricReason.
  ///
  /// In ar, this message translates to:
  /// **'افتح نظام'**
  String get appLockBiometricReason;

  /// No description provided for @appLockUseBiometric.
  ///
  /// In ar, this message translates to:
  /// **'استخدم البصمة'**
  String get appLockUseBiometric;

  /// No description provided for @appLockBiometricOn.
  ///
  /// In ar, this message translates to:
  /// **'الفتح بالبصمة أو الوش'**
  String get appLockBiometricOn;

  /// No description provided for @appLockBiometricOff.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الفتح بالبصمة'**
  String get appLockBiometricOff;

  /// No description provided for @appLockBiometricUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بصمة أو وش متسجّلين على الموبايل ده.'**
  String get appLockBiometricUnavailable;

  /// No description provided for @appLockBiometricEnabled.
  ///
  /// In ar, this message translates to:
  /// **'الفتح بالبصمة اتفعّل. والـ PIN لسه شغال.'**
  String get appLockBiometricEnabled;

  /// No description provided for @appLockBiometricDisabled.
  ///
  /// In ar, this message translates to:
  /// **'الفتح بالبصمة اتقفل.'**
  String get appLockBiometricDisabled;

  /// No description provided for @diaryTemplateQuickTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة سريعة'**
  String get diaryTemplateQuickTitle;

  /// No description provided for @diaryQuickQ1.
  ///
  /// In ar, this message translates to:
  /// **'يومي كان عامل إزاي في جملة؟'**
  String get diaryQuickQ1;

  /// No description provided for @diaryQuickQ2.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي مشي كويس وإيه اللي مشيش؟'**
  String get diaryQuickQ2;

  /// No description provided for @diaryQuickQ3.
  ///
  /// In ar, this message translates to:
  /// **'إيه حاجة هعملها أحسن بكرة؟'**
  String get diaryQuickQ3;

  /// No description provided for @diaryTemplateGratitudeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الامتنان'**
  String get diaryTemplateGratitudeTitle;

  /// No description provided for @diaryGratitude1.
  ///
  /// In ar, this message translates to:
  /// **'١. أنا ممتن لـ...'**
  String get diaryGratitude1;

  /// No description provided for @diaryGratitude2.
  ///
  /// In ar, this message translates to:
  /// **'٢. أنا ممتن لـ...'**
  String get diaryGratitude2;

  /// No description provided for @diaryGratitude3.
  ///
  /// In ar, this message translates to:
  /// **'٣. أنا ممتن لـ...'**
  String get diaryGratitude3;

  /// No description provided for @weeklyReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة الأسبوعية'**
  String get weeklyReviewTitle;

  /// No description provided for @weeklyReviewSummary.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get weeklyReviewSummary;

  /// No description provided for @weeklyReviewScore.
  ///
  /// In ar, this message translates to:
  /// **'متوسط نتيجة حياتك'**
  String get weeklyReviewScore;

  /// No description provided for @weeklyReviewHabits.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلات العادات الأسبوع ده'**
  String get weeklyReviewHabits;

  /// No description provided for @weeklyReviewMood.
  ///
  /// In ar, this message translates to:
  /// **'متوسط المزاج'**
  String get weeklyReviewMood;

  /// No description provided for @weeklyReviewUp.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {points} نقطة عن الأسبوع اللي قبله'**
  String weeklyReviewUp(int points);

  /// No description provided for @weeklyReviewDown.
  ///
  /// In ar, this message translates to:
  /// **'نقصان {points} نقطة عن الأسبوع اللي قبله'**
  String weeklyReviewDown(int points);

  /// No description provided for @weeklyReviewBestDay.
  ///
  /// In ar, this message translates to:
  /// **'أحسن يوم: {day} ({score})'**
  String weeklyReviewBestDay(String day, int score);

  /// No description provided for @weeklyReviewActiveDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش أيام نشطة} =1{يوم نشط} =2{يومين نشطين} few{{count} أيام نشطة} other{{count} يوم نشط}}'**
  String weeklyReviewActiveDays(int count);

  /// No description provided for @weeklyReviewSince.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع من {date}'**
  String weeklyReviewSince(String date);

  /// No description provided for @moodYearTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزاج في {year}'**
  String moodYearTitle(int year);

  /// No description provided for @moodLow.
  ///
  /// In ar, this message translates to:
  /// **'وحش'**
  String get moodLow;

  /// No description provided for @moodHigh.
  ///
  /// In ar, this message translates to:
  /// **'حلو'**
  String get moodHigh;

  /// No description provided for @bestStudyTimeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أفضل وقت للمذاكرة'**
  String get bestStudyTimeTitle;

  /// No description provided for @bestStudyTimeEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل كام جلسة مذاكرة كمان وأقولك إمتى بتركز أحسن.'**
  String get bestStudyTimeEmpty;

  /// No description provided for @bestStudyTimeBody.
  ///
  /// In ar, this message translates to:
  /// **'أكتر وقت بتذاكر فيه من {from} لـ {to} ({percent}% من وقتك). حاول تحط أصعب مادة فيه.'**
  String bestStudyTimeBody(String from, String to, int percent);

  /// No description provided for @exportCsv.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In ar, this message translates to:
  /// **'ملف جدول لكل نوع بيانات (يفتح في Excel أو Sheets)'**
  String get exportCsvHint;

  /// No description provided for @exportPdf.
  ///
  /// In ar, this message translates to:
  /// **'تقرير PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfHint.
  ///
  /// In ar, this message translates to:
  /// **'ملخص من صفحة واحدة لآخر 30 يوم'**
  String get exportPdfHint;

  /// No description provided for @exportNothing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بيانات تتصدّر لسه.'**
  String get exportNothing;

  /// No description provided for @pdfTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظام: آخر 30 يوم'**
  String get pdfTitle;

  /// No description provided for @pdfPrayers.
  ///
  /// In ar, this message translates to:
  /// **'صلوات اتصلت'**
  String get pdfPrayers;

  /// No description provided for @pdfQuran.
  ///
  /// In ar, this message translates to:
  /// **'صفحات القرآن'**
  String get pdfQuran;

  /// No description provided for @pdfStudy.
  ///
  /// In ar, this message translates to:
  /// **'دقائق المذاكرة'**
  String get pdfStudy;

  /// No description provided for @pdfWorkouts.
  ///
  /// In ar, this message translates to:
  /// **'تمارين'**
  String get pdfWorkouts;

  /// No description provided for @pdfHabits.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلات العادات'**
  String get pdfHabits;

  /// No description provided for @pdfTasks.
  ///
  /// In ar, this message translates to:
  /// **'مهام اتنجزت'**
  String get pdfTasks;

  /// No description provided for @pdfSleep.
  ///
  /// In ar, this message translates to:
  /// **'متوسط النوم (ساعات)'**
  String get pdfSleep;

  /// No description provided for @pdfMood.
  ///
  /// In ar, this message translates to:
  /// **'متوسط المزاج (من 1 لـ 5)'**
  String get pdfMood;

  /// No description provided for @pdfWater.
  ///
  /// In ar, this message translates to:
  /// **'أكواب المية'**
  String get pdfWater;

  /// No description provided for @thirtyDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديات 30 يوم'**
  String get thirtyDayTitle;

  /// No description provided for @thirtyDayNew.
  ///
  /// In ar, this message translates to:
  /// **'تحدي جديد'**
  String get thirtyDayNew;

  /// No description provided for @thirtyDayEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار تحدي 30 يوم'**
  String get thirtyDayEmptyTitle;

  /// No description provided for @thirtyDayEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'علامة كل يوم لمدة 30 يوم. وشارات عند 7 و14 و21 و30.'**
  String get thirtyDayEmptyMessage;

  /// No description provided for @thirtyDayDone.
  ///
  /// In ar, this message translates to:
  /// **'مبروك! خلصت الـ30 يوم كلهم.'**
  String get thirtyDayDone;

  /// No description provided for @thirtyDayProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من 30 يوم، السلسلة {streak}'**
  String thirtyDayProgress(int done, int streak);

  /// No description provided for @thirtyDayTickToday.
  ///
  /// In ar, this message translates to:
  /// **'عملتها النهارده'**
  String get thirtyDayTickToday;

  /// No description provided for @thirtyDayTickedToday.
  ///
  /// In ar, this message translates to:
  /// **'اتعملت النهارده'**
  String get thirtyDayTickedToday;

  /// No description provided for @goalBreakDown.
  ///
  /// In ar, this message translates to:
  /// **'قسّمه لمهام'**
  String get goalBreakDown;

  /// No description provided for @goalBreakDownDone.
  ///
  /// In ar, this message translates to:
  /// **'اتضافت مهمة فيها {count} خطوة شهرية'**
  String goalBreakDownDone(int count);

  /// No description provided for @goalStepTitle.
  ///
  /// In ar, this message translates to:
  /// **'شهر {month}: وصّل لـ {total} {unit}'**
  String goalStepTitle(int month, int total, String unit);

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المهام والأفكار والكتب والأهداف'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نتايج'**
  String get searchNoResults;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get searchTitle;

  /// No description provided for @quickAddNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة سريعة'**
  String get quickAddNotifTitle;

  /// No description provided for @quickAddNotifSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعار دايم تكتب فيه مهمة وتتضاف'**
  String get quickAddNotifSubtitle;

  /// No description provided for @quickAddNotifHint.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المهمة'**
  String get quickAddNotifHint;

  /// No description provided for @quickAddNotifButton.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهمة'**
  String get quickAddNotifButton;

  /// No description provided for @ramadanTitle.
  ///
  /// In ar, this message translates to:
  /// **'وضع رمضان'**
  String get ramadanTitle;

  /// No description provided for @ramadanFasted.
  ///
  /// In ar, this message translates to:
  /// **'صمت'**
  String get ramadanFasted;

  /// No description provided for @ramadanTaraweeh.
  ///
  /// In ar, this message translates to:
  /// **'تراويح'**
  String get ramadanTaraweeh;

  /// No description provided for @ramadanDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String ramadanDayLabel(int day);

  /// No description provided for @ramadanDayOf.
  ///
  /// In ar, this message translates to:
  /// **'النهاردة يوم {day} من رمضان'**
  String ramadanDayOf(int day);

  /// No description provided for @ramadanStartsIn.
  ///
  /// In ar, this message translates to:
  /// **'رمضان باقي عليه {days} يوم'**
  String ramadanStartsIn(int days);

  /// No description provided for @ramadanSummary.
  ///
  /// In ar, this message translates to:
  /// **'صمت {fasted} يوم، وصليت التراويح {taraweeh} ليلة'**
  String ramadanSummary(int fasted, int taraweeh);

  /// No description provided for @zakatTitle.
  ///
  /// In ar, this message translates to:
  /// **'حاسبة الزكاة'**
  String get zakatTitle;

  /// No description provided for @zakatIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اللي معاك من سنة هجرية كاملة. سعر الدهب بالجرام النهاردة.'**
  String get zakatIntro;

  /// No description provided for @zakatCash.
  ///
  /// In ar, this message translates to:
  /// **'الكاش والمدخرات'**
  String get zakatCash;

  /// No description provided for @zakatGoldGrams.
  ///
  /// In ar, this message translates to:
  /// **'الدهب (جرام)'**
  String get zakatGoldGrams;

  /// No description provided for @zakatGoldPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر جرام الدهب'**
  String get zakatGoldPrice;

  /// No description provided for @zakatOther.
  ///
  /// In ar, this message translates to:
  /// **'أصول تانية (بضاعة، استثمارات)'**
  String get zakatOther;

  /// No description provided for @zakatDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون عليك دلوقتي'**
  String get zakatDebts;

  /// No description provided for @zakatNeedPrice.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر جرام الدهب عشان النصاب يتحسب'**
  String get zakatNeedPrice;

  /// No description provided for @zakatDue.
  ///
  /// In ar, this message translates to:
  /// **'الزكاة المستحقة: {amount}'**
  String zakatDue(String amount);

  /// No description provided for @zakatBelowNisab.
  ///
  /// In ar, this message translates to:
  /// **'أقل من النصاب ({nisab}). مفيش زكاة.'**
  String zakatBelowNisab(String nisab);

  /// No description provided for @zakatNote.
  ///
  /// In ar, this message translates to:
  /// **'النصاب 85 جرام دهب والنسبة 2.5%. ده تقدير، واسأل أهل العلم في الحالات الخاصة.'**
  String get zakatNote;

  /// No description provided for @windDownTitle.
  ///
  /// In ar, this message translates to:
  /// **'روتين قبل النوم'**
  String get windDownTitle;

  /// No description provided for @windDownSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير كل ليلة تبدأ تهدّي يومك'**
  String get windDownSubtitle;

  /// No description provided for @windDownOpen.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير'**
  String get windDownOpen;

  /// No description provided for @windDownChecklist.
  ///
  /// In ar, this message translates to:
  /// **'افتح قايمة الليلة'**
  String get windDownChecklist;

  /// No description provided for @windDownIntro.
  ///
  /// In ar, this message translates to:
  /// **'كام خطوة صغيرة عشان تنام أسهل.'**
  String get windDownIntro;

  /// No description provided for @windDownScreens.
  ///
  /// In ar, this message translates to:
  /// **'سيب الموبايل والشاشات'**
  String get windDownScreens;

  /// No description provided for @windDownLights.
  ///
  /// In ar, this message translates to:
  /// **'قلل الإضاءة'**
  String get windDownLights;

  /// No description provided for @windDownWudu.
  ///
  /// In ar, this message translates to:
  /// **'اتوضى'**
  String get windDownWudu;

  /// No description provided for @windDownAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار النوم'**
  String get windDownAdhkar;

  /// No description provided for @windDownAlarm.
  ///
  /// In ar, this message translates to:
  /// **'ظبط منبه بكرة'**
  String get windDownAlarm;

  /// No description provided for @windDownReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'وقت تهدّي وتجهز للنوم'**
  String get windDownReminderTitle;

  /// No description provided for @windDownReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'سيب الشاشة وابدأ روتين النوم.'**
  String get windDownReminderBody;

  /// No description provided for @widgetNoTasks.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مهام النهاردة'**
  String get widgetNoTasks;

  /// No description provided for @voiceNoteRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجّل ملاحظة صوتية'**
  String get voiceNoteRecord;

  /// No description provided for @voiceNoteStop.
  ///
  /// In ar, this message translates to:
  /// **'وقف'**
  String get voiceNoteStop;

  /// No description provided for @voiceNoteFailed.
  ///
  /// In ar, this message translates to:
  /// **'معرفتش أسجل. اتأكد من إذن المايك.'**
  String get voiceNoteFailed;

  /// No description provided for @voiceNotesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} ملاحظة صوتية'**
  String voiceNotesCount(int count);

  /// No description provided for @voiceNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة صوتية {n}'**
  String voiceNoteLabel(int n);

  /// No description provided for @moneyThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده'**
  String get moneyThisWeek;

  /// No description provided for @moneySetWeeklyBudget.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية الأسبوع'**
  String get moneySetWeeklyBudget;

  /// No description provided for @moneyDisabled.
  ///
  /// In ar, this message translates to:
  /// **'قسم الفلوس مقفول. شغّله من إعدادات الفلوس.'**
  String get moneyDisabled;

  /// No description provided for @sectionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get sectionsTitle;

  /// No description provided for @sectionsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار الأقسام اللي تظهر في التطبيق'**
  String get sectionsSubtitle;

  /// No description provided for @sectionsHint.
  ///
  /// In ar, this message translates to:
  /// **'اقفل أي قسم مش محتاجه. بياناتك مش بتتمسح وترجع لما تفتحه تاني.'**
  String get sectionsHint;

  /// No description provided for @financeSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الفلوس'**
  String get financeSettingsTitle;

  /// No description provided for @financeSettingsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية أسبوعية أو شهرية، حدود، وإيه اللي يظهر'**
  String get financeSettingsSubtitle;

  /// No description provided for @financeEnable.
  ///
  /// In ar, this message translates to:
  /// **'قسم الفلوس'**
  String get financeEnable;

  /// No description provided for @financeEnableHint.
  ///
  /// In ar, this message translates to:
  /// **'اقفله لو مش عايز تتابع فلوسك'**
  String get financeEnableHint;

  /// No description provided for @financeBudgetMode.
  ///
  /// In ar, this message translates to:
  /// **'نظام الميزانية'**
  String get financeBudgetMode;

  /// No description provided for @financeModeMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهرية'**
  String get financeModeMonthly;

  /// No description provided for @financeModeWeekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعية'**
  String get financeModeWeekly;

  /// No description provided for @financeModeNone.
  ///
  /// In ar, this message translates to:
  /// **'من غير'**
  String get financeModeNone;

  /// No description provided for @financeNoBudgetHint.
  ///
  /// In ar, this message translates to:
  /// **'من غير ميزانية: مفيش كارت ميزانية ولا شريط تقدم.'**
  String get financeNoBudgetHint;

  /// No description provided for @financeWeekStart.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع يبدأ يوم'**
  String get financeWeekStart;

  /// No description provided for @financeCategoryLimits.
  ///
  /// In ar, this message translates to:
  /// **'حد لكل فئة (اختياري)'**
  String get financeCategoryLimits;

  /// No description provided for @financeNoLimit.
  ///
  /// In ar, this message translates to:
  /// **'من غير حد'**
  String get financeNoLimit;

  /// No description provided for @financeDisplay.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي يظهر'**
  String get financeDisplay;

  /// No description provided for @financeShowBudget.
  ///
  /// In ar, this message translates to:
  /// **'كارت الميزانية'**
  String get financeShowBudget;

  /// No description provided for @financeShowChart.
  ///
  /// In ar, this message translates to:
  /// **'الصرف حسب الفئة'**
  String get financeShowChart;

  /// No description provided for @financeShowGoals.
  ///
  /// In ar, this message translates to:
  /// **'أهداف الادخار'**
  String get financeShowGoals;

  /// No description provided for @financeShowDebts.
  ///
  /// In ar, this message translates to:
  /// **'السلف والديون'**
  String get financeShowDebts;

  /// No description provided for @financeShowRecent.
  ///
  /// In ar, this message translates to:
  /// **'آخر المصاريف'**
  String get financeShowRecent;

  /// No description provided for @recoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإقلاع'**
  String get recoveryTitle;

  /// No description provided for @recoveryUrgeNow.
  ///
  /// In ar, this message translates to:
  /// **'عندي رغبة دلوقتي'**
  String get recoveryUrgeNow;

  /// No description provided for @recoveryStreakLabel.
  ///
  /// In ar, this message translates to:
  /// **'السلسلة الحالية'**
  String get recoveryStreakLabel;

  /// No description provided for @recoveryBestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أحسن سلسلة'**
  String get recoveryBestStreak;

  /// No description provided for @recoveryDaysCount.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم'**
  String recoveryDaysCount(int days);

  /// No description provided for @recoveryThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده'**
  String get recoveryThisWeek;

  /// No description provided for @recoveryUrgesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} رغبة'**
  String recoveryUrgesCount(int count);

  /// No description provided for @recoverySlipsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مرة وقعت'**
  String recoverySlipsCount(int count);

  /// No description provided for @recoveryResistedShare.
  ///
  /// In ar, this message translates to:
  /// **'عدّت من غير ما تقع'**
  String get recoveryResistedShare;

  /// No description provided for @recoveryPatterns.
  ///
  /// In ar, this message translates to:
  /// **'أنماطك'**
  String get recoveryPatterns;

  /// No description provided for @recoveryRiskyHour.
  ///
  /// In ar, this message translates to:
  /// **'أكتر وقت خطر: {hour}'**
  String recoveryRiskyHour(String hour);

  /// No description provided for @recoveryTopTriggers.
  ///
  /// In ar, this message translates to:
  /// **'أكتر حاجة بتسبقها'**
  String get recoveryTopTriggers;

  /// No description provided for @recoveryNotEnoughData.
  ///
  /// In ar, this message translates to:
  /// **'لسه محتاج تسجل كام مرة عشان تطلع الأنماط'**
  String get recoveryNotEnoughData;

  /// No description provided for @recoveryPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطتك'**
  String get recoveryPlan;

  /// No description provided for @recoveryReasons.
  ///
  /// In ar, this message translates to:
  /// **'ليه بطلت'**
  String get recoveryReasons;

  /// No description provided for @recoveryAddReason.
  ///
  /// In ar, this message translates to:
  /// **'ضيف سبب'**
  String get recoveryAddReason;

  /// No description provided for @recoveryReasonsHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سببك بكلامك، هيظهرلك في اللحظة الصعبة.'**
  String get recoveryReasonsHint;

  /// No description provided for @recoveryActions.
  ///
  /// In ar, this message translates to:
  /// **'بدائل أقل من دقيقة'**
  String get recoveryActions;

  /// No description provided for @recoveryAddAction.
  ///
  /// In ar, this message translates to:
  /// **'ضيف بديل'**
  String get recoveryAddAction;

  /// No description provided for @recoveryActionsHint.
  ///
  /// In ar, this message translates to:
  /// **'أي حاجة تعملها في أقل من دقيقة وتكسر اللحظة.'**
  String get recoveryActionsHint;

  /// No description provided for @recoveryHelpedTimes.
  ///
  /// In ar, this message translates to:
  /// **'نفع {count} مرة'**
  String recoveryHelpedTimes(int count);

  /// No description provided for @recoveryFriction.
  ///
  /// In ar, this message translates to:
  /// **'قلل الوصول'**
  String get recoveryFriction;

  /// No description provided for @recoveryFrictionHint.
  ///
  /// In ar, this message translates to:
  /// **'خطوات تعملها مرة واحدة تخلي الوصول أصعب.'**
  String get recoveryFrictionHint;

  /// No description provided for @recoveryFrictionProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String recoveryFrictionProgress(int done, int total);

  /// No description provided for @recoveryHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get recoveryHistory;

  /// No description provided for @recoveryHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة متسجلة لسه'**
  String get recoveryHistoryEmpty;

  /// No description provided for @recoveryUrgeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لحظة رغبة'**
  String get recoveryUrgeTitle;

  /// No description provided for @recoveryTriggerQuestion.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي جاي في دماغك؟'**
  String get recoveryTriggerQuestion;

  /// No description provided for @recoveryTriggerSkip.
  ///
  /// In ar, this message translates to:
  /// **'مش مهم دلوقتي'**
  String get recoveryTriggerSkip;

  /// No description provided for @recoveryBreatheTitle.
  ///
  /// In ar, this message translates to:
  /// **'خد 90 ثانية'**
  String get recoveryBreatheTitle;

  /// No description provided for @recoveryBreatheHint.
  ///
  /// In ar, this message translates to:
  /// **'شهيق 4 ثواني، حبس 4، زفير 6. العداد بيخلص لوحده.'**
  String get recoveryBreatheHint;

  /// No description provided for @recoveryBreatheDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get recoveryBreatheDone;

  /// No description provided for @recoveryPickAction.
  ///
  /// In ar, this message translates to:
  /// **'اعمل حاجة منهم دلوقتي'**
  String get recoveryPickAction;

  /// No description provided for @recoveryActionDone.
  ///
  /// In ar, this message translates to:
  /// **'عملتها'**
  String get recoveryActionDone;

  /// No description provided for @recoveryHowIsIt.
  ///
  /// In ar, this message translates to:
  /// **'الرغبة راحت؟'**
  String get recoveryHowIsIt;

  /// No description provided for @recoveryPassed.
  ///
  /// In ar, this message translates to:
  /// **'عدّت'**
  String get recoveryPassed;

  /// No description provided for @recoveryStillThere.
  ///
  /// In ar, this message translates to:
  /// **'لسه موجودة'**
  String get recoveryStillThere;

  /// No description provided for @recoverySlipped.
  ///
  /// In ar, this message translates to:
  /// **'وقعت'**
  String get recoverySlipped;

  /// No description provided for @recoveryLogSlip.
  ///
  /// In ar, this message translates to:
  /// **'سجل إنك وقعت'**
  String get recoveryLogSlip;

  /// No description provided for @recoverySlipLogged.
  ///
  /// In ar, this message translates to:
  /// **'متسجل. بكرة يوم جديد.'**
  String get recoverySlipLogged;

  /// No description provided for @recoveryUrgeLogged.
  ///
  /// In ar, this message translates to:
  /// **'متسجل'**
  String get recoveryUrgeLogged;

  /// No description provided for @recoveryEmergency.
  ///
  /// In ar, this message translates to:
  /// **'لو الرغبة قوية'**
  String get recoveryEmergency;

  /// No description provided for @recoveryRememberThis.
  ///
  /// In ar, this message translates to:
  /// **'افتكر ده'**
  String get recoveryRememberThis;

  /// No description provided for @recoveryNoReasonYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش سبب مكتوب. اكتب واحد في القسم.'**
  String get recoveryNoReasonYet;

  /// No description provided for @recoveryNightReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير وقت الخطر'**
  String get recoveryNightReminder;

  /// No description provided for @recoveryNightReminderHint.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه يومي في الوقت اللي بيطلع من سجلك إنه أخطر.'**
  String get recoveryNightReminderHint;

  /// No description provided for @recoveryDisabled.
  ///
  /// In ar, this message translates to:
  /// **'قسم الإقلاع مقفول من الإعدادات'**
  String get recoveryDisabled;

  /// No description provided for @recoveryPrivacyHint.
  ///
  /// In ar, this message translates to:
  /// **'كل حاجة هنا على الموبايل بس. لو حابب، اقفل التطبيق ببصمة أو PIN من الإعدادات.'**
  String get recoveryPrivacyHint;

  /// No description provided for @recoveryOpenPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'افتح الإعدادات'**
  String get recoveryOpenPrivacy;

  /// No description provided for @recoveryToday.
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get recoveryToday;

  /// No description provided for @recoveryDelete.
  ///
  /// In ar, this message translates to:
  /// **'امسح'**
  String get recoveryDelete;

  /// No description provided for @recoveryIntensityQuestion.
  ///
  /// In ar, this message translates to:
  /// **'قوية قد إيه؟'**
  String get recoveryIntensityQuestion;

  /// No description provided for @recoveryIntensityLight.
  ///
  /// In ar, this message translates to:
  /// **'خفيفة'**
  String get recoveryIntensityLight;

  /// No description provided for @recoveryIntensityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get recoveryIntensityMedium;

  /// No description provided for @recoveryIntensityStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوية'**
  String get recoveryIntensityStrong;

  /// No description provided for @recoveryNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get recoveryNoteHint;

  /// No description provided for @recoverySave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get recoverySave;

  /// No description provided for @recoveryCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get recoveryCancel;

  /// No description provided for @recoveryStartFresh.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من جديد'**
  String get recoveryStartFresh;

  /// No description provided for @recoveryStreakRestart.
  ///
  /// In ar, this message translates to:
  /// **'السلسلة بتبدأ من جديد من هنا. مفيش كلام محاضرات.'**
  String get recoveryStreakRestart;

  /// No description provided for @recoveryHoursTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرغبات على مدار اليوم'**
  String get recoveryHoursTitle;

  /// No description provided for @recoveryNoLogsYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش سجل. أول ما تسجل، الأنماط هتظهر هنا.'**
  String get recoveryNoLogsYet;

  /// No description provided for @recoveryLoggedAt.
  ///
  /// In ar, this message translates to:
  /// **'{when}'**
  String recoveryLoggedAt(String when);

  /// No description provided for @recoveryAddOwn.
  ///
  /// In ar, this message translates to:
  /// **'ضيف بتاعك'**
  String get recoveryAddOwn;

  /// No description provided for @recoveryTriggerAlone.
  ///
  /// In ar, this message translates to:
  /// **'لوحدي'**
  String get recoveryTriggerAlone;

  /// No description provided for @recoveryTriggerBored.
  ///
  /// In ar, this message translates to:
  /// **'ملل'**
  String get recoveryTriggerBored;

  /// No description provided for @recoveryTriggerStressed.
  ///
  /// In ar, this message translates to:
  /// **'توتر'**
  String get recoveryTriggerStressed;

  /// No description provided for @recoveryTriggerLateNight.
  ///
  /// In ar, this message translates to:
  /// **'وقت متأخر'**
  String get recoveryTriggerLateNight;

  /// No description provided for @recoveryTriggerPhoneInBed.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل في السرير'**
  String get recoveryTriggerPhoneInBed;

  /// No description provided for @recoveryTriggerImages.
  ///
  /// In ar, this message translates to:
  /// **'صور أو فيديوهات'**
  String get recoveryTriggerImages;

  /// No description provided for @recoveryTriggerSocialMedia.
  ///
  /// In ar, this message translates to:
  /// **'سوشيال ميديا'**
  String get recoveryTriggerSocialMedia;

  /// No description provided for @recoveryTriggerTired.
  ///
  /// In ar, this message translates to:
  /// **'تعبان'**
  String get recoveryTriggerTired;

  /// No description provided for @recoveryTriggerOther.
  ///
  /// In ar, this message translates to:
  /// **'حاجة تانية'**
  String get recoveryTriggerOther;

  /// No description provided for @recoveryActionWater.
  ///
  /// In ar, this message translates to:
  /// **'كوباية مية ساقعة'**
  String get recoveryActionWater;

  /// No description provided for @recoveryActionLeave.
  ///
  /// In ar, this message translates to:
  /// **'اقفل الموبايل واقعد في أوضة تانية'**
  String get recoveryActionLeave;

  /// No description provided for @recoveryActionPushups.
  ///
  /// In ar, this message translates to:
  /// **'10 ضغط'**
  String get recoveryActionPushups;

  /// No description provided for @recoveryActionWudu.
  ///
  /// In ar, this message translates to:
  /// **'اتوضي وصلي ركعتين'**
  String get recoveryActionWudu;

  /// No description provided for @recoveryActionWalk.
  ///
  /// In ar, this message translates to:
  /// **'اخرج مشي 5 دقايق'**
  String get recoveryActionWalk;

  /// No description provided for @recoveryActionShower.
  ///
  /// In ar, this message translates to:
  /// **'دش بمية ساقعة'**
  String get recoveryActionShower;

  /// No description provided for @recoveryActionWrite.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اللي حاسه في اليوميات'**
  String get recoveryActionWrite;

  /// No description provided for @recoveryActionCall.
  ///
  /// In ar, this message translates to:
  /// **'كلم حد من صحابك'**
  String get recoveryActionCall;

  /// No description provided for @recoveryStepAppTimers.
  ///
  /// In ar, this message translates to:
  /// **'حط وقت استخدام لتطبيقات السوشيال من إعدادات الموبايل'**
  String get recoveryStepAppTimers;

  /// No description provided for @recoveryStepBlockSites.
  ///
  /// In ar, this message translates to:
  /// **'فعّل فلتر عائلي (زي Cloudflare Family أو NextDNS) على الموبايل والواي فاي'**
  String get recoveryStepBlockSites;

  /// No description provided for @recoveryStepGrayscale.
  ///
  /// In ar, this message translates to:
  /// **'شغّل الوضع الرمادي، بيقلل الإغراء'**
  String get recoveryStepGrayscale;

  /// No description provided for @recoveryStepPhoneOut.
  ///
  /// In ar, this message translates to:
  /// **'خلّي الموبايل بره أوضة النوم وانزل منبه'**
  String get recoveryStepPhoneOut;

  /// No description provided for @recoveryStepSafeSearch.
  ///
  /// In ar, this message translates to:
  /// **'اقفل البحث الآمن في جوجل ويوتيوب'**
  String get recoveryStepSafeSearch;

  /// No description provided for @recoveryStepCleanFeed.
  ///
  /// In ar, this message translates to:
  /// **'امسح أو خبّي الحسابات والجروبات اللي بتفتح الباب'**
  String get recoveryStepCleanFeed;

  /// No description provided for @recoveryStepTellSomeone.
  ///
  /// In ar, this message translates to:
  /// **'قول لحد تثق فيه إنك بتحاول، واتفقوا إنه يسألك'**
  String get recoveryStepTellSomeone;

  /// No description provided for @reminderHealthTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات مش متسجلة'**
  String get reminderHealthTitle;

  /// No description provided for @reminderHealthLine.
  ///
  /// In ar, this message translates to:
  /// **'تذكير «{channel}» مش بيتسجل على الموبايل'**
  String reminderHealthLine(String channel);

  /// No description provided for @reminderHealthHint.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد إن الإشعارات مسموحة من إعدادات الموبايل، وبعدين جرّب تاني.'**
  String get reminderHealthHint;

  /// No description provided for @reminderHealthRetry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get reminderHealthRetry;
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
