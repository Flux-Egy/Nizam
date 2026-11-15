import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/stats/domain/insights.dart';

void main() {
  // Wednesday 14 January 2026: the week started on Saturday the 10th.
  final today = DateTime(2026, 1, 14);
  final morning = DateTime(2026, 1, 14, 10);
  String key(int back) => dayKey(addDays(today, -back));

  List<InsightKind> kinds(InsightInput input) =>
      InsightEngine.analyse(input, limit: 20).map((i) => i.kind).toList();

  test('nothing to say with no data, early in the week', () {
    final sunday = DateTime(2026, 1, 11);
    expect(kinds(InsightInput(today: sunday, now: sunday)), isEmpty);
  });

  test('sleep that lifts mood is noticed', () {
    final input = InsightInput(
      today: today,
      now: morning,
      workoutsThisWeek: 1,
      sleepHours: {key(1): 8, key(2): 7.5, key(3): 5, key(4): 6},
      moods: {key(1): 5, key(2): 4, key(3): 2, key(4): 3},
    );
    final insight = InsightEngine.analyse(input).singleWhere(
      (i) => i.kind == InsightKind.sleepLiftsMood,
    );
    expect(insight.args, [45, 25]);
  });

  test('prayer trend up and down', () {
    expect(
      kinds(
        InsightInput(
          today: today,
          now: morning,
          workoutsThisWeek: 1,
          prayersTracked: true,
          onTimeThisWeek: 30,
          onTimeLastWeek: 20,
        ),
      ),
      [InsightKind.prayersUp],
    );
    expect(
      kinds(
        InsightInput(
          today: today,
          now: morning,
          workoutsThisWeek: 1,
          prayersTracked: true,
          onTimeThisWeek: 15,
          onTimeLastWeek: 25,
        ),
      ),
      [InsightKind.prayersDown],
    );
  });

  test('study below goal, late nights, low water and no workout', () {
    final found = kinds(
      InsightInput(
        today: today,
        now: morning,
        studyGoal: 120,
        studyMinutesLast7: const [30, 40, 0, 60, 20, 10, 50],
        bedtimes: const [60, 90, 45],
        waterTarget: 8,
        waterLast7: const [3, 4, 2, 5, 4, 3, 4],
      ),
    );
    expect(
      found,
      containsAll([
        InsightKind.studyBelowGoal,
        InsightKind.lateBedtime,
        InsightKind.lowWater,
        InsightKind.noWorkoutYet,
      ]),
    );
  });

  test('evening warning about open habits comes first', () {
    final evening = DateTime(2026, 1, 14, 21);
    final list = InsightEngine.analyse(
      InsightInput(
        today: today,
        now: evening,
        habitsOpenToday: 2,
        studyStreak: 5,
      ),
    );
    expect(list.first.kind, InsightKind.habitsAtRisk);
    expect(list.map((i) => i.kind), contains(InsightKind.studyStreak));
  });

  test('best day and a steady week', () {
    final list = kinds(
      InsightInput(
        today: today,
        now: morning,
        workoutsThisWeek: 2,
        scores: {
          for (var i = 0; i < 6; i++) key(i): [80, 90, 75, 70, 85, 72][i],
        },
      ),
    );
    expect(list, containsAll([InsightKind.bestDay, InsightKind.steadyWeek]));
  });
}
