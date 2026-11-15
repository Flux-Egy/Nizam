import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/day.dart';
import '../../stats/presentation/stats_providers.dart';
import '../data/growth_repository.dart';
import 'growth_providers.dart';

/// One month of numbers, with the month before for comparison.
class MonthReport {
  const MonthReport({
    required this.month,
    required this.current,
    required this.previous,
    required this.averageScore,
    required this.previousAverageScore,
    required this.bestDay,
  });

  /// The first day of the month.
  final DateTime month;
  final PeriodTotals current;
  final PeriodTotals previous;
  final int? averageScore;
  final int? previousAverageScore;

  /// The day with the highest life score, and that score.
  final (DateTime, int)? bestDay;
}

/// The "best version" report for the month starting on the given day.
final monthReportProvider = FutureProvider.family<MonthReport, DateTime>((
  ref,
  month,
) async {
  // Recompute when anything is logged.
  ref.watch(growthTotalsProvider);
  final repo = ref.watch(growthRepositoryProvider);
  final scores = ref.watch(scoreHistoryProvider);

  Future<PeriodTotals> load(DateTime first) {
    final last = DateTime(first.year, first.month + 1, 0);
    return repo.period(
      from: dayKey(first),
      to: dayKey(last),
      fromUtc: first.toUtc(),
      toUtc: DateTime(last.year, last.month, last.day, 23, 59, 59).toUtc(),
    );
  }

  int? average(DateTime first) {
    final prefix = dayKey(first).substring(0, 7);
    final values = [
      for (final MapEntry(:key, :value) in scores.entries)
        if (key.startsWith(prefix)) value,
    ];
    return values.isEmpty
        ? null
        : values.reduce((a, b) => a + b) ~/ values.length;
  }

  final previousMonth = DateTime(month.year, month.month - 1);
  final prefix = dayKey(month).substring(0, 7);
  (DateTime, int)? best;
  for (final MapEntry(:key, :value) in scores.entries) {
    if (!key.startsWith(prefix)) continue;
    if (best == null || value > best.$2) best = (parseDayKey(key), value);
  }

  return MonthReport(
    month: month,
    current: await load(month),
    previous: await load(previousMonth),
    averageScore: average(month),
    previousAverageScore: average(previousMonth),
    bestDay: best,
  );
});
