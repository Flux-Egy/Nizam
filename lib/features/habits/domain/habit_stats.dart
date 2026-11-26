import 'dart:math' as math;

import '../../../core/time/day.dart';
import 'habit.dart';

/// Whether a streak is counted in days or in weeks.
enum StreakUnit { days, weeks }

/// Everything the UI shows about one habit, derived from its logs.
class HabitStats {
  const HabitStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate,
    required this.totalLogged,
    required this.loggedThisWeek,
    required this.unit,
  });

  /// Good habits: consecutive scheduled days (or weeks) completed.
  /// Bad habits: days clean since the last slip.
  final int currentStreak;

  /// Longest streak ever reached.
  final int bestStreak;

  /// 0–1 success rate over the last [HabitStatsCalculator.windowDays] days.
  final double completionRate;

  /// Number of logs: completions for a good habit, slips for a bad one.
  final int totalLogged;

  /// Logs in the current (Saturday-based) week.
  final int loggedThisWeek;

  final StreakUnit unit;
}

/// Pure functions that turn a habit plus its logged days into statistics.
abstract final class HabitStatsCalculator {
  /// Size of the rolling window used for the completion percentage.
  static const int windowDays = 30;

  /// [frozenDays] are days off: a scheduled day that is frozen neither
  /// counts nor breaks a streak.
  static HabitStats compute(
    Habit habit,
    Set<String> logs,
    DateTime now, {
    Set<String> frozenDays = const {},
  }) {
    final today = dateOnly(now);
    final days = logs.map(parseDayKey).where((d) => !d.isAfter(today)).toList()
      ..sort();
    final start = _effectiveStart(habit, days, today);
    final thisWeek = startOfWeek(today);
    final loggedThisWeek = days.where((d) => !d.isBefore(thisWeek)).length;

    if (habit.isBad) {
      return _badHabit(days, start, today, loggedThisWeek);
    }
    if (habit.frequency == HabitFrequency.timesPerWeek) {
      return _weeklyTarget(habit, days, start, today, loggedThisWeek);
    }
    return _scheduledDays(
      habit,
      logs,
      days,
      start,
      today,
      loggedThisWeek,
      frozenDays,
    );
  }

  /// Whether [habit] still needs attention today (used by the Home checklist
  /// and the life score).
  ///
  /// A weekly-target habit stops being "due" once its target is reached,
  /// unless it was also done today (so it stays visible as ticked).
  static bool isDueOn(Habit habit, Set<String> logs, DateTime day) {
    final today = dateOnly(day);
    if (today.isBefore(dateOnly(habit.startDay))) return false;
    if (habit.isBad) return true;
    switch (habit.frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.specificDays:
        return habit.weekdays.contains(today.weekday);
      case HabitFrequency.timesPerWeek:
        if (logs.contains(dayKey(today))) return true;
        final week = startOfWeek(today);
        final doneThisWeek = logs
            .map(parseDayKey)
            .where((d) => !d.isBefore(week) && d.isBefore(today))
            .length;
        return doneThisWeek < habit.timesPerWeek;
    }
  }

  /// Whether today counts as a success for [habit]: done for a good habit,
  /// no slip for a bad one.
  static bool isSuccessOn(Habit habit, Set<String> logs, DateTime day) {
    final logged = logs.contains(dayKey(day));
    return habit.isGood ? logged : !logged;
  }

  // ---------------------------------------------------------------------------

  /// Tracking starts at the habit's start day, or earlier if the user
  /// back-filled older days from the calendar.
  static DateTime _effectiveStart(
    Habit habit,
    List<DateTime> sortedDays,
    DateTime today,
  ) {
    var start = dateOnly(habit.startDay);
    if (sortedDays.isNotEmpty && sortedDays.first.isBefore(start)) {
      start = sortedDays.first;
    }
    return start.isAfter(today) ? today : start;
  }

