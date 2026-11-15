import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/prayer/data/drift_prayer_repository.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPrayerRepository repository;
  final now = DateTime(2026, 1, 14, 9);
  final today = DateTime(2026, 1, 14);
  final yesterday = DateTime(2026, 1, 13);

  setUp(() {
    db = createTestDatabase();
    repository = DriftPrayerRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  Future<PrayerHistory> history({DateTime? since}) =>
      repository.watchHistory(since: since ?? DateTime(2026)).first;

  test('logs a prayer and reads it back', () async {
    await repository.setRecord(
      today,
      Prayer.fajr,
      const PrayerRecord(status: PrayerStatus.onTime, inCongregation: true),
    );
    final logged = await history();
    expect(
      logged.recordOf(today, Prayer.fajr),
      const PrayerRecord(status: PrayerStatus.onTime, inCongregation: true),
    );
    expect(logged.recordOf(today, Prayer.dhuhr), isNull);
  });

  test('logging again replaces the record in the same row', () async {
    await repository.setRecord(
      today,
      Prayer.asr,
      const PrayerRecord(status: PrayerStatus.missed),
    );
    await repository.setRecord(
      today,
      Prayer.asr,
      const PrayerRecord(status: PrayerStatus.late),
    );
    expect(
      (await history()).recordOf(today, Prayer.asr)?.status,
      PrayerStatus.late,
    );
    final rows = await db.select(db.prayerLogs).get();
    expect(rows.single.id, 'asr_2026-01-14');
  });

  test('clearing leaves a tombstone, and logging again revives it', () async {
    const record = PrayerRecord(status: PrayerStatus.onTime);
    await repository.setRecord(today, Prayer.isha, record);
    await repository.setRecord(today, Prayer.isha, null);
    expect((await history()).recordOf(today, Prayer.isha), isNull);
    final row = (await db.select(db.prayerLogs).get()).single;
    expect(row.deletedAt, isNotNull);
    expect(row.isDirty, isTrue);

    await repository.setRecord(today, Prayer.isha, record);
    expect((await history()).recordOf(today, Prayer.isha), record);
  });

  test('history starts at the given day', () async {
    const record = PrayerRecord(status: PrayerStatus.onTime);
    await repository.setRecord(yesterday, Prayer.fajr, record);
    await repository.setRecord(today, Prayer.fajr, record);
    final recent = await history(since: today);
    expect(recent.keys, ['2026-01-14']);
  });
}
