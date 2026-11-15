import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../data/drift_quran_repository.dart';
import '../domain/quran_index.dart';
import '../domain/quran_reading.dart';
import '../domain/quran_repository.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => DriftQuranRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final quranReadingsProvider = StreamProvider<List<QuranReading>>(
  (ref) => ref.watch(quranRepositoryProvider).watchReadings(),
);

final quranProgressProvider = Provider<QuranProgress>((ref) {
  final readings = ref.watch(quranReadingsProvider).value ?? const [];
  return QuranProgress.from(readings, ref.watch(todayProvider));
});

/// Logs pages [fromPage]…[toPage] as read today. A range running past the
/// last page wraps round to the start of a new khatma, as two readings.
Future<void> logQuranReading(Ref ref, int fromPage, int toPage) async {
  final repository = ref.read(quranRepositoryProvider);
  final now = ref.read(clockProvider)();
  final today = dateOnly(now);
  final from = clampPage(fromPage);
  if (toPage <= quranPages) {
    await repository.add(
      QuranReading(
        id: newId(),
        day: today,
        fromPage: from,
        toPage: clampPage(toPage).clamp(from, quranPages),
        createdAt: now,
      ),
    );
    return;
  }
  await repository.add(
    QuranReading(
      id: newId(),
      day: today,
      fromPage: from,
      toPage: quranPages,
      createdAt: now,
    ),
  );
  await repository.add(
    QuranReading(
      id: newId(),
      day: today,
      fromPage: 1,
      toPage: clampPage(toPage - quranPages),
      // Keeps the order: the wrapped part counts as the later reading.
      createdAt: now.add(const Duration(milliseconds: 1)),
    ),
  );
}

/// Widget-friendly wrapper around [logQuranReading].
final quranActionsProvider = Provider<QuranActions>(QuranActions.new);

class QuranActions {
  QuranActions(this._ref);

  final Ref _ref;

  Future<void> log(int fromPage, int toPage) =>
      logQuranReading(_ref, fromPage, toPage);

  Future<void> delete(String id) =>
      _ref.read(quranRepositoryProvider).delete(id);
}
