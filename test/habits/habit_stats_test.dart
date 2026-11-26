import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/habits/domain/habit.dart';
import 'package:nizam/features/habits/domain/habit_stats.dart';

void main() {
  // Wednesday 14 January 2026. The week (Saturday-based) started on the 10th.
  final today = DateTime(2026, 1, 14);

  Habit habit({
    HabitKind kind = HabitKind.good,
    HabitFrequency frequency = HabitFrequency.daily,
    Set<int> weekdays = const {},
    int timesPerWeek = 3,
    DateTime? startDay,
  }) => Habit(
    id: 'h',
    name: 'Habit',
    iconKey: 'star',
    colorValue: 0xFF000000,
    kind: kind,
    frequency: frequency,
    weekdays: weekdays,
    timesPerWeek: timesPerWeek,
    startDay: startDay ?? DateTime(2025, 12, 1),
    createdAt: DateTime(2025, 12, 1),
  );

  /// Day keys for the given January 2026 days.
  Set<String> jan(Iterable<int> days) => {
    for (final d in days) dayKey(DateTime(2026, 1, d)),
  };

  HabitStats stats(Habit h, Set<String> logs) =>
      HabitStatsCalculator.compute(h, logs, today);

  group('daily habit', () {
    test('counts consecutive days including today', () {
      final s = stats(habit(), jan([12, 13, 14]));
      expect(s.currentStreak, 3);
      expect(s.unit, StreakUnit.days);
    });

    test('today not done yet does not break the streak', () {
      expect(stats(habit(), jan([11, 12, 13])).currentStreak, 3);
    });

    test('a missed day resets the streak', () {
      // 12th missed.
      expect(stats(habit(), jan([9, 10, 11, 13, 14])).currentStreak, 2);
    });

    test('best streak remembers an older, longer run', () {
      final s = stats(habit(), jan([1, 2, 3, 4, 5, 13, 14]));
      expect(s.currentStreak, 2);
      expect(s.bestStreak, 5);
    });

    test('no logs means no streak', () {
      final s = stats(habit(), {});
      expect(s.currentStreak, 0);
      expect(s.bestStreak, 0);
      expect(s.completionRate, 0);
      expect(s.totalLogged, 0);
    });

    test('completion rate ignores today until it is done', () {
      final h = habit(startDay: DateTime(2026, 1, 11));
      // Done on the 11th and 13th, missed the 12th, today still open.
      expect(stats(h, jan([11, 13])).completionRate, closeTo(2 / 3, 1e-9));
      // Ticking today counts it.
      expect(stats(h, jan([11, 13, 14])).completionRate, closeTo(3 / 4, 1e-9));
    });

    test('logs before the start day extend the tracked history', () {
      final h = habit(startDay: DateTime(2026, 1, 14));
      expect(stats(h, jan([12, 13, 14])).currentStreak, 3);
    });

    test('future logs are ignored', () {
      final s = stats(habit(), jan([14, 15, 16]));
      expect(s.currentStreak, 1);
      expect(s.totalLogged, 1);
    });

    test('loggedThisWeek counts from Saturday', () {
      expect(stats(habit(), jan([9, 10, 12, 14])).loggedThisWeek, 3);
    });
  });

  group('specific-days habit', () {
    // Saturday, Monday, Wednesday.
    final h = habit(
      frequency: HabitFrequency.specificDays,
      weekdays: {DateTime.saturday, DateTime.monday, DateTime.wednesday},
    );

    test('unscheduled days do not break the streak', () {
      // Sat 10, Mon 12, Wed 14 – nothing on Sunday/Tuesday.
      expect(stats(h, jan([10, 12, 14])).currentStreak, 3);
    });

    test('missing a scheduled day breaks it', () {
      // Monday 12 missed.
      expect(stats(h, jan([10, 14])).currentStreak, 1);
    });

    test('extra completions on off days do not count towards the streak', () {
      final s = stats(h, jan([10, 11, 12, 13, 14]));
      expect(s.currentStreak, 3);
      expect(s.totalLogged, 5);
    });

    test('is only due on its days', () {
      expect(HabitStatsCalculator.isDueOn(h, {}, today), isTrue);
      expect(
        HabitStatsCalculator.isDueOn(h, {}, DateTime(2026, 1, 15)),
        isFalse,
      );
    });
  });

  group('times-per-week habit', () {
    final h = habit(frequency: HabitFrequency.timesPerWeek, timesPerWeek: 3);

    test('streak is counted in weeks that met the target', () {
      // Weeks starting 27 Dec and 3 Jan both have 3 logs; this week has 1.
      final logs = {
        dayKey(DateTime(2025, 12, 27)),
        dayKey(DateTime(2025, 12, 29)),
        dayKey(DateTime(2025, 12, 31)),
        ...jan([3, 5, 7, 10]),
      };
      final s = stats(h, logs);
      expect(s.unit, StreakUnit.weeks);
      expect(s.currentStreak, 2);
      expect(s.loggedThisWeek, 1);
    });

    test('the running week counts once its target is met', () {
      expect(stats(h, jan([3, 5, 7, 10, 11, 12])).currentStreak, 2);
    });

    test('a week below target breaks the streak', () {
      // Week of 3 Jan only has 2 logs.
      final logs = {
        dayKey(DateTime(2025, 12, 27)),
        dayKey(DateTime(2025, 12, 29)),
        dayKey(DateTime(2025, 12, 31)),
        ...jan([3, 5, 10, 11, 12]),
      };
      final s = stats(h, logs);
      expect(s.currentStreak, 1);
      expect(s.bestStreak, 1);
    });

    test('stops being due once the weekly target is reached', () {
      expect(HabitStatsCalculator.isDueOn(h, jan([10, 11]), today), isTrue);
      expect(
        HabitStatsCalculator.isDueOn(h, jan([10, 11, 12]), today),
        isFalse,
      );
      // …but stays on the list if it was also done today.
      expect(
        HabitStatsCalculator.isDueOn(h, jan([10, 11, 12, 14]), today),
        isTrue,
      );
    });

    test('completion rate is capped at 100%', () {
      final fresh = habit(
        frequency: HabitFrequency.timesPerWeek,
        timesPerWeek: 1,
        startDay: DateTime(2026, 1, 10),
      );
      expect(stats(fresh, jan([10, 11, 12, 13])).completionRate, 1);
    });
  });

  group('bad habit', () {
    final h = habit(kind: HabitKind.bad, startDay: DateTime(2026, 1, 1));

    test('days clean count from the start day when there are no slips', () {
      final s = stats(h, {});
      expect(s.currentStreak, 13);
      expect(s.bestStreak, 13);
      expect(s.completionRate, 1);
    });

    test('a slip resets the counter', () {
      expect(stats(h, jan([11])).currentStreak, 3);
      expect(stats(h, jan([14])).currentStreak, 0);
    });

    test('best streak is the longest gap between slips', () {
      // Clean 1–8 (7 days by the 8th), slip on 9, slip on 12.
      final s = stats(h, jan([9, 12]));
      expect(s.currentStreak, 2);
      expect(s.bestStreak, 7);
      expect(s.totalLogged, 2);
    });

    test('clean rate is clean days over tracked days', () {
      // 14 tracked days (1–14), 2 slips.
      expect(stats(h, jan([9, 12])).completionRate, closeTo(12 / 14, 1e-9));
    });

    test('is a success unless it was logged today', () {
      expect(HabitStatsCalculator.isSuccessOn(h, {}, today), isTrue);
      expect(HabitStatsCalculator.isSuccessOn(h, jan([14]), today), isFalse);
      expect(HabitStatsCalculator.isDueOn(h, {}, today), isTrue);
    });
  });

  test('a habit is not due before its start day', () {
    final h = habit(startDay: DateTime(2026, 2, 1));
    expect(HabitStatsCalculator.isDueOn(h, {}, today), isFalse);
  });

  group('day helpers', () {
    test('startOfWeek returns the Saturday on or before the day', () {
      expect(startOfWeek(DateTime(2026, 1, 14)), DateTime(2026, 1, 10));
      expect(startOfWeek(DateTime(2026, 1, 10)), DateTime(2026, 1, 10));
      expect(startOfWeek(DateTime(2026, 1, 16)), DateTime(2026, 1, 10));
    });

    test('day keys round-trip', () {
      final day = DateTime(2026, 3, 7);
      expect(dayKey(day), '2026-03-07');
      expect(parseDayKey(dayKey(day)), day);
    });

    test('weekday masks round-trip', () {
      const days = {DateTime.monday, DateTime.friday, DateTime.sunday};
      expect(weekdaysFromMask(weekdaysToMask(days)), days);
      expect(weekdaysFromMask(0), isEmpty);
    });

    test('daysBetween is not thrown off by DST changes', () {
      // Egypt moved its clocks forward on 24 April 2026.
      expect(daysBetween(DateTime(2026, 4, 20), DateTime(2026, 4, 27)), 7);
      expect(addDays(DateTime(2026, 4, 23), 2), DateTime(2026, 4, 25));
    });
  });

  group('day off (streak freeze)', () {
    test('a frozen missed day does not break the streak or count', () {
      // Done 10, 11, 13, 14; the 12th is a frozen day off.
      final s = HabitStatsCalculator.compute(
        habit(),
        jan([10, 11, 13, 14]),
        today,
        frozenDays: jan([12]),
      );
      expect(s.currentStreak, 4);
      expect(s.bestStreak, 4);
    });

    test('without the freeze the same gap breaks it', () {
      final s = stats(habit(), jan([10, 11, 13, 14]));
      expect(s.currentStreak, 2);
    });

    test('a frozen today keeps yesterday\'s streak alive', () {
      final s = HabitStatsCalculator.compute(
        habit(),
        jan([12, 13]),
        today,
        frozenDays: jan([14]),
      );
      expect(s.currentStreak, 2);
    });
  });
}
