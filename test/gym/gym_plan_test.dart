import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/gym/domain/gym_plan.dart';
import 'package:nizam/features/gym/domain/workout.dart';

Workout _workout(DateTime day) => Workout(
  id: 'w${day.millisecondsSinceEpoch}',
  day: day,
  name: 'Session',
  createdAt: day,
);

void main() {
  // A Saturday (the app's first day of the week).
  final today = DateTime(2026, 11, 21);

  group('GymPlan.from', () {
    test('the fixture day is a Saturday', () {
      expect(today.weekday, DateTime.saturday);
    });
    test('suggests an easy re-entry after an empty week', () {
      final plan = GymPlan.from(const [], today);
      expect(plan.lastWeekTrained, 0);
      expect(plan.days.length, 2);
      expect(plan.days.every((d) => d.kind == GymPlanKind.fullBody), isTrue);
    });

    test('matches a solid week and nudges one day up', () {
      final lastWeek = [
        _workout(DateTime(2026, 11, 14)),
        _workout(DateTime(2026, 11, 16)),
        _workout(DateTime(2026, 11, 18)),
      ];
      final plan = GymPlan.from(lastWeek, today);
      expect(plan.lastWeekTrained, 3);
      expect(plan.days.length, 4);
    });

    test('never suggests a day already trained this week', () {
      final plan = GymPlan.from([_workout(today)], today);
      expect(plan.days.any((d) => d.weekday == DateTime.saturday), isFalse);
    });

    test('counts a training day only once', () {
      final sameDay = [
        _workout(DateTime(2026, 11, 15)),
        _workout(DateTime(2026, 11, 15)),
      ];
      final plan = GymPlan.from(sameDay, today);
      expect(plan.lastWeekTrained, 1);
    });

    test('caps the plan at five days', () {
      final lastWeek = [
        for (var i = 0; i < 6; i++) _workout(DateTime(2026, 11, 14 + i)),
      ];
      final plan = GymPlan.from(lastWeek, today);
      expect(plan.days.length, 5);
    });
  });
}
