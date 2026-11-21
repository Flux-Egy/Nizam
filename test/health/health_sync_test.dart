import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/platform/health_platform.dart';
import 'package:nizam/features/health/data/health_repository.dart';
import 'package:nizam/features/health/data/health_sync.dart';
import 'package:nizam/features/health/domain/health.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_health.dart';
import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 18);
  final today = DateTime(2026, 1, 14);
  late AppDatabase db;
  late HealthRepository repo;
  late FakeHealthPlatform platform;
  late HealthSync sync;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = createTestDatabase();
    repo = HealthRepository(db, clock: () => now);
    platform = FakeHealthPlatform();
    sync = HealthSync(
      platform: platform,
      repository: repo,
      prefs: await SharedPreferences.getInstance(),
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  group('Health Connect', () {
    test('daily totals are stored and a later sync replaces them', () async {
      platform.days = const [
        HealthDayData(
          date: '2026-01-13',
          steps: 9200,
          distanceM: 6900,
          activeKcal: 310,
          restingHr: 61,
        ),
        HealthDayData(date: '2026-01-14', steps: 4100),
      ];
      final result = await sync.sync(StepSource.healthConnect);
      expect(result.ok, isTrue);
      expect(result.days, 2);
      expect(sync.lastSync, now);

      final yesterday = await repo.healthDay(DateTime(2026, 1, 13));
      expect(yesterday!.steps, 9200);
      expect(yesterday.distanceM, 6900);
      expect(yesterday.activeKcal, 310);
      expect(yesterday.restingHr, 61);
      expect(yesterday.source, 'health_connect');

      platform.days = const [HealthDayData(date: '2026-01-14', steps: 7300)];
      await sync.sync(StepSource.healthConnect);
      expect((await repo.healthDay(today))!.steps, 7300);
      expect(await db.select(db.healthDays).get(), hasLength(2));
    });

    test('a watch\'s sleep fills empty nights only', () async {
      // The user logged last night by hand; the night before is empty.
      await repo.saveDayLog(
        DayLog(day: today, bedtimeMinutes: 23 * 60, wakeMinutes: 6 * 60),
      );
      platform.sleeps = [
        SleepData(start: DateTime(2026, 1, 13, 0, 30), end: DateTime(2026, 1, 13, 7, 45)),
        // A nap the same day: shorter, so ignored.
        SleepData(start: DateTime(2026, 1, 13, 15), end: DateTime(2026, 1, 13, 15, 40)),
        SleepData(start: DateTime(2026, 1, 13, 22), end: DateTime(2026, 1, 14, 5)),
      ];
      final result = await sync.sync(StepSource.healthConnect);
      expect(result.sleeps, 1);

      final logs = await repo.watchDayLogs(since: DateTime(2026, 1, 1)).first;
      expect(logs['2026-01-13']!.bedtimeMinutes, 30);
      expect(logs['2026-01-13']!.wakeMinutes, 7 * 60 + 45);
      // Never overwritten.
      expect(logs['2026-01-14']!.bedtimeMinutes, 23 * 60);
      expect(logs['2026-01-14']!.wakeMinutes, 6 * 60);
    });

    test('weigh-ins are added on days without one', () async {
      await repo.logWeight(today, 80);
      platform.weights = [
        WeightData(time: DateTime(2026, 1, 12, 7), kg: 81.4),
        WeightData(time: DateTime(2026, 1, 12, 21), kg: 81.9),
        WeightData(time: DateTime(2026, 1, 14, 7), kg: 79.5),
      ];
      final result = await sync.sync(StepSource.healthConnect);
      expect(result.weights, 1);

      final weights = await repo.watchWeights().first;
      final byDay = {for (final w in weights) w.day: w.weightKg};
      // The latest of the day.
      expect(byDay[DateTime(2026, 1, 12)], 81.9);
      // The user's own weigh-in is kept.
      expect(byDay[today], 80);
    });

    test('nothing happens without Health Connect', () async {
      platform.healthStatus = HealthConnectStatus.unavailable;
      platform.days = const [HealthDayData(date: '2026-01-14', steps: 500)];
      final result = await sync.sync(StepSource.healthConnect);
      expect(result.ok, isFalse);
      expect(sync.lastSync, isNull);
      expect(await repo.healthDay(today), isNull);
    });
  });

  group('step sensor', () {
    test('counts the steps between readings', () async {
      platform.sensorTotal = 120000;
      await sync.sync(StepSource.sensor);
      // The first reading only sets the starting point.
      expect((await repo.healthDay(today))!.steps, 0);

      platform.sensorTotal = 121500;
      await sync.sync(StepSource.sensor);
      platform.sensorTotal = 122000;
      await sync.sync(StepSource.sensor);
      final day = await repo.healthDay(today);
      expect(day!.steps, 2000);
      expect(day.distanceM, 1500);
      expect(day.source, 'sensor');
    });

    test('after a reboot the counter starts again from zero', () async {
      platform.sensorTotal = 50000;
      await sync.sync(StepSource.sensor);
      platform.sensorTotal = 800;
      await sync.sync(StepSource.sensor);
      expect((await repo.healthDay(today))!.steps, 800);
    });

    test('leaves a Health Connect day alone', () async {
      await repo.saveHealthDay(
        HealthDay(day: today, steps: 6000, source: 'health_connect'),
      );
      platform.sensorTotal = 1000;
      await sync.sync(StepSource.sensor);
      platform.sensorTotal = 3000;
      await sync.sync(StepSource.sensor);
      expect((await repo.healthDay(today))!.steps, 6000);
    });

    test('no sensor reading is not a sync', () async {
      platform.sensorTotal = null;
      expect((await sync.sync(StepSource.sensor)).ok, isFalse);
    });
  });
}
