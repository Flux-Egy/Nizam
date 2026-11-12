import '../../../core/time/day.dart';

/// A habit is either something to build ([good]) or something to quit
/// ([bad]).
///
/// The two kinds read their logs differently: for a good habit a log on a day
/// means "I did it", for a bad habit it means "I slipped".
enum HabitKind { good, bad }

/// How often a good habit should be done.
enum HabitFrequency {
  /// Every single day.
  daily,

  /// Only on the weekdays in [Habit.weekdays].
  specificDays,

  /// Any [Habit.timesPerWeek] days of the week.
  timesPerWeek,
}

/// Marker used by [Habit.copyWith] to tell "leave unchanged" apart from
/// "set to null".
const Object _unset = Object();

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.startDay,
    required this.createdAt,
    this.kind = HabitKind.good,
    this.frequency = HabitFrequency.daily,
    this.weekdays = const {},
    this.timesPerWeek = 3,
    this.reminderMinutes,
    this.isArchived = false,
    this.sortOrder = 0,
  });

  final String id;
  final String name;

  /// Key into the icon table in `habit_visuals.dart`. Storing a key (not a
  /// raw code point) keeps icons tree-shakeable and stable across versions.
  final String iconKey;

  /// ARGB colour value.
  final int colorValue;

  final HabitKind kind;
  final HabitFrequency frequency;

  /// Weekdays (Monday = 1 … Sunday = 7) for [HabitFrequency.specificDays].
  final Set<int> weekdays;

  /// Weekly target for [HabitFrequency.timesPerWeek].
  final int timesPerWeek;

  /// Daily reminder time as minutes after midnight; `null` = no reminder.
  final int? reminderMinutes;

  /// The day tracking started. Streaks and "days clean" count from here.
  final DateTime startDay;

  final bool isArchived;
  final int sortOrder;
  final DateTime createdAt;

  bool get isGood => kind == HabitKind.good;
  bool get isBad => kind == HabitKind.bad;

  /// Whether the habit's schedule includes [day] (ignores [startDay]).
  ///
  /// Bad habits and "times per week" habits are tracked every day.
  bool isScheduledOn(DateTime day) {
    if (isBad) return true;
    return switch (frequency) {
      HabitFrequency.daily => true,
      HabitFrequency.timesPerWeek => true,
      HabitFrequency.specificDays => weekdays.contains(day.weekday),
    };
  }

  Habit copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    HabitKind? kind,
    HabitFrequency? frequency,
    Set<int>? weekdays,
    int? timesPerWeek,
    Object? reminderMinutes = _unset,
    DateTime? startDay,
    bool? isArchived,
    int? sortOrder,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    kind: kind ?? this.kind,
    frequency: frequency ?? this.frequency,
    weekdays: weekdays ?? this.weekdays,
    timesPerWeek: timesPerWeek ?? this.timesPerWeek,
    reminderMinutes: identical(reminderMinutes, _unset)
        ? this.reminderMinutes
        : reminderMinutes as int?,
    startDay: startDay ?? this.startDay,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt,
  );
}

/// All logged days of every habit: habit id → set of `yyyy-MM-dd` day keys.
typedef LoggedDays = Map<String, Set<String>>;

extension LoggedDaysX on LoggedDays {
  /// The logged day keys of one habit (empty when it has none).
  Set<String> of(String habitId) => this[habitId] ?? const {};

  bool isLogged(String habitId, DateTime day) =>
      of(habitId).contains(dayKey(day));
}
