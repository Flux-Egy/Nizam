import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/features/adhkar/data/adhkar_content.dart';
import 'package:nizam/features/adhkar/data/drift_adhkar_repository.dart';
import 'package:nizam/features/adhkar/domain/dhikr.dart';
import 'package:nizam/features/adhkar/presentation/adhkar_providers.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 7);
  final today = DateTime(2026, 1, 14);

  test('every collection is well formed', () {
    for (final category in AdhkarCategory.values) {
      final list = bundledAdhkar[category];
      expect(list, isNotEmpty, reason: category.name);
      for (final dhikr in list!) {
        expect(dhikr.text.trim(), isNotEmpty);
        expect(dhikr.source.trim(), isNotEmpty, reason: dhikr.text);
        expect(dhikr.count, greaterThan(0));
      }
    }
  });

  group('DriftAdhkarRepository', () {
    late AppDatabase db;
    late DriftAdhkarRepository repository;

    setUp(() {
      db = createTestDatabase();
      repository = DriftAdhkarRepository(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('marks and unmarks a collection for a day', () async {
      await repository.setDone(today, AdhkarCategory.morning, true);
      await repository.setDone(today, AdhkarCategory.evening, true);
      var done = await repository.watchDone(since: today).first;
      expect(done['2026-01-14'], {
        AdhkarCategory.morning,
        AdhkarCategory.evening,
      });

      await repository.setDone(today, AdhkarCategory.morning, false);
      done = await repository.watchDone(since: today).first;
      expect(done['2026-01-14'], {AdhkarCategory.evening});
    });
  });

  group('AdhkarCounts', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = createTestDatabase();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('counts up to each dhikr\'s target and no further', () async {
      final counts = container.read(adhkarCountsProvider.notifier);
      const category = AdhkarCategory.afterPrayer;
      // "أستغفر الله" three times.
      for (var i = 0; i < 5; i++) {
        await counts.tap(category, 0);
      }
      expect(container.read(adhkarCountsProvider)[category]![0], 3);

      counts.reset(category);
      expect(container.read(adhkarCountsProvider)[category]![0], 0);
    });

    test('finishing every dhikr logs the collection for today', () async {
      final counts = container.read(adhkarCountsProvider.notifier);
      const category = AdhkarCategory.sleep;
      final list = bundledAdhkar[category]!;
      var finished = false;
      for (var i = 0; i < list.length; i++) {
        for (var n = 0; n < list[i].count; n++) {
          finished = await counts.tap(category, i);
        }
      }
      expect(finished, isTrue);
      final rows = await db.select(db.adhkarLogs).get();
      expect(rows.single.category, category);
      expect(rows.single.day, '2026-01-14');
    });
  });
}
