import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../quran/presentation/quran_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../tasks/presentation/task_providers.dart';
import '../data/quotes.dart';
import '../domain/daily_quote.dart';
import '../domain/life_score.dart';

/// Today's life score, recomputed whenever a task, habit or prayer changes,
/// and whenever a new prayer time begins.
final lifeScoreProvider = Provider<LifeScore>((ref) {
  final habits = ref.watch(habitOverviewsProvider).value ?? const [];
  // Only prayers whose time has come count, so the morning is not scored
  // against prayers that are still hours away.
  final prayers = (ref.watch(todayPrayersProvider) ?? const <PrayerSlot>[])
      .where((p) => p.hasStarted)
      .toList();
  // The Quran counts once a daily goal is set: pages read against it.
  final quranGoal = ref.watch(
    settingsProvider.select((s) => s.quranDailyPages),
  );
  final quranToday = quranGoal == 0
      ? 0
      : ref.watch(quranProgressProvider.select((p) => p.pagesToday));
  final openToday = ref.watch(todayTasksProvider).value ?? const [];
  final doneToday = ref.watch(completedTodayProvider).value ?? const [];

  final dueHabits = habits.where((h) => h.dueToday).toList();
  return LifeScore.from(
    habitsDone: dueHabits.where((h) => h.successToday).length,
    habitsTotal: dueHabits.length,
    tasksDone: doneToday.length,
    tasksTotal: doneToday.length + openToday.length,
    prayersDone: prayers.where((p) => p.isPrayed).length,
    prayersTotal: prayers.length,
    quranDone: quranToday.clamp(0, quranGoal),
    quranTotal: quranGoal,
  );
});

/// How many times the user tapped "another one" on the quote card today.
final quoteOffsetProvider = NotifierProvider<QuoteOffset, int>(QuoteOffset.new);

class QuoteOffset extends Notifier<int> {
  @override
  int build() {
    // Start over with the quote of the day when the date changes.
    ref.watch(todayProvider);
    return 0;
  }

  void next() => state++;
}

/// The quote currently shown on the Home screen.
final dailyQuoteProvider = Provider<DailyQuote>((ref) {
  final today = ref.watch(todayProvider);
  final offset = ref.watch(quoteOffsetProvider);
  return quoteForDay(bundledQuotes, today, offset: offset);
});
