import 'package:drift/drift.dart';

import '../../features/adhkar/domain/dhikr.dart';
import '../../features/habits/domain/habit.dart';
import '../../features/health/domain/activity.dart';
import '../../features/health/domain/health.dart';
import '../../features/money/domain/money.dart';
import '../../features/prayer/domain/prayer.dart';
import '../../features/recovery/domain/recovery.dart';
import '../../features/tasks/domain/task.dart';

/// Columns every synced table shares.
///
/// The app is offline-first: rows are written locally and pushed to the
/// server later. These columns are what makes that possible:
///
/// * [id] – a client-generated id, so rows can be created with no network.
/// * [updatedAt] – used for last-write-wins conflict resolution.
/// * [deletedAt] – a "tombstone". Rows are never physically deleted while
///   they still need to tell the server about the deletion.
/// * [isDirty] – true while the row has local changes not yet pushed.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();
}

@DataClassName('TaskRow')
@TableIndex(name: 'tasks_due_at', columns: {#dueAt})
class Tasks extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get dueAt => dateTime().nullable()();
  BoolColumn get hasDueTime => boolean().withDefault(const Constant(false))();
  TextColumn get priority => textEnum<TaskPriority>()();
  TextColumn get category => textEnum<TaskCategory>()();
  BoolColumn get isUrgent => boolean().withDefault(const Constant(false))();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  TextColumn get recurrence => textEnum<RecurrenceType>()();

  /// Bitmask of weekdays, see `weekdaysToMask`.
  IntColumn get recurrenceWeekdays =>
      integer().withDefault(const Constant(0))();
  IntColumn get reminderMinutesBefore => integer().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// `yyyy-MM-dd` of the day this task is one of the top three; null when it
  /// is not. Daily by design: tomorrow starts with a clean slate.
  TextColumn get topOnDay => text().nullable()();

  /// `yyyy-MM-dd` of the day this task was marked "not today". It stays off
  /// today's list for that day only.
  TextColumn get deferredOnDay => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SubtaskRow')
@TableIndex(name: 'subtasks_task_id', columns: {#taskId})
class Subtasks extends Table with SyncColumns {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get title => text()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabitRow')
class Habits extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();
  TextColumn get kind => textEnum<HabitKind>()();
  TextColumn get frequency => textEnum<HabitFrequency>()();

  /// Bitmask of weekdays, see `weekdaysToMask`.
  IntColumn get weekdays => integer().withDefault(const Constant(0))();
  IntColumn get timesPerWeek => integer().withDefault(const Constant(3))();

  /// Minutes after midnight, or null for no reminder.
  IntColumn get reminderMinutes => integer().nullable()();

  /// `yyyy-MM-dd`.
  TextColumn get startDay => text()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per habit per day on which it was logged.
///
/// The id is deterministic (`<habitId>_<day>`), so the same tick made on two
/// devices merges into a single row when syncing.
@DataClassName('HabitLogRow')
@TableIndex(name: 'habit_logs_habit_day', columns: {#habitId, #day})
class HabitLogs extends Table with SyncColumns {
  TextColumn get habitId => text().references(Habits, #id)();

  /// `yyyy-MM-dd`.
  TextColumn get day => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per prayer per day that the user logged.
///
/// Like habit logs, the id is deterministic (`<prayer>_<day>`), so logging
/// the same prayer on two devices merges into a single row when syncing.
@DataClassName('PrayerLogRow')
@TableIndex(name: 'prayer_logs_day', columns: {#day})
class PrayerLogs extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get prayer => textEnum<Prayer>()();
  TextColumn get status => textEnum<PrayerStatus>()();
  BoolColumn get inCongregation =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per adhkar collection finished on a day (id `<category>_<day>`).
@DataClassName('AdhkarLogRow')
@TableIndex(name: 'adhkar_logs_day', columns: {#day})
class AdhkarLogs extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get category => textEnum<AdhkarCategory>()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A stretch of the Quran read in one sitting, as mushaf pages (1–604).
@DataClassName('QuranReadingRow')
@TableIndex(name: 'quran_readings_day', columns: {#day})
class QuranReadings extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();

  /// First and last page read, inclusive.
  IntColumn get fromPage => integer()();
  IntColumn get toPage => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 3 (phases 3 and 4) ────────────────────────────────────────────

@DataClassName('SubjectRow')
class Subjects extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get colorValue => integer()();
  IntColumn get weeklyGoalMinutes => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudySessionRow')
@TableIndex(name: 'study_sessions_day', columns: {#day})
class StudySessions extends Table with SyncColumns {
  TextColumn get subjectId => text().references(Subjects, #id)();

  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get minutes => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExamRow')
class Exams extends Table with SyncColumns {
  TextColumn get title => text()();

  /// `yyyy-MM-dd`.
  TextColumn get date => text()();
  TextColumn get subjectId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutRow')
@TableIndex(name: 'workouts_day', columns: {#day})
class Workouts extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get name => text()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  // Version 5.
  IntColumn get effort => integer().nullable()();
  IntColumn get calories => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutSetRow')
@TableIndex(name: 'workout_sets_workout', columns: {#workoutId})
class WorkoutSets extends Table with SyncColumns {
  TextColumn get workoutId => text().references(Workouts, #id)();
  TextColumn get exercise => text()();
  IntColumn get reps => integer()();
  RealColumn get weightKg => real().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  // Version 5.
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();
  RealColumn get distanceKm => real().withDefault(const Constant(0))();
  TextColumn get exerciseId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MealRow')
@TableIndex(name: 'meals_day', columns: {#day})
class Meals extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get name => text()();
  TextColumn get mealType => textEnum<MealType>()();
  IntColumn get calories => integer().withDefault(const Constant(0))();
  IntColumn get proteinGrams => integer().withDefault(const Constant(0))();

  // Version 5.
  IntColumn get carbsGrams => integer().withDefault(const Constant(0))();
  IntColumn get fatGrams => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row per day (id = `yyyy-MM-dd`): water, sleep, mood and energy.
@DataClassName('DayLogRow')
class DayLogs extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  IntColumn get waterGlasses => integer().withDefault(const Constant(0))();
  IntColumn get bedtimeMinutes => integer().nullable()();
  IntColumn get wakeMinutes => integer().nullable()();
  IntColumn get sleepQuality => integer().nullable()();
  IntColumn get mood => integer().nullable()();
  IntColumn get energy => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 4: spaced revision ─────────────────────────────────────────────

/// A topic to revise at growing intervals (1, 3, 7, 21, 60 days).
@DataClassName('RevisionTopicRow')
@TableIndex(name: 'revision_topics_next', columns: {#nextReview})
class RevisionTopics extends Table with SyncColumns {
  TextColumn get subjectId => text().nullable()();
  TextColumn get title => text()();

  /// `yyyy-MM-dd` the topic was first studied.
  TextColumn get studiedOn => text()();

  /// How many reviews are done (index into the interval list).
  IntColumn get stage => integer().withDefault(const Constant(0))();

  /// `yyyy-MM-dd` of the next review; null once fully learnt.
  TextColumn get nextReview => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 5: activities and body weight ────────────────────────────────────

/// Walking, running, football… anything that is not a gym workout.
@DataClassName('ActivityRow')
@TableIndex(name: 'activities_day', columns: {#day})
class Activities extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get type => textEnum<ActivityType>()();
  IntColumn get minutes => integer()();
  RealColumn get distanceKm => real().withDefault(const Constant(0))();
  IntColumn get calories => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One weigh-in per day (id = `yyyy-MM-dd`).
@DataClassName('WeightLogRow')
class WeightLogs extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  RealColumn get weightKg => real()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A diary entry. The diary can be locked with a PIN (see `DiaryLock`).
@DataClassName('DiaryEntryRow')
@TableIndex(name: 'diary_entries_day', columns: {#day})
class DiaryEntries extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text()();

  /// 1–5, or null.
  IntColumn get mood => integer().nullable()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 6: steps and smartwatch data ────────────────────────────────────

/// One row per day (id = `yyyy-MM-dd`): steps, distance, active calories and
/// heart rate, from Health Connect (phone and smartwatch apps) or the
/// phone's step sensor.
@DataClassName('HealthDayRow')
class HealthDays extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  IntColumn get steps => integer().withDefault(const Constant(0))();
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  IntColumn get activeKcal => integer().withDefault(const Constant(0))();
  IntColumn get avgHr => integer().nullable()();
  IntColumn get restingHr => integer().nullable()();

  /// `health_connect`, `sensor` or `manual`.
  TextColumn get source => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 7: money ────────────────────────────────────────────────────────

/// One expense on a day.
@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_day', columns: {#day})
class Expenses extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();

  /// Amount in piastres (1/100 pound); integers never lose precision.
  IntColumn get amountCents => integer()();
  TextColumn get category => textEnum<ExpenseCategory>()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// The spending limit of one month, overall or per category. The id is
/// deterministic (`<month>_<category|all>`), so setting a budget again
/// overwrites the old one.
@DataClassName('BudgetRow')
class Budgets extends Table with SyncColumns {
  /// `yyyy-MM`.
  TextColumn get month => text()();

  /// Null means the overall budget.
  TextColumn get category => textEnum<ExpenseCategory>().nullable()();
  IntColumn get amountCents => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A savings goal ("a new phone") with what has been put aside so far.
@DataClassName('SavingsGoalRow')
class SavingsGoals extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get targetCents => integer()();
  IntColumn get savedCents => integer().withDefault(const Constant(0))();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Money borrowed or lent.
@DataClassName('DebtRow')
class Debts extends Table with SyncColumns {
  TextColumn get person => text()();
  TextColumn get direction => textEnum<DebtDirection>()();
  IntColumn get amountCents => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// `yyyy-MM-dd`, or null.
  TextColumn get dueDay => text().nullable()();
  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 8: study extras ─────────────────────────────────────────────────

/// A question/answer card for spaced-repetition review.
@DataClassName('FlashcardRow')
@TableIndex(name: 'flashcards_next', columns: {#nextReview})
class Flashcards extends Table with SyncColumns {
  TextColumn get subjectId => text().nullable()();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  IntColumn get stage => integer().withDefault(const Constant(0))();

  /// `yyyy-MM-dd`; null once the card is learnt.
  TextColumn get nextReview => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One recurring class or section in the weekly timetable.
@DataClassName('TimetableEntryRow')
@TableIndex(name: 'timetable_weekday', columns: {#weekday})
class TimetableEntries extends Table with SyncColumns {
  TextColumn get subjectId => text().nullable()();
  TextColumn get title => text()();

  /// Monday = 1 … Sunday = 7.
  IntColumn get weekday => integer()();

  /// Minutes after midnight.
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();
  TextColumn get location => text().withDefault(const Constant(''))();

  /// Reminder this long before the class; 0 = no reminder.
  IntColumn get reminderMinutesBefore =>
      integer().withDefault(const Constant(10))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A quick note attached to a subject (the lesson bank).
@DataClassName('SubjectNoteRow')
@TableIndex(name: 'subject_notes_subject', columns: {#subjectId})
class SubjectNotes extends Table with SyncColumns {
  TextColumn get subjectId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 9: health extras ────────────────────────────────────────────────

/// One body-measurement entry per day (id = `yyyy-MM-dd`). Every field is
/// optional: you log the measurements you care about.
@DataClassName('MeasurementRow')
class Measurements extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get armCm => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Version 10: life extras ─────────────────────────────────────────────────

/// A book on the reading list.
@DataClassName('BookRow')
class Books extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get author => text().withDefault(const Constant(''))();
  IntColumn get totalPages => integer().withDefault(const Constant(0))();
  IntColumn get currentPage => integer().withDefault(const Constant(0))();

  /// 0 want to read, 1 reading, 2 done.
  IntColumn get status => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A quick captured idea.
@DataClassName('IdeaRow')
class Ideas extends Table with SyncColumns {
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A planned meal for one slot of one day.
@DataClassName('PlannedMealRow')
@TableIndex(name: 'meal_plans_day', columns: {#day})
class MealPlans extends Table with SyncColumns {
  /// `yyyy-MM-dd`.
  TextColumn get day => text()();

  /// 0 breakfast, 1 lunch, 2 dinner, 3 snack.
  IntColumn get slot => integer()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One line on the grocery list.
@DataClassName('GroceryItemRow')
class GroceryItems extends Table with SyncColumns {
  TextColumn get name => text()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A yearly goal, split into monthly and weekly targets in the UI.
@DataClassName('YearlyGoalRow')
class YearlyGoals extends Table with SyncColumns {
  TextColumn get title => text()();
  IntColumn get year => integer()();
  IntColumn get target => integer().withDefault(const Constant(0))();
  TextColumn get unit => text().withDefault(const Constant(''))();
  IntColumn get current => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One logged moment in the recovery section: an urge (with how it ended) or
/// a slip logged on its own.
@DataClassName('RecoveryEventRow')
@TableIndex(name: 'recovery_events_at', columns: {#at})
class RecoveryEvents extends Table with SyncColumns {
  TextColumn get kind => textEnum<RecoveryEventKind>()();
  DateTimeColumn get at => dateTime()();

  /// `yyyy-MM-dd`, local.
  TextColumn get day => text()();
  TextColumn get intensity => textEnum<RecoveryIntensity>()();
  TextColumn get trigger => textEnum<RecoveryTrigger>().nullable()();
  TextColumn get outcome => textEnum<RecoveryOutcome>().nullable()();

  /// The replacement action he used, by label key or his own words.
  TextColumn get actionTaken => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A reason to stay off it, or an action to do instead. Built-in actions are
/// seeded once and keep their key as [label] so they can be translated.
@DataClassName('RecoveryPlanRow')
class RecoveryPlanItems extends Table with SyncColumns {
  TextColumn get kind => textEnum<RecoveryPlanKind>()();
  TextColumn get label => text()();
  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get timesUsed => integer().withDefault(const Constant(0))();
  IntColumn get timesHelped => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// The one-time "make it harder to reach" checklist.
@DataClassName('RecoveryStepRow')
class RecoverySteps extends Table with SyncColumns {
  TextColumn get stepKey => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
