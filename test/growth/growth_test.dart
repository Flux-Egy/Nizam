import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/core/time/streaks.dart';
import 'package:nizam/features/adhkar/data/drift_adhkar_repository.dart';
import 'package:nizam/features/adhkar/domain/dhikr.dart';
import 'package:nizam/features/growth/data/growth_repository.dart';
import 'package:nizam/features/growth/domain/badges.dart';
import 'package:nizam/features/growth/domain/challenges.dart';
import 'package:nizam/features/growth/domain/revision.dart';
import 'package:nizam/features/prayer/data/drift_prayer_repository.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';
import 'package:nizam/features/quran/data/drift_quran_repository.dart';
import 'package:nizam/features/quran/domain/quran_reading.dart';

import '../support/test_database.dart';

void main() {
  final today = DateTime(2026, 1, 14);
  List<String> lastDays(int n, {int from = 0}) => [
    for (var i = from; i < from + n; i++) dayKey(addDays(today, -i)),
  ];

  group('streaks have no upper limit', () {
    test('345 days in a row count as 345', () {
      final s = dailyStreak(lastDays(345), today);
      expect(s.current, 345);
      expect(s.best, 345);
    });

    test('today not done yet does not break the streak', () {
      expect(dailyStreak(lastDays(10, from: 1), today).current, 10);
    });

    test('a gap ends the current streak but the best one is kept', () {
      final s = dailyStreak([...lastDays(3), ...lastDays(50, from: 5)], today);
      expect(s.current, 3);
      expect(s.best, 50);
    });

    test('weekly streaks count weeks with enough days', () {
      // One workout a week for 20 weeks, the latest this week.
      final days = [
        for (var w = 0; w < 20; w++) dayKey(addDays(today, -7 * w)),
      ];
      expect(weeklyStreak(days, today).current, 20);
      expect(weeklyStreak(days, today, perWeek: 2).current, 0);
    });
  });

  group('badges', () {
    test('tiers then endless legend levels', () {
      const kind = BadgeKind.prayerStreak; // 3, 7, 30, 40, 100, 365 (+365)
      expect(const BadgeProgress(kind, 0).tier, BadgeTier.none);
      expect(const BadgeProgress(kind, 40).tier, BadgeTier.platinum);
      expect(const BadgeProgress(kind, 40).nextTarget, 100);

      const year = BadgeProgress(kind, 365);
      expect(year.tier, BadgeTier.legend);
      expect(year.legendLevel, 1);
      expect(year.nextTarget, 730);

      const three = BadgeProgress(kind, 1100);
      expect(three.legendLevel, 3);
      expect(three.nextTarget, 1460);
      expect(three.progress, closeTo((1100 - 1095) / 365, 1e-9));
    });
  });

  test('revision intervals: 1, 3, 7, 21, 60 days, counted from the review', () {
    final start = RevisionTopic(
      id: 'a',
      title: 'Chapter 1',
      studiedOn: today,
      nextReview: RevisionTopic.firstReview(today),
      createdAt: today,
    );
    expect(start.nextReview, DateTime(2026, 1, 15));
    expect(start.isDueOn(today), isFalse);

    // Reviewed two days late: the next one counts from the actual day.
    var topic = start.reviewedOn(DateTime(2026, 1, 17));
    expect(topic.nextReview, DateTime(2026, 1, 20));
    // Four more reviews (7, 21 and 60 days, then the last) and it is learnt.
    for (var i = 0; i < 3; i++) {
      topic = topic.reviewedOn(topic.nextReview!);
      expect(topic.isLearnt, isFalse);
    }
    topic = topic.reviewedOn(topic.nextReview!);
    expect(topic.stage, 5);
    expect(topic.isLearnt, isTrue);
  });

  test('challenges rotate week to week', () {
    final week = startOfWeek(today);
    final a = ChallengeKind.suggestedFor(week);
    final b = ChallengeKind.suggestedFor(addDays(week, 7));
    expect(a, isNot(b));
    expect(ChallengeKind.suggestedFor(week, skips: 1), isNot(a));
  });

  group('GrowthRepository (whole history)', () {
    late AppDatabase db;
    setUp(() => db = createTestDatabase());
    tearDown(() => db.close());

    test('totals across tables', () async {
      final now = DateTime(2026, 1, 14, 22);
      final prayers = DriftPrayerRepository(db, clock: () => now);
      // 400 full days of prayer, far beyond any recent-window limit.
      for (var i = 0; i < 400; i++) {
        final day = addDays(today, -i);
        for (final p in Prayer.values) {
          await prayers.setRecord(
            day,
            p,
            PrayerRecord(
              status: PrayerStatus.onTime,
              inCongregation: p == Prayer.fajr,
            ),
          );
        }
      }
      // A day with a missed prayer does not count as full.
      await prayers.setRecord(
        addDays(today, -500),
        Prayer.fajr,
        const PrayerRecord(status: PrayerStatus.missed),
      );

      final quran = DriftQuranRepository(db, clock: () => now);
      await quran.add(
        QuranReading(
          id: 'q',
          day: today,
          fromPage: 600,
          toPage: 604,
          createdAt: now,
        ),
      );
      final adhkar = DriftAdhkarRepository(db, clock: () => now);
      await adhkar.setDone(today, AdhkarCategory.morning, true);
      await adhkar.setDone(today, AdhkarCategory.evening, true);
      await adhkar.setDone(addDays(today, -1), AdhkarCategory.morning, true);

      final totals = await GrowthRepository(db).loadTotals();
      expect(totals.prayerFullDays, hasLength(400));
      expect(dailyStreak(totals.prayerFullDays, today).current, 400);
      expect(totals.prayersOnTime, 2000);
      expect(totals.prayersInCongregation, 400);
      expect(totals.quranPages, 5);
      expect(totals.khatmas, 1);
      expect(totals.adhkarFullDays, {'2026-01-14'});

      final month = await GrowthRepository(db).period(
        from: '2026-01-01',
        to: '2026-01-31',
        fromUtc: DateTime.utc(2026),
        toUtc: DateTime.utc(2026, 2),
      );
      expect(month.prayersLogged, 14 * 5);
      expect(month.prayersOnTime, 14 * 5);
      expect(month.quranPages, 5);
      expect(month.sleepHours, isNull);
    });
  });
}
