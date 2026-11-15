import '../../../core/time/day.dart';
import 'quran_index.dart';

/// A stretch of the mushaf read in one sitting.
class QuranReading {
  const QuranReading({
    required this.id,
    required this.day,
    required this.fromPage,
    required this.toPage,
    required this.createdAt,
  });

  final String id;

  /// Local midnight of the day it was read.
  final DateTime day;

  /// First and last page, inclusive (1–604, [toPage] ≥ [fromPage]).
  final int fromPage;
  final int toPage;
  final DateTime createdAt;

  int get pages => toPage - fromPage + 1;

  /// This reading reached the last page: a khatma was completed.
  bool get completesKhatma => toPage == quranPages;
}

/// Summary of all readings, for the Quran card and screen.
class QuranProgress {
  const QuranProgress({
    required this.nextPage,
    required this.pagesToday,
    required this.khatmas,
    required this.streak,
  });

  /// Where to continue: the page after the latest reading (1 after a
  /// khatma or before any reading).
  final int nextPage;

  final int pagesToday;

  /// Completed khatmas.
  final int khatmas;

  /// Consecutive days, up to today (or yesterday if nothing yet today),
  /// with some reading.
  final int streak;

  /// How far through the current khatma, 0–1.
  double get khatmaFraction => (nextPage - 1) / quranPages;

  static QuranProgress from(List<QuranReading> readings, DateTime today) {
    final sorted = [...readings]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final last = sorted.lastOrNull;
    final nextPage = last == null || last.toPage >= quranPages
        ? 1
        : last.toPage + 1;

    final days = {for (final r in sorted) dayKey(r.day)};
    var pagesToday = 0;
    for (final r in sorted) {
      if (isSameDay(r.day, today)) pagesToday += r.pages;
    }

    var cursor = days.contains(dayKey(today)) ? today : addDays(today, -1);
    var streak = 0;
    while (days.contains(dayKey(cursor))) {
      streak++;
      cursor = addDays(cursor, -1);
    }

    return QuranProgress(
      nextPage: nextPage,
      pagesToday: pagesToday,
      khatmas: sorted.where((r) => r.completesKhatma).length,
      streak: streak,
    );
  }
}

/// Days needed to finish the whole mushaf at [pagesPerDay].
int daysPerKhatma(int pagesPerDay) =>
    pagesPerDay <= 0 ? 0 : (quranPages / pagesPerDay).ceil();
