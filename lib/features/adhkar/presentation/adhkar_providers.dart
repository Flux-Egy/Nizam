import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../data/adhkar_content.dart';
import '../data/drift_adhkar_repository.dart';
import '../domain/adhkar_repository.dart';
import '../domain/dhikr.dart';

final adhkarRepositoryProvider = Provider<AdhkarRepository>(
  (ref) => DriftAdhkarRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Collections finished over the last week.
final adhkarDoneProvider = StreamProvider<AdhkarDone>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(adhkarRepositoryProvider)
      .watchDone(since: addDays(today, -7));
});

/// The collections finished today.
final adhkarDoneTodayProvider = Provider<Set<AdhkarCategory>>((ref) {
  final today = ref.watch(todayProvider);
  final done = ref.watch(adhkarDoneProvider).value ?? const {};
  return done[dayKey(today)] ?? const {};
});

/// Today's tap counts: category → one count per dhikr.
///
/// Kept in memory (not in the database) so leaving a collection half-way
/// and coming back keeps the place; it starts over the next day.
final adhkarCountsProvider =
    NotifierProvider<AdhkarCounts, Map<AdhkarCategory, List<int>>>(
      AdhkarCounts.new,
    );

class AdhkarCounts extends Notifier<Map<AdhkarCategory, List<int>>> {
  @override
  Map<AdhkarCategory, List<int>> build() {
    ref.watch(todayProvider);
    return const {};
  }

  List<int> of(AdhkarCategory category) =>
      state[category] ??
      List.filled(bundledAdhkar[category]!.length, 0);

  /// Counts one repetition of dhikr [index]. When it completes the whole
  /// collection, the collection is logged as done for today. Returns true
  /// in that case.
  Future<bool> tap(AdhkarCategory category, int index) async {
    final list = bundledAdhkar[category]!;
    final counts = [...of(category)];
    if (counts[index] >= list[index].count) return false;
    counts[index]++;
    state = {...state, category: counts};

    final finished = [
      for (var i = 0; i < list.length; i++) counts[i] >= list[i].count,
    ].every((done) => done);
    if (finished) {
      await ref
          .read(adhkarRepositoryProvider)
          .setDone(ref.read(todayProvider), category, true);
    }
    return finished;
  }

  /// Starts the collection over (does not un-log it).
  void reset(AdhkarCategory category) =>
      state = {...state, category: List.filled(of(category).length, 0)};
}

/// Text and icon for each collection.
extension AdhkarCategoryUi on AdhkarCategory {
  String label(AppLocalizations l10n) => switch (this) {
    AdhkarCategory.morning => l10n.adhkarMorning,
    AdhkarCategory.evening => l10n.adhkarEvening,
    AdhkarCategory.afterPrayer => l10n.adhkarAfterPrayer,
    AdhkarCategory.sleep => l10n.adhkarSleep,
  };

  IconData get icon => switch (this) {
    AdhkarCategory.morning => Icons.wb_sunny_rounded,
    AdhkarCategory.evening => Icons.wb_twilight_rounded,
    AdhkarCategory.afterPrayer => Icons.mosque_rounded,
    AdhkarCategory.sleep => Icons.bedtime_rounded,
  };
}