  /// Daily / specific-weekday habits: streak of consecutive scheduled days.
  static HabitStats _scheduledDays(
    Habit habit,
    Set<String> logs,
    List<DateTime> days,
    DateTime start,
    DateTime today,
    int loggedThisWeek,
    Set<String> frozenDays,
  ) {
    bool done(DateTime d) => logs.contains(dayKey(d));
    bool frozen(DateTime d) =>
        frozenDays.contains(dayKey(d)) && !done(d);

    // Current streak: walk backwards. Today not being done *yet* does not
    // break the streak – the day is not over.
    var current = 0;
    var cursor = today;
    if (habit.isScheduledOn(today) && !done(today) && !frozen(today)) {
      cursor = addDays(today, -1);
    }
    while (!cursor.isBefore(start)) {
      if (habit.isScheduledOn(cursor) && !frozen(cursor)) {
        if (!done(cursor)) break;
        current++;
      }
      cursor = addDays(cursor, -1);
    }

    // Best streak: walk forwards over the whole history.
    var best = 0;
    var run = 0;
    for (var d = start; !d.isAfter(today); d = addDays(d, 1)) {
      if (!habit.isScheduledOn(d) || frozen(d)) continue;
      if (done(d)) {
        run++;
        best = math.max(best, run);
      } else if (d != today) {
        run = 0;
      }
    }

    // Completion rate over the rolling window. Today only counts once done,
    // so the percentage does not dip every morning.
    final windowStart = _windowStart(start, today);
    var scheduled = 0;
    var completed = 0;
    for (var d = windowStart; !d.isAfter(today); d = addDays(d, 1)) {
      if (!habit.isScheduledOn(d)) continue;
      if (done(d)) {
        scheduled++;
        completed++;
      } else if (d != today) {
        scheduled++;
      }
    }

    return HabitStats(
      currentStreak: current,
      bestStreak: math.max(best, current),
      completionRate: scheduled == 0 ? 0 : completed / scheduled,
      totalLogged: days.length,
      loggedThisWeek: loggedThisWeek,
      unit: StreakUnit.days,
    );
  }

  /// "X times per week" habits: streak of consecutive weeks on target.
  static HabitStats _weeklyTarget(
    Habit habit,
    List<DateTime> days,
    DateTime start,
    DateTime today,
    int loggedThisWeek,
  ) {
    final target = math.max(1, habit.timesPerWeek);
    final perWeek = <DateTime, int>{};
    for (final d in days) {
      perWeek.update(startOfWeek(d), (c) => c + 1, ifAbsent: () => 1);
    }
    bool met(DateTime week) => (perWeek[week] ?? 0) >= target;

    final firstWeek = startOfWeek(start);
    final thisWeek = startOfWeek(today);

    // The running week only counts once its target is met; until then it
    // neither extends nor breaks the streak.
    var current = 0;
    var cursor = met(thisWeek) ? thisWeek : addDays(thisWeek, -7);
    while (!cursor.isBefore(firstWeek) && met(cursor)) {
      current++;
      cursor = addDays(cursor, -7);
    }

    var best = 0;
    var run = 0;
    for (var w = firstWeek; !w.isAfter(thisWeek); w = addDays(w, 7)) {
      if (met(w)) {
        run++;
        best = math.max(best, run);
      } else if (w != thisWeek) {
        run = 0;
      }
    }

    // Completion: logs in the window against the pro-rated weekly target.
    final windowStart = _windowStart(start, today);
    final span = daysBetween(windowStart, today) + 1;
    final expected = target * span / 7;
    final inWindow = days.where((d) => !d.isBefore(windowStart)).length;

    return HabitStats(
      currentStreak: current,
      bestStreak: math.max(best, current),
      completionRate: expected <= 0
          ? 0
          : math.min(1, inWindow / expected).toDouble(),
      totalLogged: days.length,
      loggedThisWeek: loggedThisWeek,
      unit: StreakUnit.weeks,
    );
  }

  /// Bad habits: every log is a slip, the streak is "days clean".
  static HabitStats _badHabit(
    List<DateTime> slips,
    DateTime start,
    DateTime today,
    int loggedThisWeek,
  ) {
    final current = slips.isEmpty
        ? daysBetween(start, today)
        : daysBetween(slips.last, today);

    // Longest clean run: before the first slip, between slips, and now.
    var best = current;
    if (slips.isNotEmpty) {
      best = math.max(best, daysBetween(start, slips.first) - 1);
      for (var i = 1; i < slips.length; i++) {
        best = math.max(best, daysBetween(slips[i - 1], slips[i]) - 1);
      }
    }

    final windowStart = _windowStart(start, today);
    final span = daysBetween(windowStart, today) + 1;
    final slipsInWindow = slips.where((d) => !d.isBefore(windowStart)).length;

    return HabitStats(
      currentStreak: current,
      bestStreak: math.max(best, 0),
      completionRate: (span - slipsInWindow) / span,
      totalLogged: slips.length,
      loggedThisWeek: loggedThisWeek,
      unit: StreakUnit.days,
    );
  }

  static DateTime _windowStart(DateTime start, DateTime today) {
    final windowStart = addDays(today, -(windowDays - 1));
    return start.isAfter(windowStart) ? start : windowStart;
  }
}
