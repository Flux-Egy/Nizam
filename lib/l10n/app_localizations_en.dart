// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nizam';

  @override
  String get appTagline => 'Your companion for a better life';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navHabits => 'Habits';

  @override
  String get navSettings => 'Settings';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get undo => 'Undo';

  @override
  String get enable => 'Enable';

  @override
  String get seeAll => 'See all';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noDate => 'No date';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get lifeScoreTitle => 'Today\'s life score';

  @override
  String get scoreEmpty => 'Add a task or a habit to start your day';

  @override
  String get scoreZero => 'Let\'s go — the first step matters most';

  @override
  String get scoreStarted => 'Good start, keep going';

  @override
  String get scoreGood => 'You\'re doing well, keep it up';

  @override
  String get scoreGreat => 'Great day! Almost there';

  @override
  String get scorePerfect => 'A perfect day. Well done!';

  @override
  String get quoteAyah => 'Ayah of the day';

  @override
  String get quoteHadith => 'Hadith of the day';

  @override
  String get quoteWisdom => 'Thought of the day';

  @override
  String get quoteAnother => 'Another one';

  @override
  String get todayTasksTitle => 'Today\'s tasks';

  @override
  String get todayHabitsTitle => 'Today\'s habits';

  @override
  String get noHabitsToday => 'No habits scheduled for today. Enjoy the rest.';

  @override
  String andMore(int count) {
    return '+$count more';
  }

  @override
  String streakOf(String streak) {
    return 'Streak: $streak';
  }

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tabToday => 'Today';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabMatrix => 'Matrix';

  @override
  String get tabCompleted => 'Done';

  @override
  String get quickAddHint => 'Quick add a task…';

  @override
  String get newTask => 'New task';

  @override
  String get editTask => 'Edit task';

  @override
  String get taskTitleHint => 'What needs doing?';

  @override
  String get taskNotesHint => 'Notes (optional)';

  @override
  String get addDate => 'Date';

  @override
  String get addTime => 'Time';

  @override
  String get priority => 'Priority';

  @override
  String get priorityNone => 'None';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get category => 'Category';

  @override
  String get categoryStudy => 'Study';

  @override
  String get categoryGym => 'Gym';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryDeen => 'Deen';

  @override
  String get matrixSection => 'Eisenhower matrix';

  @override
  String get urgent => 'Urgent';

  @override
  String get important => 'Important';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatNone => 'Once';

  @override
  String get repeatDaily => 'Every day';

  @override
  String get repeatWeekdays => 'Specific days';

  @override
  String get repeatWeekly => 'Every week';

  @override
  String get repeatMonthly => 'Every month';

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderNone => 'None';

  @override
  String get reminderAtTime => 'At due time';

  @override
  String get reminder10Min => '10 min before';

  @override
  String get reminder30Min => '30 min before';

  @override
  String get reminder1Hour => '1 hour before';

  @override
  String get reminder1Day => '1 day before';

  @override
  String get reminderNeedsDate => 'Set a date to add a reminder.';

  @override
  String get subtasks => 'Subtasks';

  @override
  String get addSubtaskHint => 'Add a step…';

  @override
  String get taskCompletedMessage => 'Nice! Task done';

  @override
  String get taskDeletedMessage => 'Task deleted';

  @override
  String get taskDoneAction => 'Complete task';

  @override
  String tasksProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get todayEmptyTitle => 'Nothing due today';

  @override
  String get todayEmptyMessage => 'No tasks for today yet.';

  @override
  String get todayAllDoneTitle => 'All done for today!';

  @override
  String todayAllDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You finished $count tasks today. Nice!',
      one: 'You finished 1 task today. Nice!',
    );
    return '$_temp0';
  }

  @override
  String get upcomingEmptyTitle => 'Nothing upcoming';

  @override
  String get upcomingEmptyMessage =>
      'Tasks due later, or with no date, show up here.';

  @override
  String get completedEmptyTitle => 'No completed tasks yet';

  @override
  String get completedEmptyMessage => 'Tasks you finish will appear here.';

  @override
  String get clearCompleted => 'Clear all';

  @override
  String get clearCompletedTitle => 'Clear completed tasks?';

  @override
  String get clearCompletedMessage => 'All completed tasks will be removed.';

  @override
  String get quadrantDoNow => 'Urgent & important';

  @override
  String get quadrantDoNowHint => 'Do it now';

  @override
  String get quadrantSchedule => 'Important, not urgent';

  @override
  String get quadrantScheduleHint => 'Schedule it';

  @override
  String get quadrantQuick => 'Urgent, not important';

  @override
  String get quadrantQuickHint => 'Get it done quickly';

  @override
  String get quadrantLater => 'Neither';

  @override
  String get quadrantLaterHint => 'Leave it for later';

  @override
  String get matrixDragHint => 'Long-press a task and drag it to another box.';

  @override
  String taskReminderBody(String when) {
    return 'Due: $when';
  }

  @override
  String get habitsTitle => 'Habits';

  @override
  String get newHabit => 'New habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get habitsEmptyTitle => 'Start your first habit';

  @override
  String get habitsEmptyMessage =>
      'Small habits change your life. Add one and get going.';

  @override
  String get habitsGoodSection => 'Habits I\'m building';

  @override
  String get habitsBadSection => 'Habits I\'m quitting';

  @override
  String get habitKindGood => 'Build';

  @override
  String get habitKindBad => 'Quit';

  @override
  String get badHabitLabel => 'Habit to quit';

  @override
  String get habitNameHint => 'Habit name';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get frequency => 'How often?';

  @override
  String get frequencyDaily => 'Every day';

  @override
  String get frequencySpecificDays => 'Specific days';

  @override
  String get frequencyTimesPerWeek => 'Times a week';

  @override
  String timesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String weekProgress(int done, int target) {
    return '$done of $target this week';
  }

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Colour';

  @override
  String get dailyReminder => 'Reminder';

  @override
  String get changeTime => 'Change time';

  @override
  String reminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String trackingSince(String date) {
    return 'Tracking since $date';
  }

  @override
  String get habitDoneAction => 'Mark as done';

  @override
  String get logSlip => 'I slipped';

  @override
  String get slippedToday => 'Slipped today — tomorrow is a fresh start';

  @override
  String daysClean(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days clean',
      one: '1 day clean',
      zero: 'Day one — you\'ve got this',
    );
    return '$_temp0';
  }

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Restore';

  @override
  String get archivedHabits => 'Archived habits';

  @override
  String get archiveEmpty => 'The archive is empty';

  @override
  String get deleteHabitTitle => 'Delete habit?';

  @override
  String deleteHabitMessage(String name) {
    return '“$name” and all of its history will be deleted. Are you sure?';
  }

  @override
  String get currentStreak => 'Current streak';

  @override
  String get cleanStreak => 'Clean for';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get completionRate => 'Completion (last 30 days)';

  @override
  String get cleanRate => 'Clean days (last 30 days)';

  @override
  String get totalDone => 'Total check-ins';

  @override
  String get totalSlips => 'Total slips';

  @override
  String get history => 'History';

  @override
  String get heatmapHintGood => 'Tap any day to tick or untick it.';

  @override
  String get heatmapHintBad => 'Tap a day to log (or remove) a slip.';

  @override
  String get habitReminderBody =>
      'Time for your habit — keep the streak going 💪';

  @override
  String get habitReminderBodyBad => 'Remember your goal — you\'ve got this 💪';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameHint => 'So we can greet you';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get notificationsBlocked => 'Notifications are off';

  @override
  String get notificationsBlockedHint => 'Turn them on to receive reminders.';

  @override
  String get taskReminders => 'Task reminders';

  @override
  String get taskRemindersHint =>
      'A notification at or before a task\'s due time';

  @override
  String get habitReminders => 'Habit reminders';

  @override
  String get habitRemindersHint => 'A daily notification at each habit\'s time';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupShare => 'Share a backup';

  @override
  String get backupShareHint => 'Send it to Drive, WhatsApp or email';

  @override
  String get backupSave => 'Save a backup to this device';

  @override
  String get backupSaveHint => 'A JSON file with all your data';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupRestore => 'Restore from a backup';

  @override
  String get backupRestoreHint => 'Replaces current data with the file\'s data';

  @override
  String get backupProtected => 'Password-protected backup';

  @override
  String get backupProtectedHint =>
      'The file is locked with a password before it leaves the app';

  @override
  String get backupPasswordTitle => 'Backup password';

  @override
  String get backupPasswordMessage =>
      'Without this password nobody can open the file. If you forget it there is no way to get the backup back, so keep it somewhere you know.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Type it again';

  @override
  String get backupPasswordTooShort =>
      'The password needs at least 8 characters';

  @override
  String get backupPasswordMismatch => 'The two passwords are not the same';

  @override
  String get restorePasswordTitle => 'This backup is password-protected';

  @override
  String get restorePasswordMessage =>
      'Type the password you made this backup with.';

  @override
  String get restoreWrongPassword => 'Wrong password, try again';

  @override
  String get restoreConfirmTitle => 'Restore a backup?';

  @override
  String get restoreConfirmMessage =>
      'All current data will be replaced by the backup. This cannot be undone.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String restoreDone(int count) {
    return 'Restored $count items';
  }

  @override
  String get restoreInvalidFile => 'This file is not a valid Nizam backup.';

  @override
  String get restoreNewerVersion =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get settingsAbout => 'About';

  @override
  String versionLabel(String version) {
    return 'v$version';
  }

  @override
  String get offlineFirst => 'Works offline';

  @override
  String get offlineFirstHint => 'All your data is stored on your phone.';

  @override
  String get appearanceTitle => 'Theme & colours';

  @override
  String get themeAuto => 'Automatic';

  @override
  String get themeClassicLight => 'Classic Light';

  @override
  String get themeClassicDark => 'Classic Dark';

  @override
  String get themeGlass => 'Glass';

  @override
  String get themeMidnight => 'Midnight';

  @override
  String get themeSand => 'Sand';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get accentColor => 'Accent colour';

  @override
  String get accentDefault => 'Theme\'s own colour';

  @override
  String get accentWallpaper => 'Wallpaper colours';

  @override
  String get accentWallpaperHint =>
      'Material You: the accent follows your wallpaper';

  @override
  String get accentWallpaperUnavailable => 'Available on Android 12 and newer';

  @override
  String get font => 'Font';

  @override
  String get fontSample => 'Plan your day, win your life';

  @override
  String get performance => 'Performance';

  @override
  String get reduceBlur => 'Reduce blur';

  @override
  String get reduceBlurHint =>
      'Turn on if the Glass theme feels slow on your phone';

  @override
  String get previewTask => 'Study';

  @override
  String get previewDetail => 'Today · 5:00 PM';

  @override
  String get navDeen => 'Worship';

  @override
  String get deenTitle => 'My worship';

  @override
  String get settingsWorship => 'Prayer & worship';

  @override
  String get scorePrayers => 'Prayer';

  @override
  String get scoreQuran => 'Quran';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerJumuah => 'Jumu\'ah';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String timeLeft(String time) {
    return 'In $time';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursMinutesShort(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get todayPrayersTitle => 'Today\'s prayers';

  @override
  String prayersProgress(int done, int total) {
    return '$done of $total prayed';
  }

  @override
  String get prayerStatusOnTime => 'On time';

  @override
  String get prayerOnTimeInCongregation => 'On time, in congregation';

  @override
  String get prayerStatusLate => 'Made up late';

  @override
  String get prayerStatusMissed => 'Missed';

  @override
  String get prayerNotLogged => 'Not logged yet';

  @override
  String get prayerNotYet => 'Not time yet';

  @override
  String get prayerClear => 'Clear';

  @override
  String get prayerMarkPrayed => 'Mark as prayed';

  @override
  String prayerRecordTitle(String prayer) {
    return '$prayer prayer';
  }

  @override
  String get inCongregation => 'In congregation';

  @override
  String get inCongregationHint =>
      'Prayed with the congregation or at the mosque';

  @override
  String get prayerWeekTitle => 'Last 7 days';

  @override
  String prayerWeekSummary(int prayed, int total, int onTime) {
    return '$prayed of $total prayed, $onTime on time';
  }

  @override
  String get prayerSetupTitle => 'Get your prayer times';

  @override
  String get prayerSetupMessage =>
      'Pick your city or use your location. Times are calculated on your phone, with no internet.';

  @override
  String get chooseCity => 'Choose your city';

  @override
  String get noLocationYet => 'No location yet';

  @override
  String get prayerSettingsTitle => 'Prayer times';

  @override
  String get location => 'Location';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get useMyLocationHint => 'Once only; the location stays on your phone';

  @override
  String get myLocation => 'My location';

  @override
  String get findingLocation => 'Finding your location…';

  @override
  String get locationFailed =>
      'Couldn\'t find your location. Check that location is on, or pick your city.';

  @override
  String get searchCity => 'Search for a city…';

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get methodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Makkah)';

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodIsna => 'North America (ISNA)';

  @override
  String get asrMethod => 'Asr time';

  @override
  String get asrStandard => 'Standard';

  @override
  String get asrHanafi => 'Hanafi';

  @override
  String get todayTimes => 'Today\'s times';

  @override
  String get prayerReminders => 'Prayer alerts';

  @override
  String get prayerRemindersHint => 'A notification as each prayer time begins';

  @override
  String get adhkarReminders => 'Adhkar reminders';

  @override
  String get adhkarRemindersHint =>
      'Morning adhkar after Fajr, evening adhkar after Asr';

  @override
  String prayerReminderTitle(String prayer) {
    return 'It\'s time for $prayer';
  }

  @override
  String prayerReminderBody(String place) {
    return 'Prayer time in $place';
  }

  @override
  String get adhkarMorning => 'Morning adhkar';

  @override
  String get adhkarEvening => 'Evening adhkar';

  @override
  String get adhkarReminderBody => 'A few minutes that guard your whole day';

  @override
  String get adhkarTitle => 'Adhkar';

  @override
  String get adhkarAfterPrayer => 'After prayer';

  @override
  String get adhkarSleep => 'Before sleep';

  @override
  String get adhkarRestart => 'Start over';

  @override
  String get adhkarCompleted => 'May Allah accept it from you 🤍';

  @override
  String get adhkarDoneToday => 'Done today. May Allah accept it';

  @override
  String adhkarProgress(int done, int total) {
    return '$done of $total done. Tap a dhikr to count it';
  }

  @override
  String adhkarCountLabel(int count, int total) {
    return '$count of $total';
  }

  @override
  String adhkarDoneCount(int count) {
    return '$count of 4 done today';
  }

  @override
  String get quranTitle => 'My Quran wird';

  @override
  String get quranNoGoal => 'Set a daily goal to follow it';

  @override
  String quranTodayProgress(int done, int goal) {
    return '$done of $goal pages read today';
  }

  @override
  String quranContinueFrom(String surah, int juz, int page) {
    return 'Continue at: $surah · juz $juz · page $page';
  }

  @override
  String get quranLogAction => 'Log reading';

  @override
  String get quranLogTitle => 'How much did you read?';

  @override
  String get quranFromPage => 'From page';

  @override
  String get quranPagesRead => 'Pages';

  @override
  String quranRangeSummary(
    String fromSurah,
    int fromPage,
    String toSurah,
    int toPage,
  ) {
    return '$fromSurah p. $fromPage → $toSurah p. $toPage';
  }

  @override
  String quranPagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get quranDailyGoal => 'Daily goal (pages)';

  @override
  String get quranGoalNone => 'None';

  @override
  String get quranGoalNoneHint =>
      'No daily goal; the Quran doesn\'t count towards your day\'s score.';

  @override
  String quranGoalHint(int pages, int days) {
    return '$pages pages a day = a khatma about every $days days';
  }

  @override
  String get quranKhatmaProgress => 'Current khatma';

  @override
  String get quranKhatmas => 'Khatmas';

  @override
  String get quranStreak => 'Days in a row';

  @override
  String get quranNoReadings => 'No readings logged yet.';

  @override
  String get increase => 'Increase';

  @override
  String get decrease => 'Decrease';

  @override
  String get qiblaTitle => 'Qibla direction';

  @override
  String get qiblaNeedsLocation =>
      'Choose your city first so the Qibla can be worked out.';

  @override
  String qiblaBearing(int degrees) {
    return '$degrees° from north';
  }

  @override
  String qiblaDistance(int km, String place) {
    return 'Makkah is $km km from $place';
  }

  @override
  String get qiblaWaiting => 'Hold your phone flat in front of you…';

  @override
  String get qiblaFacing => 'You\'re facing the Qibla ✓';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Turn right $degrees°';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Turn left $degrees°';
  }

  @override
  String get qiblaNoCompass =>
      'Your phone has no compass. Use the angle below with a compass or a map.';

  @override
  String get qiblaCalibrate =>
      'The compass needs calibrating: move your phone in a figure of eight a few times.';

  @override
  String get qiblaHint =>
      'Keep away from metal and electronics for an accurate reading.';

  @override
  String get modulesTitle => 'Your areas';

  @override
  String get plannerTitle => 'Day plan';

  @override
  String get studyTitle => 'Study';

  @override
  String get gymTitle => 'Gym';

  @override
  String get nutritionTitle => 'Food & water';

  @override
  String get sleepMoodTitle => 'Sleep & mood';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get scoreStudy => 'Study';

  @override
  String get scoreWater => 'Water';

  @override
  String get plannerEmptyTitle => 'Nothing to plan';

  @override
  String get plannerEmptyMessage =>
      'Add today\'s tasks, set a study goal or a Quran wird, or choose your city so the prayers appear in the plan.';

  @override
  String plannerSummary(String time) {
    return '$time of work planned around the prayers';
  }

  @override
  String get plannerNoRoom => 'No room today';

  @override
  String get plannerNoRoomHint =>
      'There isn\'t enough free time for these. Move something or widen your day in Goals.';

  @override
  String get planStudy => 'Study';

  @override
  String planQuran(int pages) {
    return 'Quran wird ($pages pages)';
  }

  @override
  String planRest(int minutes) {
    return '$minutes min break';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String get studyStreak => 'Day streak';

  @override
  String get logStudyTime => 'Log study time';

  @override
  String get subjects => 'Subjects';

  @override
  String get subjectsEmpty =>
      'Add the subjects you study to track time per subject.';

  @override
  String get addSubject => 'Add subject';

  @override
  String get editSubject => 'Edit subject';

  @override
  String get subjectNameHint => 'Subject name';

  @override
  String get weeklyGoal => 'Weekly goal';

  @override
  String minutesOfGoal(int minutes, int goal) {
    return '$minutes of $goal min';
  }

  @override
  String get exams => 'Exams';

  @override
  String get examsEmpty => 'No upcoming exams.';

  @override
  String get addExam => 'Add exam';

  @override
  String get examTitleHint => 'Which exam?';

  @override
  String examIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today!',
    );
    return '$_temp0';
  }

  @override
  String get studyNoSessions => 'No study logged yet.';

  @override
  String get minutesLabel => 'Minutes';

  @override
  String get startFocus => 'Start focus';

  @override
  String get focusTitle => 'Focus timer';

  @override
  String get focusReady => 'Ready';

  @override
  String get focusRunning => 'Focus…';

  @override
  String get restRunning => 'Break';

  @override
  String focusBlocksDone(int count) {
    return '$count sessions finished here';
  }

  @override
  String get stopAndSave => 'Stop and save';

  @override
  String get skipRest => 'Skip break';

  @override
  String focusHint(int focus, int rest) {
    return '$focus min of focus, then a $rest min break. Time is logged for you.';
  }

  @override
  String get focusDoneTitle => 'Focus session done 🎉';

  @override
  String get focusDoneBody =>
      'Take a short break: drink water and move a little.';

  @override
  String get restDoneTitle => 'Break\'s over';

  @override
  String get restDoneBody => 'Ready for another session?';

  @override
  String get newWorkout => 'New workout';

  @override
  String get editWorkout => 'Edit workout';

  @override
  String get workoutNameHint => 'Workout name (Push, Legs…)';

  @override
  String get templates => 'Start from a template';

  @override
  String get durationLabel => 'Duration';

  @override
  String get exerciseHint => 'Exercise';

  @override
  String get reps => 'Reps';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get addSet => 'Add set';

  @override
  String workoutsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts this week',
      one: '1 workout this week',
      zero: 'No workouts this week yet',
    );
    return '$_temp0';
  }

  @override
  String volumeThisWeek(String kg) {
    return 'Volume: $kg kg';
  }

  @override
  String get personalRecords => 'Personal records';

  @override
  String setLabel(String kg, int reps) {
    return '$kg kg × $reps';
  }

  @override
  String setsCount(int count) {
    return '$count sets';
  }

  @override
  String get workoutsEmpty => 'No workouts yet. Log your first one!';

  @override
  String get water => 'Water';

  @override
  String get glasses => 'glasses';

  @override
  String glassesCount(int count) {
    return '$count glasses';
  }

  @override
  String get addGlass => 'One more glass';

  @override
  String get todayFood => 'Today\'s food';

  @override
  String caloriesTotal(int count) {
    return '$count kcal';
  }

  @override
  String caloriesOfTarget(int count, int target) {
    return '$count of $target kcal';
  }

  @override
  String proteinTotal(int grams) {
    return '$grams g protein';
  }

  @override
  String proteinOfTarget(int grams, int target) {
    return '$grams of $target g protein';
  }

  @override
  String get mealsEmpty => 'No food logged today.';

  @override
  String get addMeal => 'Log a meal';

  @override
  String get mealNameHint => 'e.g. Koshari';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get calories => 'Calories';

  @override
  String get proteinGrams => 'Protein (g)';

  @override
  String get lastNightSleep => 'Last night\'s sleep';

  @override
  String get bedtime => 'Bed';

  @override
  String get wakeTime => 'Up';

  @override
  String sleptHours(String hours) {
    return 'You slept $hours hours';
  }

  @override
  String get sleepQuality => 'Sleep quality';

  @override
  String get howAreYou => 'How are you today?';

  @override
  String get mood => 'Mood';

  @override
  String get energy => 'Energy';

  @override
  String get dayNoteHint => 'Anything to remember about today?';

  @override
  String get sleepHoursChart => 'Hours of sleep';

  @override
  String get moodChart => 'Mood';

  @override
  String get goalsTitle => 'My goals';

  @override
  String get goalsSubtitle => 'Study, water, food and the day plan';

  @override
  String get goalsHint =>
      'Every goal you set counts towards your daily score. Leave it at \'None\' to skip it.';

  @override
  String get goalsDaily => 'Daily goals';

  @override
  String get studyDailyGoal => 'Study';

  @override
  String get waterTarget => 'Water';

  @override
  String get calorieTarget => 'Calories';

  @override
  String get proteinTarget => 'Protein';

  @override
  String get focusLength => 'Focus length';

  @override
  String get breakLength => 'Break length';

  @override
  String get dayStarts => 'My day starts';

  @override
  String get dayEnds => 'My day ends';

  @override
  String get dailyReview => 'Daily review';

  @override
  String get dailyReviewHint =>
      'An evening notification to look back and plan tomorrow';

  @override
  String get reminderTime => 'Time';

  @override
  String get reviewTitle => 'Review your day 🌙';

  @override
  String get reviewBody => 'See how today went and get ready for tomorrow.';

  @override
  String get insightsTitle => 'Insights for you';

  @override
  String get insightsEmpty =>
      'Log a few more days and personal insights will start to appear.';

  @override
  String insightSleepMood(String good, String bad) {
    return 'Your mood averages $good/5 after 7+ hours of sleep and $bad/5 otherwise. Sleep matters for you!';
  }

  @override
  String insightPrayersUp(int now, int before) {
    return '$now prayers on time this week, up from $before. Keep it up!';
  }

  @override
  String insightPrayersDown(int now, int before) {
    return 'On-time prayers fell to $now from $before. Turn on prayer alerts and make wudu when the adhan comes.';
  }

  @override
  String insightStudyBelow(int avg, int goal) {
    return 'You average $avg min of study a day against a $goal min goal. Try one extra focus session early in the day.';
  }

  @override
  String insightStudyStreak(int days) {
    return '$days days of study in a row. Don\'t break the chain!';
  }

  @override
  String insightBestDay(String day, int score) {
    return 'Your best day this week was $day at $score%. What did you do that you can repeat?';
  }

  @override
  String insightLateBedtime(String time) {
    return 'You go to bed around $time on average. Sleeping earlier makes Fajr easier and sharpens your focus.';
  }

  @override
  String get insightNoWorkout =>
      'No workout yet this week. Even 20 minutes at home makes a difference.';

  @override
  String insightLowWater(int avg, int target) {
    return 'You drink $avg glasses a day against a target of $target. Keep a bottle next to you while you study.';
  }

  @override
  String insightHabitsAtRisk(int count) {
    return '$count habits still open today. There\'s still time to keep the streak!';
  }

  @override
  String insightSteadyWeek(int days, int score) {
    return '$days days this week averaging $score%. Great consistency!';
  }

  @override
  String averageScore(int score) {
    return 'This week\'s average score: $score%';
  }

  @override
  String get statsNoScores => 'Scores are recorded every day from today.';

  @override
  String onTimeThisWeek(int count, int total) {
    return '$count of $total prayers on time in the last 7 days';
  }

  @override
  String studyThisWeek(String time) {
    return '$time of study this week';
  }

  @override
  String get statsNoSleep => 'Log your sleep in \'Sleep & mood\'.';

  @override
  String averageSleep(String hours) {
    return 'You sleep $hours hours on average';
  }

  @override
  String averageMood(String mood) {
    return 'Average mood $mood/5';
  }

  @override
  String habitsRate(int rate) {
    return 'Habit completion over 30 days: $rate%';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get streaksTitle => 'Your streaks';

  @override
  String bestStreakValue(String value) {
    return 'Best: $value';
  }

  @override
  String badgesUnlocked(int count, int total) {
    return '$count of $total badges unlocked';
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
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get badgePrayerStreak => 'All five prayers, day after day';

  @override
  String get badgePrayersOnTime => 'Prayers on time';

  @override
  String get badgeCongregation => 'Prayers in congregation';

  @override
  String get badgeKhatmas => 'Quran khatmas';

  @override
  String get badgeStudyHours => 'Hours of study';

  @override
  String get badgeStudyStreak => 'Study every day';

  @override
  String get badgeWorkouts => 'Workouts';

  @override
  String get badgeGymWeeks => 'Gym weeks in a row';

  @override
  String get badgeAdhkarStreak => 'Morning & evening adhkar';

  @override
  String get badgeHabitStreak => 'Longest habit streak';

  @override
  String get badgeTasksDone => 'Tasks done';

  @override
  String get badgeChallenges => 'Challenges won';

  @override
  String get tierLocked => 'Locked';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierPlatinum => 'Platinum';

  @override
  String get tierDiamond => 'Diamond';

  @override
  String tierLegend(int level) {
    return 'Legend $level';
  }

  @override
  String get streakPrayers => 'All 5 prayers';

  @override
  String get streakStudy => 'Study';

  @override
  String get streakQuran => 'Quran';

  @override
  String get streakAdhkar => 'Adhkar';

  @override
  String get streakGym => 'Gym (weeks)';

  @override
  String get streakHabits => 'Best habit';

  @override
  String get streakGoodDays => 'Days above 70%';

  @override
  String get weeklyChallenge => 'This week\'s challenge';

  @override
  String get acceptChallenge => 'Accept';

  @override
  String get anotherChallenge => 'Another one';

  @override
  String get challengeDone => 'Challenge won! 🏆';

  @override
  String get challengeFiveOnTime => 'Pray all five on time on 5 days';

  @override
  String get challengeFajr => 'Fajr on time every day';

  @override
  String get challengeQuran => 'Read 50 pages of Quran';

  @override
  String get challengeStudy => 'Study for 10 hours';

  @override
  String get challengeWorkouts => 'Train 3 times';

  @override
  String get challengeAdhkar => 'Morning and evening adhkar on 5 days';

  @override
  String get challengeWater => 'Hit your water target on 5 days';

  @override
  String get challengeSleep => 'Sleep 7+ hours on 5 nights';

  @override
  String get challengeCongregation => 'Pray 10 prayers in congregation';

  @override
  String get revisionTitle => 'Spaced revision';

  @override
  String get revisionEmpty =>
      'Add any lesson you finish and you\'ll be reminded to revise it after 1, 3, 7, 21 and 60 days so it sticks.';

  @override
  String revisionSummary(int due, int learnt) {
    return '$due to revise today · $learnt learnt';
  }

  @override
  String revisionStage(int stage, int total) {
    return 'Review $stage of $total';
  }

  @override
  String get revisionAdd => 'Lesson to revise';

  @override
  String get revisionTopicHint => 'Lesson or chapter';

  @override
  String get reviewedAction => 'Done';

  @override
  String planRevision(String topic) {
    return 'Revise: $topic';
  }

  @override
  String get reportTitle => 'Monthly report';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String reportHeadline(int better, int total) {
    return 'Better in $better of $total areas than last month';
  }

  @override
  String reportScore(int score, int previous) {
    return 'Average score $score% (last month $previous%)';
  }

  @override
  String reportBestDay(String day, int score) {
    return 'Best day: $day at $score%';
  }

  @override
  String get reportPrayersOnTime => 'Prayers on time';

  @override
  String get reportQuranPages => 'Quran pages';

  @override
  String get reportStudy => 'Study';

  @override
  String get reportWorkouts => 'Workouts';

  @override
  String get reportHabits => 'Habit check-ins';

  @override
  String get reportTasks => 'Tasks done';

  @override
  String get reportSleep => 'Average sleep (hours)';

  @override
  String get reportHint =>
      'Compare yourself only with yourself. Each month a little better than the last.';

  @override
  String beatLastTime(String kg, int reps) {
    return 'Last time: $kg kg × $reps. Beat it!';
  }

  @override
  String insightNeverMissTwice(int count) {
    return 'You missed $count habits yesterday. Missing once is human; never miss twice!';
  }

  @override
  String get insightReflection =>
      'End of the week: write one sentence in today\'s note. What will you do better next week?';

  @override
  String get mushafTitle => 'The Quran';

  @override
  String get openMushaf => 'Open the Quran';

  @override
  String get surahsTab => 'Surahs';

  @override
  String get juzTab => 'Juz';

  @override
  String get continueReading => 'Continue reading';

  @override
  String mushafPageOf(String surah, int page) {
    return '$surah · page $page';
  }

  @override
  String get searchSurah => 'Search for a surah…';

  @override
  String juzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String ayahCount(int count) {
    return '$count ayat';
  }

  @override
  String pageShort(int page) {
    return 'p. $page';
  }

  @override
  String get mushafMode => 'Arabic / translation';

  @override
  String get textSize => 'Text size';

  @override
  String get readUpToHere => 'Read up to here';

  @override
  String mushafLogged(int count) {
    return '$count pages added to your wird';
  }

  @override
  String ayahNumber(int number) {
    return 'Ayah $number';
  }

  @override
  String get copyAyah => 'Copy ayah';

  @override
  String get themeGlassLight => 'Glass Light';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeMocha => 'Mocha';

  @override
  String get themeNord => 'Nord';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get customize => 'Customize';

  @override
  String get cornerStyle => 'Corner style';

  @override
  String get cornerSharp => 'Sharp';

  @override
  String get cornerRounded => 'Rounded';

  @override
  String get cornerRound => 'Extra round';

  @override
  String textSizeValue(int percent) {
    return 'Text size: $percent%';
  }

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionHint => 'Fewer, quicker animations';

  @override
  String get homeLayout => 'Home layout';

  @override
  String get homeCardQuote => 'Verse / hadith of the day';

  @override
  String get exerciseLibrary => 'Exercise library';

  @override
  String get exerciseLibraryHint =>
      'Photos, muscles worked and how to do each one right';

  @override
  String get pickExercise => 'Pick an exercise';

  @override
  String get searchExercise => 'Search exercises…';

  @override
  String get allExercises => 'All';

  @override
  String get groupChest => 'Chest';

  @override
  String get groupBack => 'Back';

  @override
  String get groupShoulders => 'Shoulders';

  @override
  String get groupArms => 'Arms';

  @override
  String get groupLegs => 'Legs';

  @override
  String get groupCore => 'Core';

  @override
  String get groupCardio => 'Cardio';

  @override
  String get kindWeights => 'Weights';

  @override
  String get kindBodyweight => 'Bodyweight';

  @override
  String get kindTimed => 'Timed';

  @override
  String get kindCardio => 'Cardio';

  @override
  String metLabel(String value) {
    return 'MET $value';
  }

  @override
  String get yourHistory => 'Your history';

  @override
  String get noExerciseHistory =>
      'You haven\'t done this one yet. Add it to your next workout!';

  @override
  String get howToDoIt => 'Step by step';

  @override
  String get addToWorkout => 'Add to workout';

  @override
  String get addExercise => 'From the library';

  @override
  String repsCount(int count) {
    return '$count reps';
  }

  @override
  String cardioSummary(String km, int minutes) {
    return '$km km · $minutes min';
  }

  @override
  String lastTimeBeat(String value) {
    return 'Last time: $value. Beat it!';
  }

  @override
  String get extraWeightKg => 'Extra weight (kg)';

  @override
  String get holdSeconds => 'Hold (seconds)';

  @override
  String get distanceKm => 'Distance (km)';

  @override
  String get effortHint => 'How hard was it?';

  @override
  String effortValue(int value) {
    return 'Effort: $value / 10';
  }

  @override
  String kcalBurned(int count) {
    return '$count kcal burned';
  }

  @override
  String kcalBurnedEstimate(int count) {
    return 'About $count kcal burned';
  }

  @override
  String get kcalEaten => 'kcal eaten';

  @override
  String kcalEatenValue(int count) {
    return '$count kcal eaten';
  }

  @override
  String get kcalLeft => 'kcal left';

  @override
  String get kcalOver => 'kcal over';

  @override
  String kcalTarget(int count) {
    return 'Today\'s target $count kcal';
  }

  @override
  String kcalRemainingToday(int count) {
    return '$count kcal left today';
  }

  @override
  String kcalOverToday(int count) {
    return '$count kcal over today\'s target';
  }

  @override
  String activeMinutes(int count) {
    return '$count active minutes';
  }

  @override
  String get bodyTitle => 'Activity & body';

  @override
  String get energyToday => 'Today\'s energy';

  @override
  String get energyNeedsProfile =>
      'Fill in your profile below (height and age) or set a calorie goal to get a daily target.';

  @override
  String get todayActivities => 'Today\'s activities';

  @override
  String get activitiesEmpty =>
      'Log a walk, a run, a match… every bit of movement counts.';

  @override
  String get logActivity => 'Log activity';

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String get actWalking => 'Walking';

  @override
  String get actBriskWalking => 'Brisk walking';

  @override
  String get actRunning => 'Running';

  @override
  String get actCycling => 'Cycling';

  @override
  String get actSwimming => 'Swimming';

  @override
  String get actFootball => 'Football';

  @override
  String get actBasketball => 'Basketball';

  @override
  String get actJumpRope => 'Jump rope';

  @override
  String get actHiking => 'Hiking';

  @override
  String get actYoga => 'Yoga / stretching';

  @override
  String get actStairs => 'Stairs';

  @override
  String get actHousework => 'Housework';

  @override
  String get actOther => 'Other';

  @override
  String get weightTitle => 'Weight';

  @override
  String get logWeight => 'Log weight';

  @override
  String get weightEmpty =>
      'Log your weight so calories are estimated accurately.';

  @override
  String weightNow(String kg, String change) {
    return '$kg kg ($change since your first weigh-in)';
  }

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileHint =>
      'Used only to estimate your metabolism and suggest a calorie target. It stays on your phone.';

  @override
  String bmrValue(int count) {
    return 'Your body burns about $count kcal a day at rest';
  }

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get birthYear => 'Year of birth';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get goalLose => 'Lose';

  @override
  String get goalMaintain => 'Maintain';

  @override
  String get goalGain => 'Gain';

  @override
  String get estimatesNote =>
      'Calories are estimates: good for spotting trends, not exact numbers.';

  @override
  String get scoreMove => 'Movement';

  @override
  String get activityTarget => 'Daily activity';

  @override
  String get carbs => 'Carbs';

  @override
  String get fat => 'Fat';

  @override
  String get protein => 'Protein';

  @override
  String get carbsGrams => 'Carbs (g)';

  @override
  String get fatGrams => 'Fat (g)';

  @override
  String macrosShort(int protein, int carbs, int fat) {
    return 'P $protein · C $carbs · F $fat g';
  }

  @override
  String get quickAddFood => 'Quick add';

  @override
  String get searchFood => 'Search food…';

  @override
  String get servings => 'Servings';

  @override
  String foodAdded(String name) {
    return 'Added: $name';
  }

  @override
  String get foodEstimatesNote =>
      'Approximate values for a typical serving. Adjust the servings to your plate.';

  @override
  String get goToPage => 'Go to page';

  @override
  String goToPageN(int page) {
    return 'Go to page $page';
  }

  @override
  String get diaryTitle => 'Diary';

  @override
  String get diaryWrite => 'Write';

  @override
  String get diaryEmptyTitle => 'Your private space';

  @override
  String get diaryEmptyMessage =>
      'Write about your day, your thoughts, something you learnt or are grateful for. It all stays on your phone.';

  @override
  String get diarySearch => 'Search your diary…';

  @override
  String get diaryTitleHint => 'Title (optional)';

  @override
  String get diaryBodyHint => 'Today was…';

  @override
  String get diaryLocked => 'Your diary is locked';

  @override
  String get diaryNewPin => 'Choose a 4-digit PIN';

  @override
  String get diaryConfirmPin => 'Enter it again to confirm';

  @override
  String get diaryPinHint =>
      'It can\'t be recovered if forgotten, so pick one you\'ll remember.';

  @override
  String get diaryPinSet => 'Diary locked with your PIN';

  @override
  String get diarySetPin => 'Lock with a PIN';

  @override
  String get diaryChangePin => 'Change PIN';

  @override
  String get diaryRemovePin => 'Remove lock';

  @override
  String get diaryLockNow => 'Lock now';

  @override
  String get diaryLockSuggestion =>
      'Lock your diary with a PIN so only you can read it.';

  @override
  String get diaryShareAll => 'Share all entries';

  @override
  String get diaryShare => 'Share';

  @override
  String get diaryPin => 'Pin to top';

  @override
  String wordCount(int count) {
    return '$count words';
  }

  @override
  String indexOfTotal(int index, int total) {
    return '$index of $total';
  }

  @override
  String developedBy(String name) {
    return 'Developed by $name';
  }

  @override
  String get aboutTitle => 'About Nizam';

  @override
  String get leadDeveloper => 'Lead developer';

  @override
  String get developerRole => 'Idea, design and development';

  @override
  String get aboutPromise => 'Our promise';

  @override
  String get aboutPromiseBody =>
      'Your data stays on your phone: no account, no ads, nothing sent to any server.';

  @override
  String get builtWith => 'Built with';

  @override
  String get creditQuran => 'Quran text from the Tanzil Project, unchanged';

  @override
  String get creditTranslation => 'English translation: Saheeh International';

  @override
  String get creditFonts =>
      'Amiri Quran, Cairo, Tajawal and IBM Plex Sans Arabic fonts (OFL)';

  @override
  String get creditExercises =>
      'Exercise photos and instructions from free-exercise-db (public domain)';

  @override
  String get openSourceLicences => 'Licences';

  @override
  String get madeWithCare => 'Made with care to help you become your best self';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get letsStart => 'Let\'s start';

  @override
  String get welcomeTitle => 'Welcome to Nizam 👋';

  @override
  String get welcomeBody =>
      'Your companion for a better life: prayer, study, habits, body and your whole day in one place. What should we call you?';

  @override
  String get onboardingPrayerTitle => 'Your prayer times';

  @override
  String get onboardingPrayerBody =>
      'Pick your city and prayer times and the Qibla are calculated on your phone, offline.';

  @override
  String get onboardingGoalsTitle => 'Your daily goals';

  @override
  String get onboardingGoalsBody =>
      'Pick what suits you; you can change it later in Settings. Every goal counts towards your daily score.';

  @override
  String get onboardingLookTitle => 'Make it yours';

  @override
  String get onboardingLookBody =>
      'Choose a theme, and turn on notifications for prayer times and reminders.';

  @override
  String get enableReminders => 'Turn on notifications';

  @override
  String get quickActionsTitle => 'Quick actions';

  @override
  String get quickWater => 'Glass of water';

  @override
  String waterLogged(int count) {
    return 'Logged 💧 ($count today)';
  }

  @override
  String get navHealth => 'Health';

  @override
  String get healthTitle => 'My health';

  @override
  String get healthSyncNow => 'Sync now';

  @override
  String get healthSynced => 'Health data updated';

  @override
  String get healthSyncFailed =>
      'Couldn\'t read your data. Check the permissions.';

  @override
  String get ringSteps => 'Steps';

  @override
  String get ringWater => 'Water';

  @override
  String get ringFood => 'Calories';

  @override
  String get ringMove => 'Move';

  @override
  String get connectStepsTitle => 'Connect your watch or step counter';

  @override
  String get connectStepsBody =>
      'Bring in steps, heart rate, sleep and weight from your smartwatch or the phone itself. It all stays on your phone.';

  @override
  String get connectNow => 'Connect';

  @override
  String get recommended => 'Recommended';

  @override
  String get sourceHealthConnect => 'Smartwatch & health apps (Health Connect)';

  @override
  String get sourceHealthConnectBody =>
      'Android\'s health store. Reads data from Samsung Health, Google Fit, Fitbit, Garmin, Xiaomi and more. Accurate per day, including past days.';

  @override
  String get sourceSensor => 'The phone\'s step sensor';

  @override
  String get sourceSensorBody =>
      'No other app needed. Counts while you carry the phone, and is read when you open the app.';

  @override
  String get sourceNone => 'Not connected yet';

  @override
  String get healthPrivacyNote =>
      'Read only: nothing is written or sent off your phone.';

  @override
  String get stepsConnected => 'Connected! Fetching your steps now';

  @override
  String get healthConnectMissing =>
      'Health Connect isn\'t installed. Opening its page so you can install it.';

  @override
  String get healthConnectUpdate =>
      'Health Connect needs an update. Opening its page.';

  @override
  String get healthPermissionDenied =>
      'Permission to read steps is needed to continue.';

  @override
  String get stepsTitle => 'Steps';

  @override
  String stepsOfGoal(String goal) {
    return 'of $goal steps';
  }

  @override
  String stepsStreak(int days) {
    return '🔥 $days-day goal streak';
  }

  @override
  String stepsWeekAverage(String steps) {
    return 'Week average: $steps';
  }

  @override
  String stepsBest(String steps) {
    return 'Best day: $steps';
  }

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get stepGoal => 'Daily step goal';

  @override
  String get stepsSource => 'Data source';

  @override
  String lastSynced(String time) {
    return 'Last updated: $time';
  }

  @override
  String get watchAppsHint =>
      'Have a watch? In its app (Samsung Health, Fitbit, Garmin, Xiaomi…) turn on sharing with Health Connect, and its data shows up here.';

  @override
  String get changeSource => 'Change source';

  @override
  String get openHealthConnect => 'Open Health Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get heartRate => 'Heart rate';

  @override
  String restingHeartRate(int bpm) {
    return 'Resting: $bpm bpm';
  }

  @override
  String averageHeartRate(int bpm) {
    return 'Today\'s average: $bpm bpm';
  }

  @override
  String get sectionFoodHint => 'Calories, macros and quick foods';

  @override
  String get sectionBodyHint => 'Activity, weight and today\'s energy';

  @override
  String get sectionSleepHint => 'Sleep, mood and energy';

  @override
  String get sectionStepsHint => 'Goal, last 30 days and source';

  @override
  String get moneyTitle => 'Money';

  @override
  String get moneyAddExpense => 'Add expense';

  @override
  String get moneyThisMonth => 'This month';

  @override
  String get moneyNoBudget => 'No budget set yet';

  @override
  String moneyOverBudget(Object amount) {
    return '$amount over budget';
  }

  @override
  String moneyBudgetLeft(Object amount) {
    return '$amount left of the budget';
  }

  @override
  String get moneySetBudget => 'Monthly budget';

  @override
  String get moneyBudget => 'Budget (EGP)';

  @override
  String get moneyByCategory => 'Where it went';

  @override
  String get moneyNoExpenses => 'No expenses yet this month';

  @override
  String get moneyGoals => 'Savings goals';

  @override
  String get moneyAddGoal => 'New savings goal';

  @override
  String get moneyNoGoals => 'No goals yet. Add something you\'re saving for.';

  @override
  String moneyGoalProgress(Object saved, Object target) {
    return '$saved of $target';
  }

  @override
  String get moneyGoalAdd => 'Add amount';

  @override
  String get moneyGoalName => 'Goal name';

  @override
  String get moneyGoalTarget => 'Target (EGP)';

  @override
  String get moneyDebts => 'Debts';

  @override
  String get moneyAddDebt => 'Record a debt';

  @override
  String get moneyNoDebts => 'No open debts. Nice.';

  @override
  String moneyDue(Object day) {
    return 'due $day';
  }

  @override
  String get moneySettle => 'Mark settled';

  @override
  String get moneyRecent => 'Recent expenses';

  @override
  String get moneyExpenseDeleted => 'Expense deleted';

  @override
  String get moneyAmount => 'Amount (EGP)';

  @override
  String get moneyNote => 'Note (optional)';

  @override
  String get moneyCatFood => 'Food';

  @override
  String get moneyCatTransport => 'Transport';

  @override
  String get moneyCatEducation => 'Study';

  @override
  String get moneyCatEntertainment => 'Fun';

  @override
  String get moneyCatBills => 'Bills';

  @override
  String get moneyCatClothes => 'Clothes';

  @override
  String get moneyCatHealth => 'Health';

  @override
  String get moneyCatOther => 'Other';

  @override
  String get moneyOwedToMe => 'They owe me';

  @override
  String get moneyIOwe => 'I owe them';

  @override
  String get moneyDebtPerson => 'Person\'s name';

  @override
  String get hijriTitle => 'Hijri calendar';

  @override
  String hijriNextOccasion(Object days, Object name) {
    return '$name in $days days';
  }

  @override
  String hijriOccasionToday(Object name) {
    return '$name is today';
  }

  @override
  String get hijriWhiteDayToday => 'A white day: fasting is recommended';

  @override
  String get hijriTabularNote =>
      'Dates follow the tabular civil calendar and may differ by a day from sighting-based calendars.';

  @override
  String get hijriOccasionMark => 'Occasion';

  @override
  String get hijriOccasions => 'Occasions';

  @override
  String get hijriWhiteDays => 'White days';

  @override
  String get hijriWhiteDaysHint =>
      '13-15 of every hijri month; fasting them is recommended.';

  @override
  String get hijriMonthMuharram => 'Muharram';

  @override
  String get hijriMonthSafar => 'Safar';

  @override
  String get hijriMonthRabiAwwal => 'Rabi al-Awwal';

  @override
  String get hijriMonthRabiThani => 'Rabi al-Thani';

  @override
  String get hijriMonthJumadaAwwal => 'Jumada al-Awwal';

  @override
  String get hijriMonthJumadaThani => 'Jumada al-Thani';

  @override
  String get hijriMonthRajab => 'Rajab';

  @override
  String get hijriMonthShaban => 'Sha\'ban';

  @override
  String get hijriMonthRamadan => 'Ramadan';

  @override
  String get hijriMonthShawwal => 'Shawwal';

  @override
  String get hijriMonthDhulQidah => 'Dhul-Qi\'dah';

  @override
  String get hijriMonthDhulHijjah => 'Dhul-Hijjah';

  @override
  String get hijriOccasionNewYear => 'Islamic new year';

  @override
  String get hijriOccasionAshura => 'Ashura';

  @override
  String get hijriOccasionMawlid => 'Al-Mawlid al-Nabawi';

  @override
  String get hijriOccasionIsraMiraj => 'Isra and Mi\'raj';

  @override
  String get hijriOccasionMidShaban => 'Mid-Sha\'ban night';

  @override
  String get hijriOccasionRamadan => 'Ramadan begins';

  @override
  String get hijriOccasionLaylatAlQadr => 'Laylat al-Qadr';

  @override
  String get hijriOccasionEidFitr => 'Eid al-Fitr';

  @override
  String get hijriOccasionArafah => 'Day of Arafah';

  @override
  String get hijriOccasionEidAdha => 'Eid al-Adha';

  @override
  String get fastingReminders => 'Fasting reminders';

  @override
  String get fastingMonThu => 'Mondays and Thursdays';

  @override
  String get fastingWhiteDays => 'White days';

  @override
  String get fastingMonThuTitle => 'Fasting day';

  @override
  String get fastingMonThuBody =>
      'Fasting today is recommended (Monday / Thursday sunnah)';

  @override
  String get fastingWhiteTitle => 'A white day';

  @override
  String get fastingWhiteBody =>
      'One of the three white days - a good day to fast';

  @override
  String get tasbeehTitle => 'Tasbeeh';

  @override
  String get tasbeehReset => 'Reset the round';

  @override
  String get tasbeehOpenEnded => 'Open';

  @override
  String tasbeehOf(Object target) {
    return 'of $target';
  }

  @override
  String get tasbeehRoundDone => 'Round done!';

  @override
  String tasbeehTotal(Object count) {
    return '$count in total';
  }

  @override
  String get flashcardsTitle => 'Flashcards';

  @override
  String get flashcardsAdd => 'New card';

  @override
  String get flashcardsManage => 'All cards';

  @override
  String get flashcardsReview => 'Review';

  @override
  String get flashcardsEmpty => 'No cards yet';

  @override
  String get flashcardsEmptyHint =>
      'Add a question and its answer, and review a little every day.';

  @override
  String get flashcardsTapToReveal => 'Tap to see the answer';

  @override
  String get flashcardsKnown => 'Knew it';

  @override
  String get flashcardsForgot => 'Forgot';

  @override
  String flashcardsRemaining(Object remaining, Object reviewed) {
    return '$remaining due · $reviewed done';
  }

  @override
  String get flashcardsLearnt => 'Learnt';

  @override
  String flashcardsStage(Object stage) {
    return 'Stage $stage';
  }

  @override
  String get flashcardsNoneDue => 'Nothing due today';

  @override
  String flashcardsDueCount(Object count) {
    return '$count due today';
  }

  @override
  String get flashcardsQuestion => 'Question';

  @override
  String get flashcardsAnswer => 'Answer';

  @override
  String get flashcardsSubject => 'Subject (optional)';

  @override
  String get flashcardsNoSubject => 'No subject';

  @override
  String get timetableTitle => 'Weekly timetable';

  @override
  String get timetableAdd => 'New class';

  @override
  String get timetableEdit => 'Edit class';

  @override
  String get timetableEmpty => 'No classes yet';

  @override
  String get timetableEmptyHint =>
      'Add your lectures and sections, and we will remind you before each one.';

  @override
  String timetableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
      zero: 'No classes yet',
    );
    return '$_temp0';
  }

  @override
  String get timetableEntryTitle => 'Class name';

  @override
  String get timetableEntryTitleHint => 'e.g. Maths lecture';

  @override
  String get timetableLocation => 'Location (optional)';

  @override
  String get timetableDay => 'Day';

  @override
  String get timetableStart => 'From';

  @override
  String get timetableEnd => 'To';

  @override
  String get timetableReminder => 'Reminder';

  @override
  String get timetableReminderNone => 'No reminder';

  @override
  String timetableReminderBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String timetableReminderTitle(String title) {
    return '$title is coming up';
  }

  @override
  String timetableReminderBody(int minutes) {
    return 'Starts in $minutes minutes';
  }

  @override
  String get notesTitle => 'Notes bank';

  @override
  String get notesAdd => 'New note';

  @override
  String get notesEdit => 'Edit note';

  @override
  String get notesEmpty => 'No notes yet';

  @override
  String get notesNoResults => 'No results for this search';

  @override
  String get notesEmptyHint =>
      'Write a summary of each lesson, and find it in seconds when revising.';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes yet',
    );
    return '$_temp0';
  }

  @override
  String get notesSearchHint => 'Search notes…';

  @override
  String get notesNoteTitle => 'Title';

  @override
  String get notesNoteTitleHint => 'e.g. Differentiation rules';

  @override
  String get notesBody => 'Note';

  @override
  String examReminderTitle(String title) {
    return 'Exam coming up: $title';
  }

  @override
  String examReminderBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left, plan your revision',
      one: '1 day left, review your summaries today',
    );
    return '$_temp0';
  }

  @override
  String get measurementsTitle => 'Measurements';

  @override
  String get logMeasurements => 'Log measurements';

  @override
  String get measurementsEmpty =>
      'No measurements yet. Log them every couple of weeks and watch the change.';

  @override
  String get measurementsWaist => 'Waist';

  @override
  String get measurementsChest => 'Chest';

  @override
  String get measurementsHips => 'Hips';

  @override
  String get measurementsArm => 'Arm';

  @override
  String measurementsValue(String label, String cm) {
    return '$label: $cm cm';
  }

  @override
  String get waterReminders => 'Water reminders';

  @override
  String get waterRemindersHint =>
      'Nudges you to drink through the day until you hit your target';

  @override
  String get fajrBedtimeReminder => 'Bedtime before Fajr';

  @override
  String get fajrBedtimeReminderHint =>
      'Works out your bedtime so you wake up for Fajr (8 hours of sleep)';

  @override
  String get waterReminderTitle => 'Drink water 💧';

  @override
  String waterReminderBody(int remaining) {
    return '$remaining glasses left to hit today\'s target';
  }

  @override
  String get bedtimeReminderTitle => 'Bedtime 🌙';

  @override
  String get bedtimeReminderBody => 'Sleep now to wake up for Fajr refreshed';

  @override
  String get gymPlanTitle => 'This week\'s plan';

  @override
  String gymPlanFromLastWeek(int count) {
    return 'Last week: $count days';
  }

  @override
  String get gymPlanDone => 'This week\'s plan is done, well done 👏';

  @override
  String get gymPlanFullBody => 'Full body';

  @override
  String get gymPlanPush => 'Push';

  @override
  String get gymPlanPull => 'Pull';

  @override
  String get gymPlanLegs => 'Legs';

  @override
  String get gymPlanUpper => 'Upper';

  @override
  String get gymPlanLower => 'Lower';

  @override
  String get lifeTitle => 'Life';

  @override
  String get booksTitle => 'Books';

  @override
  String get booksAdd => 'New book';

  @override
  String get booksEdit => 'Edit book';

  @override
  String get booksEmpty => 'No books on your list yet';

  @override
  String get booksEmptyHint =>
      'Add what you\'re reading or plan to read, and track your progress.';

  @override
  String booksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
      zero: 'No books',
    );
    return '$_temp0';
  }

  @override
  String booksReading(int reading, int total) {
    return 'Reading $reading · $total total';
  }

  @override
  String get bookTitle => 'Book title';

  @override
  String get bookAuthor => 'Author (optional)';

  @override
  String get bookStatusWant => 'Want to read';

  @override
  String get bookStatusReading => 'Reading';

  @override
  String get bookStatusDone => 'Done';

  @override
  String get bookTotalPages => 'Total pages';

  @override
  String get bookCurrentPage => 'Current page';

  @override
  String bookProgress(int current, int total) {
    return '$current of $total pages';
  }

  @override
  String get ideasTitle => 'Ideas inbox';

  @override
  String get ideasHint => 'Write the idea before it flies away…';

  @override
  String get ideasEmpty => 'No ideas yet';

  @override
  String get ideasEmptyHint =>
      'Capture any thought here and come back to it later.';

  @override
  String ideasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas',
      one: '1 idea',
      zero: 'No ideas yet',
    );
    return '$_temp0';
  }

  @override
  String get mealPlannerTitle => 'Weekly meals';

  @override
  String get mealPlannerHint => 'Plan your meals and groceries';

  @override
  String get mealEmpty => 'Not planned yet';

  @override
  String get groceryTitle => 'Grocery list';

  @override
  String get groceryHint => 'Add something to buy…';

  @override
  String get groceryEmpty => 'The list is empty';

  @override
  String get groceryClearDone => 'Clear bought items';

  @override
  String groceriesLeft(int count) {
    return '$count left on the grocery list';
  }

  @override
  String get yearlyGoalsTitle => 'Yearly goals';

  @override
  String get yearlyGoalAdd => 'New goal';

  @override
  String get yearlyGoalEdit => 'Edit goal';

  @override
  String get yearlyGoalsEmpty => 'No goals for this year yet';

  @override
  String get yearlyGoalsEmptyHint =>
      'Set one big goal for the year, and we split it into months and weeks.';

  @override
  String yearlyGoalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals',
      one: '1 goal',
      zero: 'No goals yet',
    );
    return '$_temp0';
  }

  @override
  String get yearlyGoalTitle => 'Goal';

  @override
  String get yearlyGoalTitleHint => 'e.g. Read 12 books';

  @override
  String get yearlyGoalUnit => 'Unit';

  @override
  String get yearlyGoalUnitHint => 'books, hours, kg…';

  @override
  String get yearlyGoalTarget => 'Total target';

  @override
  String get yearlyGoalCurrent => 'Reached';

  @override
  String yearlyGoalOnTrack(int monthly, int weekly, String unit) {
    return 'On track 👏 Target: $monthly $unit/month · $weekly/week';
  }

  @override
  String yearlyGoalBehind(int expected, int monthly, int weekly, String unit) {
    return 'You should be at $expected $unit by now. Target: $monthly $unit/month · $weekly/week';
  }

  @override
  String get taskTopMarker => 'Top pick';

  @override
  String get taskMakeTop => 'One of today\'s top 3';

  @override
  String get taskRemoveTop => 'Remove from top picks';

  @override
  String get taskNotToday => 'Not today';

  @override
  String get taskBackToday => 'Back on today\'s list';

  @override
  String get taskTopFull => 'The top 3 is full, remove one first';

  @override
  String get taskTopToday => 'Today\'s top 3';

  @override
  String tasksNotToday(int count) {
    return 'Not today ($count) — tap to bring back';
  }

  @override
  String get reportShareImage => 'Share report as image';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get appLockTitle => 'App lock';

  @override
  String get appLockOn => 'On — PIN required to open';

  @override
  String get appLockOff => 'Off';

  @override
  String get appLocked => 'Nizam is locked';

  @override
  String get appLockEnterCurrent => 'Enter your current PIN';

  @override
  String get appLockNewPin => 'Choose a new PIN';

  @override
  String get appLockConfirmPin => 'Enter it again to confirm';

  @override
  String get appLockPinHint => '4 digits';

  @override
  String get appLockChange => 'Change PIN';

  @override
  String get appLockRemove => 'Remove lock';

  @override
  String get appLockRemoved => 'App lock removed';

  @override
  String get appLockSet => 'App lock is on';

  @override
  String get challengeShare => 'Share challenge';

  @override
  String get challengeCompare => 'Compare with a friend';

  @override
  String get challengeCodeTitle => 'Your challenge code';

  @override
  String get challengeCodeHint => 'Send it to a friend and enter theirs here';

  @override
  String challengeShareText(String challenge, String code) {
    return 'This week\'s Nizam challenge: $challenge. Code: $code';
  }

  @override
  String get challengeEnterCode => 'Enter your friend\'s code';

  @override
  String get challengeCodeInvalid =>
      'That code doesn\'t check out, verify the digits';

  @override
  String get challengeOtherWeek =>
      'That code is for a different week; compare within the same week';

  @override
  String get challengeOtherKind =>
      'You\'re each doing a different challenge, but here are the numbers';

  @override
  String get challengeYou => 'You';

  @override
  String get challengeFriend => 'Your friend';

  @override
  String get challengeAhead => 'You\'re ahead 🎉';

  @override
  String get challengeBehind => 'Your friend is ahead';

  @override
  String get challengeTied => 'It\'s a tie';

  @override
  String get challengeDone2 => 'OK';

  @override
  String get screenTimeTitle => 'Screen time';

  @override
  String get screenTimeGrantHint =>
      'To show screen time, turn on usage access for Nizam in the phone settings';

  @override
  String get screenTimeGrant => 'Turn on';

  @override
  String screenTimeToday(String duration) {
    return 'Today: $duration';
  }

  @override
  String screenTimeDuration(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get kahfReminderTitle => 'Friday: Surat Al-Kahf';

  @override
  String get kahfReminderBody => 'Read Al-Kahf today, it lights your week';

  @override
  String get kahfReminderSwitch => 'Friday Al-Kahf reminder';

  @override
  String get quietHoursTitle => 'Quiet hours';

  @override
  String get quietHoursSubtitle =>
      'Reminders in this window arrive silently. Prayer alerts still sound.';

  @override
  String get quietHoursFrom => 'From';

  @override
  String get quietHoursTo => 'To';

  @override
  String get dayOffToday => 'Day off today (freeze streaks)';

  @override
  String get dayOffClear => 'Cancel today\'s day off';

  @override
  String get dayOffSet =>
      'Day off set. Your habit streaks will not break today.';

  @override
  String get dayOffCleared => 'Day off cancelled.';

  @override
  String get dayOffLimit => 'You can freeze 2 days in any 7.';

  @override
  String get appLockBiometricReason => 'Unlock Nizam';

  @override
  String get appLockUseBiometric => 'Use fingerprint';

  @override
  String get appLockBiometricOn => 'Unlock with fingerprint or face';

  @override
  String get appLockBiometricOff => 'Turn off fingerprint unlock';

  @override
  String get appLockBiometricUnavailable =>
      'No fingerprint or face is set up on this phone.';

  @override
  String get appLockBiometricEnabled =>
      'Fingerprint unlock is on. The PIN still works.';

  @override
  String get appLockBiometricDisabled => 'Fingerprint unlock is off.';

  @override
  String get diaryTemplateQuickTitle => 'Quick questions';

  @override
  String get diaryQuickQ1 => 'How was my day in one sentence?';

  @override
  String get diaryQuickQ2 => 'What went well, and what didn\'t?';

  @override
  String get diaryQuickQ3 => 'What is one thing I will do better tomorrow?';

  @override
  String get diaryTemplateGratitudeTitle => 'Gratitude';

  @override
  String get diaryGratitude1 => '1. I am grateful for...';

  @override
  String get diaryGratitude2 => '2. I am grateful for...';

  @override
  String get diaryGratitude3 => '3. I am grateful for...';

  @override
  String get weeklyReviewTitle => 'Weekly review';

  @override
  String get weeklyReviewSummary => 'Your last 7 days';

  @override
  String get weeklyReviewScore => 'Avg life score';

  @override
  String get weeklyReviewHabits => 'Habit check-ins this week';

  @override
  String get weeklyReviewMood => 'Avg mood';

  @override
  String weeklyReviewUp(int points) {
    return 'Up $points points on the week before';
  }

  @override
  String weeklyReviewDown(int points) {
    return 'Down $points points on the week before';
  }

  @override
  String weeklyReviewBestDay(String day, int score) {
    return 'Best day: $day ($score)';
  }

  @override
  String weeklyReviewActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
      zero: 'No active days',
    );
    return '$_temp0';
  }

  @override
  String weeklyReviewSince(String date) {
    return 'Week since $date';
  }

  @override
  String moodYearTitle(int year) {
    return 'Mood in $year';
  }

  @override
  String get moodLow => 'Low';

  @override
  String get moodHigh => 'High';

  @override
  String get bestStudyTimeTitle => 'Your best study time';

  @override
  String get bestStudyTimeEmpty =>
      'Log a few more study sessions and I will tell you when you focus best.';

  @override
  String bestStudyTimeBody(String from, String to, int percent) {
    return 'You study most between $from and $to ($percent% of your time). Try to put your hardest subject there.';
  }

  @override
  String get exportCsv => 'Export as CSV';

  @override
  String get exportCsvHint =>
      'One spreadsheet file per kind of data (open in Excel or Sheets)';

  @override
  String get exportPdf => 'PDF report';

  @override
  String get exportPdfHint => 'A one-page summary of your last 30 days';

  @override
  String get exportNothing => 'There is no data to export yet.';

  @override
  String get pdfTitle => 'Nizam: my last 30 days';

  @override
  String get pdfPrayers => 'Prayers prayed';

  @override
  String get pdfQuran => 'Quran pages';

  @override
  String get pdfStudy => 'Study minutes';

  @override
  String get pdfWorkouts => 'Workouts';

  @override
  String get pdfHabits => 'Habit check-ins';

  @override
  String get pdfTasks => 'Tasks done';

  @override
  String get pdfSleep => 'Average sleep (hours)';

  @override
  String get pdfMood => 'Average mood (1 to 5)';

  @override
  String get pdfWater => 'Glasses of water';

  @override
  String get thirtyDayTitle => '30-day challenges';

  @override
  String get thirtyDayNew => 'New challenge';

  @override
  String get thirtyDayEmptyTitle => 'Pick a 30-day challenge';

  @override
  String get thirtyDayEmptyMessage =>
      'One tick a day for 30 days. Badges at 7, 14, 21 and 30.';

  @override
  String get thirtyDayDone => 'Done! You finished all 30 days.';

  @override
  String thirtyDayProgress(int done, int streak) {
    return '$done of 30 days, streak $streak';
  }

  @override
  String get thirtyDayTickToday => 'I did it today';

  @override
  String get thirtyDayTickedToday => 'Done today';

  @override
  String get goalBreakDown => 'Break into tasks';

  @override
  String goalBreakDownDone(int count) {
    return 'Added a task with $count monthly steps';
  }

  @override
  String goalStepTitle(int month, int total, String unit) {
    return 'Month $month: reach $total $unit';
  }

  @override
  String get searchHint => 'Search tasks, ideas, books, goals';

  @override
  String get searchNoResults => 'Nothing found';

  @override
  String get searchTitle => 'Search';

  @override
  String get quickAddNotifTitle => 'Quick add task';

  @override
  String get quickAddNotifSubtitle =>
      'Add a task from a persistent notification';

  @override
  String get quickAddNotifHint => 'Task title';

  @override
  String get quickAddNotifButton => 'Add task';

  @override
  String get ramadanTitle => 'Ramadan mode';

  @override
  String get ramadanFasted => 'Fasted';

  @override
  String get ramadanTaraweeh => 'Taraweeh';

  @override
  String ramadanDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String ramadanDayOf(int day) {
    return 'Today is day $day of Ramadan';
  }

  @override
  String ramadanStartsIn(int days) {
    return 'Ramadan starts in $days days';
  }

  @override
  String ramadanSummary(int fasted, int taraweeh) {
    return '$fasted days fasted, $taraweeh taraweeh nights';
  }

  @override
  String get zakatTitle => 'Zakat calculator';

  @override
  String get zakatIntro =>
      'Enter what you have held for a full lunar year. The gold price is per gram today.';

  @override
  String get zakatCash => 'Cash and savings';

  @override
  String get zakatGoldGrams => 'Gold (grams)';

  @override
  String get zakatGoldPrice => 'Gold price per gram';

  @override
  String get zakatOther => 'Other assets (trade goods, investments)';

  @override
  String get zakatDebts => 'Debts you owe now';

  @override
  String get zakatNeedPrice => 'Enter the gold price per gram to see the nisab';

  @override
  String zakatDue(String amount) {
    return 'Zakat due: $amount';
  }

  @override
  String zakatBelowNisab(String nisab) {
    return 'Below the nisab ($nisab). No zakat due.';
  }

  @override
  String get zakatNote =>
      'Nisab is 85 g of gold and the rate is 2.5%. This is an estimate; ask a scholar for special cases.';

  @override
  String get windDownTitle => 'Wind-down routine';

  @override
  String get windDownSubtitle => 'A nightly reminder to start winding down';

  @override
  String get windDownOpen => 'Reminder time';

  @override
  String get windDownChecklist => 'Open tonight\'s checklist';

  @override
  String get windDownIntro => 'A few small steps so you fall asleep easier.';

  @override
  String get windDownScreens => 'Put screens away';

  @override
  String get windDownLights => 'Dim the lights';

  @override
  String get windDownWudu => 'Make wudu';

  @override
  String get windDownAdhkar => 'Read the sleep adhkar';

  @override
  String get windDownAlarm => 'Set tomorrow\'s alarm';

  @override
  String get windDownReminderTitle => 'Time to wind down';

  @override
  String get windDownReminderBody =>
      'Put the screen away and start your bedtime routine.';

  @override
  String get widgetNoTasks => 'No tasks for today';

  @override
  String get voiceNoteRecord => 'Record voice note';

  @override
  String get voiceNoteStop => 'Stop';

  @override
  String get voiceNoteFailed =>
      'Could not record. Check the microphone permission.';

  @override
  String voiceNotesCount(int count) {
    return '$count voice notes';
  }

  @override
  String voiceNoteLabel(int n) {
    return 'Voice note $n';
  }

  @override
  String get moneyThisWeek => 'This week';

  @override
  String get moneySetWeeklyBudget => 'Weekly budget';

  @override
  String get moneyDisabled =>
      'The money section is off. Turn it on in Finance settings.';

  @override
  String get sectionsTitle => 'Sections';

  @override
  String get sectionsSubtitle => 'Choose which sections the app shows';

  @override
  String get sectionsHint =>
      'Turn off any section you do not need. Your data is kept and comes back when you turn it on.';

  @override
  String get financeSettingsTitle => 'Finance settings';

  @override
  String get financeSettingsSubtitle =>
      'Weekly or monthly budget, limits, and what shows';

  @override
  String get financeEnable => 'Money section';

  @override
  String get financeEnableHint =>
      'Turn it off if you do not want to track money';

  @override
  String get financeBudgetMode => 'Budget mode';

  @override
  String get financeModeMonthly => 'Monthly';

  @override
  String get financeModeWeekly => 'Weekly';

  @override
  String get financeModeNone => 'None';

  @override
  String get financeNoBudgetHint =>
      'With no budget there is no budget card or progress bar.';

  @override
  String get financeWeekStart => 'Week starts on';

  @override
  String get financeCategoryLimits => 'Limit per category (optional)';

  @override
  String get financeNoLimit => 'No limit';

  @override
  String get financeDisplay => 'What shows';

  @override
  String get financeShowBudget => 'Budget card';

  @override
  String get financeShowChart => 'Spending by category';

  @override
  String get financeShowGoals => 'Savings goals';

  @override
  String get financeShowDebts => 'Debts';

  @override
  String get financeShowRecent => 'Recent expenses';

  @override
  String get recoveryTitle => 'Recovery';

  @override
  String get recoveryUrgeNow => 'I have an urge right now';

  @override
  String get recoveryStreakLabel => 'Current streak';

  @override
  String get recoveryBestStreak => 'Best streak';

  @override
  String recoveryDaysCount(int days) {
    return '$days days';
  }

  @override
  String get recoveryThisWeek => 'This week';

  @override
  String recoveryUrgesCount(int count) {
    return '$count urges';
  }

  @override
  String recoverySlipsCount(int count) {
    return '$count slips';
  }

  @override
  String get recoveryResistedShare => 'Got through it';

  @override
  String get recoveryPatterns => 'Your patterns';

  @override
  String recoveryRiskyHour(String hour) {
    return 'Riskiest hour: $hour';
  }

  @override
  String get recoveryTopTriggers => 'What comes before it';

  @override
  String get recoveryNotEnoughData =>
      'Log a few more before the patterns mean anything';

  @override
  String get recoveryPlan => 'Your plan';

  @override
  String get recoveryReasons => 'Why you stopped';

  @override
  String get recoveryAddReason => 'Add a reason';

  @override
  String get recoveryReasonsHint =>
      'Write it in your own words. It shows up at the hard moment.';

  @override
  String get recoveryActions => 'Replacements under a minute';

  @override
  String get recoveryAddAction => 'Add an action';

  @override
  String get recoveryActionsHint =>
      'Anything you can start in under a minute that breaks the moment.';

  @override
  String recoveryHelpedTimes(int count) {
    return 'Helped $count times';
  }

  @override
  String get recoveryFriction => 'Make it harder to reach';

  @override
  String get recoveryFrictionHint =>
      'One-time steps that put distance between you and it.';

  @override
  String recoveryFrictionProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get recoveryHistory => 'History';

  @override
  String get recoveryHistoryEmpty => 'Nothing logged yet';

  @override
  String get recoveryUrgeTitle => 'An urge';

  @override
  String get recoveryTriggerQuestion => 'What is going on?';

  @override
  String get recoveryTriggerSkip => 'Not now';

  @override
  String get recoveryBreatheTitle => 'Take 90 seconds';

  @override
  String get recoveryBreatheHint =>
      'In for 4, hold 4, out for 6. The timer runs by itself.';

  @override
  String get recoveryBreatheDone => 'Done';

  @override
  String get recoveryPickAction => 'Do one of these now';

  @override
  String get recoveryActionDone => 'Did it';

  @override
  String get recoveryHowIsIt => 'Is it gone?';

  @override
  String get recoveryPassed => 'Passed';

  @override
  String get recoveryStillThere => 'Still there';

  @override
  String get recoverySlipped => 'I slipped';

  @override
  String get recoveryLogSlip => 'Log a slip';

  @override
  String get recoverySlipLogged => 'Logged. Tomorrow is a new day.';

  @override
  String get recoveryUrgeLogged => 'Logged';

  @override
  String get recoveryEmergency => 'If it is strong';

  @override
  String get recoveryRememberThis => 'Remember this';

  @override
  String get recoveryNoReasonYet =>
      'No reason written yet. Add one in the section.';

  @override
  String get recoveryNightReminder => 'Risky-hour reminder';

  @override
  String get recoveryNightReminderHint =>
      'A daily nudge at the hour your own log says is riskiest.';

  @override
  String get recoveryDisabled =>
      'The recovery section is switched off in settings';

  @override
  String get recoveryPrivacyHint =>
      'Everything here stays on the phone. If you want, lock the app with a fingerprint or PIN in settings.';

  @override
  String get recoveryOpenPrivacy => 'Open settings';

  @override
  String get recoveryToday => 'Today';

  @override
  String get recoveryDelete => 'Delete';

  @override
  String get recoveryIntensityQuestion => 'How strong?';

  @override
  String get recoveryIntensityLight => 'Light';

  @override
  String get recoveryIntensityMedium => 'Medium';

  @override
  String get recoveryIntensityStrong => 'Strong';

  @override
  String get recoveryNoteHint => 'Note (optional)';

  @override
  String get recoverySave => 'Save';

  @override
  String get recoveryCancel => 'Cancel';

  @override
  String get recoveryStartFresh => 'Start fresh';

  @override
  String get recoveryStreakRestart =>
      'The streak starts again from here. No lectures.';

  @override
  String get recoveryHoursTitle => 'Urges across the day';

  @override
  String get recoveryNoLogsYet =>
      'Nothing logged yet. Patterns show up here once you do.';

  @override
  String recoveryLoggedAt(String when) {
    return '$when';
  }

  @override
  String get recoveryAddOwn => 'Add your own';

  @override
  String get recoveryTriggerAlone => 'Alone';

  @override
  String get recoveryTriggerBored => 'Bored';

  @override
  String get recoveryTriggerStressed => 'Stressed';

  @override
  String get recoveryTriggerLateNight => 'Late at night';

  @override
  String get recoveryTriggerPhoneInBed => 'Phone in bed';

  @override
  String get recoveryTriggerImages => 'Images or videos';

  @override
  String get recoveryTriggerSocialMedia => 'Social media';

  @override
  String get recoveryTriggerTired => 'Tired';

  @override
  String get recoveryTriggerOther => 'Something else';

  @override
  String get recoveryActionWater => 'A glass of cold water';

  @override
  String get recoveryActionLeave => 'Leave the phone and go to another room';

  @override
  String get recoveryActionPushups => '10 push-ups';

  @override
  String get recoveryActionWudu => 'Wudu and two rak\'ah';

  @override
  String get recoveryActionWalk => 'Walk outside for 5 minutes';

  @override
  String get recoveryActionShower => 'A cold shower';

  @override
  String get recoveryActionWrite => 'Write what you feel in the diary';

  @override
  String get recoveryActionCall => 'Call a friend';

  @override
  String get recoveryStepAppTimers =>
      'Set app timers on social apps from the phone settings';

  @override
  String get recoveryStepBlockSites =>
      'Turn on a family filter (Cloudflare Family or NextDNS) on the phone and Wi-Fi';

  @override
  String get recoveryStepGrayscale => 'Turn on grayscale, it kills the pull';

  @override
  String get recoveryStepPhoneOut =>
      'Keep the phone out of the bedroom and use an alarm clock';

  @override
  String get recoveryStepSafeSearch => 'Lock SafeSearch in Google and YouTube';

  @override
  String get recoveryStepCleanFeed =>
      'Mute or remove the accounts and groups that open the door';

  @override
  String get recoveryStepTellSomeone =>
      'Tell someone you trust that you are trying, and agree they check on you';

  @override
  String get reminderHealthTitle => 'Reminders not set';

  @override
  String reminderHealthLine(String channel) {
    return 'The «$channel» reminder could not be set on the phone';
  }

  @override
  String get reminderHealthHint =>
      'Check that notifications are allowed in the phone\'s settings, then try again.';

  @override
  String get reminderHealthRetry => 'Try again';
}
