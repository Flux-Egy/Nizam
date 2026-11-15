import 'day.dart';

/// A run of consecutive days (or weeks). There is no upper limit: a
/// 345-day streak is reported as 345.
class Streak {
  const Streak({required this.current, required this.best});

  static const Streak none = Streak(current: 0, best: 0);

  /// The run that is still alive. It counts today if today is already
  /// done, and is not broken just because today is not done *yet*.
  final int current;

  /// The longest run ever.
  final int best;
}

/// Streak over consecutive calendar days in [dayKeys] (`yyyy-MM-dd`).
Streak dailyStreak(Iterable<String> dayKeys, DateTime today) {
  final days = {...dayKeys};
  if (days.isEmpty) return Streak.none;

  var cursor = days.contains(dayKey(today)) ? today : addDays(today, -1);
  var current = 0;
  while (days.contains(dayKey(cursor))) {
    current++;
    cursor = addDays(cursor, -1);
  }

  final sorted = days.map(parseDayKey).toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final day in sorted) {
    run = previous != null && daysBetween(previous, day) == 1 ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }
  return Streak(current: current, best: best < current ? current : best);
}

/// Streak over consecutive weeks (Saturday to Friday) that contain at least
/// [perWeek] of the days in [dayKeys].
Streak weeklyStreak(
  Iterable<String> dayKeys,
  DateTime today, {
  int perWeek = 1,
}) {
  final counts = <String, int>{};
  for (final key in dayKeys) {
    final week = dayKey(startOfWeek(parseDayKey(key)));
    counts[week] = (counts[week] ?? 0) + 1;
  }
  final weeks = {
    for (final MapEntry(:key, :value) in counts.entries)
      if (value >= perWeek) key,
  };
  if (weeks.isEmpty) return Streak.none;

  final thisWeek = startOfWeek(today);
  var cursor = weeks.contains(dayKey(thisWeek))
      ? thisWeek
      : addDays(thisWeek, -7);
  var current = 0;
  while (weeks.contains(dayKey(cursor))) {
    current++;
    cursor = addDays(cursor, -7);
  }

  final sorted = weeks.map(parseDayKey).toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final week in sorted) {
    run = previous != null && daysBetween(previous, week) == 7 ? run + 1 : 1;
    if (run > best) best = run;
    previous = week;
  }
  return Streak(current: current, best: best < current ? current : best);
}
