import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/features/quran/domain/quran_index.dart';
import 'package:nizam/features/quran/domain/quran_reading.dart';
import 'package:nizam/features/quran/presentation/quran_providers.dart';

import '../support/test_database.dart';

void main() {
  group('mushaf index', () {
    test('has 114 surahs and 30 ajza in page order', () {
      expect(surahs, hasLength(114));
      expect(surahs.first.nameAr, 'الفاتحة');
      expect(surahs.last.nameEn, 'An-Nas');
      expect(juzStartPages, hasLength(30));
      for (var i = 1; i < surahs.length; i++) {
        expect(surahs[i].startPage, greaterThanOrEqualTo(surahs[i - 1].startPage));
      }
    });

    test('finds the surah and juz of a page', () {
      expect(surahOfPage(1).nameEn, 'Al-Fatihah');
      expect(surahOfPage(49).nameEn, 'Al-Baqarah');
      expect(surahOfPage(293).nameEn, 'Al-Kahf');
      expect(surahOfPage(604).nameEn, 'Al-Ikhlas');
      expect(juzOfPage(1), 1);
      expect(juzOfPage(21), 1);
      expect(juzOfPage(22), 2);
      expect(juzOfPage(604), 30);
      expect(juzOfPage(9999), 30);
    });

    test('days per khatma', () {
      expect(daysPerKhatma(20), 31);
      expect(daysPerKhatma(4), 151);
      expect(daysPerKhatma(0), 0);
    });
  });

  group('QuranProgress', () {
    final today = DateTime(2026, 1, 14);
    QuranReading reading(int back, int from, int to, {int order = 0}) =>
        QuranReading(
          id: '$back-$from',
          day: DateTime(2026, 1, 14 - back),
          fromPage: from,
          toPage: to,
          createdAt: DateTime(2026, 1, 14 - back, 8, order),
        );

    test('starts at page 1 with nothing read', () {
      final p = QuranProgress.from(const [], today);
      expect(p.nextPage, 1);
      expect(p.pagesToday, 0);
      expect(p.streak, 0);
      expect(p.khatmas, 0);
    });

    test('continues after the latest reading and counts the streak', () {
      final p = QuranProgress.from([
        reading(2, 1, 4),
        reading(1, 5, 8),
        reading(0, 9, 10),
        reading(0, 11, 12, order: 1),
      ], today);
      expect(p.nextPage, 13);
      expect(p.pagesToday, 4);
      expect(p.streak, 3);
    });

    test('a streak still counts yesterday before reading today', () {
      final p = QuranProgress.from([reading(2, 1, 4), reading(1, 5, 8)], today);
      expect(p.streak, 2);
    });

    test('reaching the last page completes a khatma and starts over', () {
      final p = QuranProgress.from([reading(0, 600, 604)], today);
      expect(p.khatmas, 1);
      expect(p.nextPage, 1);
    });
  });

  test('a range past the last page wraps into a new khatma', () async {
    final db = createTestDatabase();
    final now = DateTime(2026, 1, 14, 21);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await container.read(quranActionsProvider).log(600, 607);
    final readings = await container
        .read(quranRepositoryProvider)
        .watchReadings()
        .first;
    expect(
      [for (final r in readings) (r.fromPage, r.toPage)],
      [(600, 604), (1, 3)],
    );
    final progress = QuranProgress.from(readings, DateTime(2026, 1, 14));
    expect(progress.khatmas, 1);
    expect(progress.nextPage, 4);
    expect(progress.pagesToday, 8);
  });
}
