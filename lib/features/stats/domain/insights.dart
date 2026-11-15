import '../../../core/time/day.dart';

/// What kind of nudge an insight is.
enum InsightTone { praise, warning, tip }

/// The insight rules. Each has its own text, filled with [Insight.args].
enum InsightKind {
  /// args: average mood on 7h+ nights, on shorter nights (×10, int).
  sleepLiftsMood,

  /// args: on-time prayers this week, last week.
  prayersUp,
  prayersDown,

  /// args: average study minutes a day, daily goal.
  studyBelowGoal,

  /// args: streak in days.
  studyStreak,

  /// args: score, weekday (1–7).
  bestDay,

  /// args: average bedtime, minutes after midnight (may be over 24 h).
  lateBedtime,

  /// args: none.
  noWorkoutYet,

  /// args: average glasses, target.
  lowWater,

  /// args: number of habits still open today.
  habitsAtRisk,

  /// args: number of days with a score this week, average score.
  steadyWeek,

  /// args: habits missed yesterday and not done yet today.
  neverMissTwice,

  /// args: none. Friday evening: one sentence about the week.
  weeklyReflection,
}

class Insight {
  const Insight(this.kind, this.tone, [this.args = const []]);

  final InsightKind kind;
  final InsightTone tone;
  final List<int> args;
}

/// The numbers the insight rules look at, gathered from every module.
class InsightInput {
  const InsightInput({
    required this.today,
    required this.now,
    this.scores = const {},
    this.onTimeThisWeek = 0,
    this.onTimeLastWeek = 0,
    this.prayersTracked = false,
    this.studyMinutesLast7 = const [],
    this.studyGoal = 0,
    this.studyStreak = 0,
    this.sleepHours = const {},
    this.moods = const {},
    this.bedtimes = const [],
    this.workoutsThisWeek = 0,
    this.waterLast7 = const [],
    this.waterTarget = 0,
    this.habitsOpenToday = 0,
    this.habitsMissedYesterday = 0,
  });

  final DateTime today;
  final DateTime now;

  /// Life score by day key.
  final Map<String, int> scores;
  final int onTimeThisWeek;
  final int onTimeLastWeek;
  final bool prayersTracked;
  final List<int> studyMinutesLast7;
  final int studyGoal;
  final int studyStreak;

  /// By day key.
  final Map<String, double> sleepHours;
  final Map<String, int> moods;

  /// Recent bedtimes, minutes after midnight.
  final List<int> bedtimes;
  final int workoutsThisWeek;
  final List<int> waterLast7;
  final int waterTarget;
  final int habitsOpenToday;

  /// Good habits that were due yesterday, were missed, and are still open
  /// today.
  final int habitsMissedYesterday;
}

