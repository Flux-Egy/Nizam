import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/recovery/data/recovery_repository.dart';
import 'package:nizam/features/recovery/domain/recovery.dart';

import '../support/test_database.dart';

RecoveryEvent urge(
  String id,
  DateTime at, {
  RecoveryTrigger? trigger,
  RecoveryOutcome? outcome,
}) => RecoveryEvent(
  id: id,
  kind: RecoveryEventKind.urge,
  at: at,
  trigger: trigger,
  outcome: outcome,
);

RecoveryEvent slip(String id, DateTime at) =>
    RecoveryEvent(id: id, kind: RecoveryEventKind.slip, at: at);

void main() {
  group('streaks', () {
    final today = DateTime(2026, 12, 10, 22);

    test('a fresh section starts at zero', () {
      final stats = computeRecoveryStats(events: const [], today: today);
      expect(stats.currentStreak, 0);
      expect(stats.bestStreak, 0);
      expect(stats.isEmpty, isTrue);
    });

    test('with no slip the streak runs from the first thing logged', () {
      final stats = computeRecoveryStats(
        events: [urge('u1', DateTime(2026, 12, 1, 23))],
        today: today,
      );
      expect(stats.currentStreak, 9);
      expect(stats.bestStreak, 9);
    });

    test('a slip today resets the streak to zero', () {
      final stats = computeRecoveryStats(
        events: [
          urge('u1', DateTime(2026, 12, 1, 23)),
          slip('s1', DateTime(2026, 12, 10, 1)),
        ],
        today: today,
      );
      expect(stats.currentStreak, 0);
      expect(stats.bestStreak, 9);
      expect(stats.totalSlips, 1);
    });

    test('an urge that ended in a slip counts as a slip', () {
      final stats = computeRecoveryStats(
        events: [
          urge('u1', DateTime(2026, 12, 8, 23), outcome: RecoveryOutcome.passed),
          urge(
            'u2',
            DateTime(2026, 12, 9, 23),
            outcome: RecoveryOutcome.slipped,
          ),
        ],
        today: today,
      );
      expect(stats.totalSlips, 1);
      expect(stats.currentStreak, 1);
      expect(stats.resistedUrges, 1);
      expect(stats.resistedShare, 0.5);
    });

    test('the best streak is the longest gap between slips', () {
      final stats = computeRecoveryStats(
        events: [
          urge('u1', DateTime(2026, 11, 1, 20)),
          slip('s1', DateTime(2026, 11, 11, 20)),
          slip('s2', DateTime(2026, 11, 14, 20)),
          slip('s3', DateTime(2026, 11, 20, 20)),
        ],
        today: today,
      );
      // 1 → 11 November is ten clean days; 14 → 20 is six; 20 November →
      // today is twenty.
      expect(stats.bestStreak, 20);
      expect(stats.currentStreak, 20);
    });
  });

  group('patterns', () {
    final today = DateTime(2026, 12, 10, 22);

    test('triggers are counted and the riskiest hour is picked', () {
      final stats = computeRecoveryStats(
        events: [
          urge('u1', DateTime(2026, 12, 8, 23), trigger: RecoveryTrigger.lateNight),
          urge('u2', DateTime(2026, 12, 9, 23), trigger: RecoveryTrigger.lateNight),
          urge('u3', DateTime(2026, 12, 9, 23), trigger: RecoveryTrigger.bored),
          urge('u4', DateTime(2026, 12, 9, 14), trigger: RecoveryTrigger.bored),
        ],
        today: today,
      );
      expect(stats.triggerCounts[RecoveryTrigger.lateNight], 2);
      expect(stats.triggerCounts[RecoveryTrigger.bored], 2);
      expect(stats.topTriggers.first.value, 2);
      expect(
        stats.topTriggers.take(2).map((e) => e.key).toSet(),
        {RecoveryTrigger.lateNight, RecoveryTrigger.bored},
      );
      expect(stats.riskiestHour, 23);
      expect(stats.hourly[23], 3);
      expect(stats.urgesThisWeek, 4);
    });

    test('the reminder only follows the log once there is enough of it', () {
      final thin = computeRecoveryStats(
        events: [urge('u1', DateTime(2026, 12, 9, 23))],
        today: today,
      );
      expect(reminderMinuteFor(thin, fallbackMinutes: 1350), 1350);

      final enough = computeRecoveryStats(
        events: [
          urge('u1', DateTime(2026, 12, 8, 23)),
          urge('u2', DateTime(2026, 12, 9, 23)),
          urge('u3', DateTime(2026, 12, 9, 23)),
        ],
        today: today,
      );
      expect(reminderMinuteFor(enough, fallbackMinutes: 1350), 23 * 60);
    });
  });

  group('repository', () {
    final now = DateTime(2026, 12, 10, 22, 30);

    late RecoveryRepository repo;

    setUp(() {
      repo = RecoveryRepository(createTestDatabase(), clock: () => now);
    });

    test('an urge is logged at once and closed with an outcome', () async {
      final id = await repo.startUrge(trigger: RecoveryTrigger.bored);
      await repo.closeUrge(
        id,
        outcome: RecoveryOutcome.passed,
        actionTaken: 'action_water',
      );

      final events = await repo.allEvents();
      expect(events, hasLength(1));
      expect(events.single.isUrge, isTrue);
      expect(events.single.wasResisted, isTrue);
      expect(events.single.trigger, RecoveryTrigger.bored);
      expect(events.single.actionTaken, 'action_water');
      expect(events.single.at, now);
    });

    test('a slip logged on its own is a slip', () async {
      await repo.logSlip(trigger: RecoveryTrigger.stressed);
      final events = await repo.allEvents();
      expect(events.single.countsAsSlip, isTrue);
      expect(events.single.isUrge, isFalse);
    });

    test('deleting an event hides it from the log', () async {
      final id = await repo.startUrge();
      await repo.deleteEvent(id);
      expect(await repo.allEvents(), isEmpty);
    });

    test('built-in actions are seeded once and the plan holds both kinds',
        () async {
      await repo.ensureBuiltinActions();
      await repo.ensureBuiltinActions();
      await repo.addPlanItem(RecoveryPlanKind.reason, 'عشان أبطل إحساس الذنب');

      final plan = await repo.watchPlan().first;
      expect(
        plan.where((p) => p.kind == RecoveryPlanKind.action),
        hasLength(builtinActionKeys.length),
      );
      expect(plan.where((p) => p.kind == RecoveryPlanKind.reason), hasLength(1));
      expect(plan.first.builtin, isTrue);
    });

    test('an action counts uses, and how often it helped', () async {
      await repo.ensureBuiltinActions();
      final action = (await repo.watchPlan().first).first;

      await repo.markActionUsed(action.id);
      await repo.markActionUsed(action.id, helped: true, countUse: false);

      final updated = (await repo.watchPlan().first).first;
      expect(updated.timesUsed, 1);
      expect(updated.timesHelped, 1);
      expect(updated.helpRate, 1);
    });

    test('checklist steps are stored and read back', () async {
      await repo.setStepDone('step_grayscale', true);
      expect(await repo.watchDoneSteps().first, {'step_grayscale'});

      await repo.setStepDone('step_grayscale', false);
      expect(await repo.watchDoneSteps().first, isEmpty);
    });
  });
}