/// A small, fully offline coach: simple rules over the user's own data that
/// turn numbers into one-line observations and next steps. Most useful
/// first; at most [limit].
abstract final class InsightEngine {
  static List<Insight> analyse(InsightInput input, {int limit = 5}) {
    final out = <Insight>[];

    // Evening: habits still open today.
    if (input.now.hour >= 19 && input.habitsOpenToday > 0) {
      out.add(
        Insight(InsightKind.habitsAtRisk, InsightTone.warning, [
          input.habitsOpenToday,
        ]),
      );
    }

    // Missing once is human; missing twice starts a new habit.
    if (input.habitsMissedYesterday > 0) {
      out.add(
        Insight(InsightKind.neverMissTwice, InsightTone.warning, [
          input.habitsMissedYesterday,
        ]),
      );
    }

    // The week ends on Friday: a moment to reflect.
    if (input.today.weekday == DateTime.friday && input.now.hour >= 17) {
      out.add(const Insight(InsightKind.weeklyReflection, InsightTone.tip));
    }

    // Prayer trend, week on week.
    if (input.prayersTracked) {
      final diff = input.onTimeThisWeek - input.onTimeLastWeek;
      if (diff >= 2) {
        out.add(
          Insight(InsightKind.prayersUp, InsightTone.praise, [
            input.onTimeThisWeek,
            input.onTimeLastWeek,
          ]),
        );
      } else if (diff <= -2) {
        out.add(
          Insight(InsightKind.prayersDown, InsightTone.warning, [
            input.onTimeThisWeek,
            input.onTimeLastWeek,
          ]),
        );
      }
    }

    // Sleep and mood: compare mood after long and short nights.
    final long = <int>[];
    final short = <int>[];
    for (final MapEntry(key: day, value: mood) in input.moods.entries) {
      final hours = input.sleepHours[day];
      if (hours == null) continue;
      (hours >= 7 ? long : short).add(mood);
    }
    if (long.length >= 2 && short.length >= 2) {
      final a = long.reduce((x, y) => x + y) / long.length;
      final b = short.reduce((x, y) => x + y) / short.length;
      if (a - b >= 0.5) {
        out.add(
          Insight(InsightKind.sleepLiftsMood, InsightTone.tip, [
            (a * 10).round(),
            (b * 10).round(),
          ]),
        );
      }
    }

    // Late nights make Fajr hard.
    if (input.bedtimes.length >= 3) {
      // Treat times after midnight as "late evening" by adding a day.
      final normalised = [
        for (final b in input.bedtimes) b < 12 * 60 ? b + 24 * 60 : b,
      ];
      final avg = normalised.reduce((x, y) => x + y) ~/ normalised.length;
      if (avg >= 24 * 60 + 30) {
        out.add(Insight(InsightKind.lateBedtime, InsightTone.tip, [avg]));
      }
    }

    // Study against the goal.
    if (input.studyGoal > 0 && input.studyMinutesLast7.isNotEmpty) {
      final avg =
          input.studyMinutesLast7.reduce((x, y) => x + y) ~/
          input.studyMinutesLast7.length;
      if (avg < input.studyGoal * 0.7) {
        out.add(
          Insight(InsightKind.studyBelowGoal, InsightTone.tip, [
            avg,
            input.studyGoal,
          ]),
        );
      }
    }
    if (input.studyStreak >= 3) {
      out.add(
        Insight(InsightKind.studyStreak, InsightTone.praise, [
          input.studyStreak,
        ]),
      );
    }

    // Water.
    if (input.waterTarget > 0 && input.waterLast7.isNotEmpty) {
      final avg =
          input.waterLast7.reduce((x, y) => x + y) ~/ input.waterLast7.length;
      if (avg < input.waterTarget * 0.75) {
        out.add(
          Insight(InsightKind.lowWater, InsightTone.tip, [
            avg,
            input.waterTarget,
          ]),
        );
      }
    }

    // No training yet this week, from Tuesday on (the week starts on
    // Saturday).
    final daysIntoWeek = daysBetween(startOfWeek(input.today), input.today);
    if (input.workoutsThisWeek == 0 && daysIntoWeek >= 3) {
      out.add(const Insight(InsightKind.noWorkoutYet, InsightTone.tip));
    }

    // Score: best day this week and consistency.
    final week = [
      for (var i = 0; i < 7; i++)
        (addDays(input.today, -i), input.scores[dayKey(addDays(input.today, -i))]),
    ].where((e) => e.$2 != null).toList();
    if (week.length >= 3) {
      final best = week.reduce((a, b) => b.$2! > a.$2! ? b : a);
      out.add(
        Insight(InsightKind.bestDay, InsightTone.praise, [
          best.$2!,
          best.$1.weekday,
        ]),
      );
      final avg = week.fold(0, (s, e) => s + e.$2!) ~/ week.length;
      if (week.length >= 5 && avg >= 70) {
        out.add(
          Insight(InsightKind.steadyWeek, InsightTone.praise, [
            week.length,
            avg,
          ]),
        );
      }
    }

    // Warnings first, then tips, then praise.
    int order(Insight i) => switch (i.tone) {
      InsightTone.warning => 0,
      InsightTone.tip => 1,
      InsightTone.praise => 2,
    };
    out.sort((a, b) => order(a).compareTo(order(b)));
    return out.take(limit).toList();
  }
}
