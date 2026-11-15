import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/time/streaks.dart';
import '../../../core/utils/ids.dart';
import '../../adhkar/domain/dhikr.dart';
import '../../adhkar/presentation/adhkar_providers.dart';
import '../../gym/presentation/gym_providers.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../../prayer/domain/prayer.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../quran/presentation/quran_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../stats/presentation/stats_providers.dart';
import '../../study/presentation/study_providers.dart';
import '../data/growth_repository.dart';
import '../data/revision_repository.dart';
import '../domain/badges.dart';
import '../domain/challenges.dart';
import '../domain/revision.dart';

final growthRepositoryProvider = Provider<GrowthRepository>(
  (ref) => GrowthRepository(ref.watch(appDatabaseProvider)),
);

final growthTotalsProvider = StreamProvider<GrowthTotals>(
  (ref) => ref.watch(growthRepositoryProvider).watchTotals(),
);

/// The streaks shown across the app, all counted over the whole history.
enum StreakKind { prayers, study, quran, adhkar, gym, habits, goodDays }

final streaksProvider = Provider<Map<StreakKind, Streak>>((ref) {
  final today = ref.watch(todayProvider);
  final totals = ref.watch(growthTotalsProvider).value ?? const GrowthTotals();
  final habits = ref.watch(habitOverviewsProvider).value ?? const [];
  final scores = ref.watch(scoreHistoryProvider);
  var habitCurrent = 0;
  var habitBest = 0;
  for (final h in habits) {
    if (!h.habit.isGood) continue;
    if (h.stats.currentStreak > habitCurrent) habitCurrent = h.stats.currentStreak;
    if (h.stats.bestStreak > habitBest) habitBest = h.stats.bestStreak;
  }
  return {
    StreakKind.prayers: dailyStreak(totals.prayerFullDays, today),
    StreakKind.study: dailyStreak(totals.studyDays, today),
    StreakKind.quran: dailyStreak(totals.quranDays, today),
    StreakKind.adhkar: dailyStreak(totals.adhkarFullDays, today),
    StreakKind.gym: weeklyStreak(totals.workoutDays, today),
    StreakKind.habits: Streak(current: habitCurrent, best: habitBest),
    // Days with a life score of 70% or more.
    StreakKind.goodDays: dailyStreak(
      [
        for (final MapEntry(:key, :value) in scores.entries)
          if (value >= 70) key,
      ],
      today,
    ),
  };
});

/// Every badge with the user's current value.
final badgesProvider = Provider<List<BadgeProgress>>((ref) {
  final totals = ref.watch(growthTotalsProvider).value ?? const GrowthTotals();
  final streaks = ref.watch(streaksProvider);
  final challenges = ref.watch(challengeProvider).completedWeeks.length;
  int best(StreakKind k) => streaks[k]!.best;
  return [
    BadgeProgress(BadgeKind.prayerStreak, best(StreakKind.prayers)),
    BadgeProgress(BadgeKind.prayersOnTime, totals.prayersOnTime),
    BadgeProgress(BadgeKind.congregation, totals.prayersInCongregation),
    BadgeProgress(BadgeKind.khatmas, totals.khatmas),
    BadgeProgress(BadgeKind.studyHours, totals.studyMinutes ~/ 60),
    BadgeProgress(BadgeKind.studyStreak, best(StreakKind.study)),
    BadgeProgress(BadgeKind.workouts, totals.workouts),
    BadgeProgress(BadgeKind.gymWeeks, best(StreakKind.gym)),
    BadgeProgress(BadgeKind.adhkarStreak, best(StreakKind.adhkar)),
    BadgeProgress(BadgeKind.habitStreak, best(StreakKind.habits)),
    BadgeProgress(BadgeKind.tasksDone, totals.tasksDone),
    BadgeProgress(BadgeKind.challenges, challenges),
  ];
});

// ── Weekly challenge ──────────────────────────────────────────────────────

class ChallengeState {
  const ChallengeState({
    required this.weekStart,
    required this.kind,
    required this.accepted,
    required this.skips,
    required this.completedWeeks,
  });

  final DateTime weekStart;
  final ChallengeKind kind;
  final bool accepted;
  final int skips;

  /// Week keys of every challenge ever completed.
  final Set<String> completedWeeks;

  bool get completedThisWeek => completedWeeks.contains(dayKey(weekStart));
}

final challengeProvider = NotifierProvider<ChallengeNotifier, ChallengeState>(
  ChallengeNotifier.new,
);

class ChallengeNotifier extends Notifier<ChallengeState> {
  static const String _key = 'weekly_challenge';

  @override
  ChallengeState build() {
    final week = startOfWeek(ref.watch(todayProvider));
    final prefs = ref.watch(sharedPreferencesProvider);
    var accepted = false;
    var skips = 0;
    var completed = <String>{};
    try {
      final raw = prefs.getString(_key);
      if (raw != null) {
        final json = jsonDecode(raw) as Map<String, Object?>;
        completed = {...(json['completed'] as List? ?? const []).cast<String>()};
        if (json['week'] == dayKey(week)) {
          accepted = json['accepted'] == true;
          skips = (json['skips'] as num?)?.toInt() ?? 0;
        }
      }
    } on Object {
      // A corrupt value just means starting fresh.
    }
    return ChallengeState(
      weekStart: week,
      kind: ChallengeKind.suggestedFor(week, skips: skips),
      accepted: accepted,
      skips: skips,
      completedWeeks: completed,
    );
  }

  Future<void> _save(ChallengeState next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          _key,
          jsonEncode({
            'week': dayKey(next.weekStart),
            'accepted': next.accepted,
            'skips': next.skips,
            'completed': next.completedWeeks.toList(),
          }),
        );
  }

  Future<void> accept() => _save(
    ChallengeState(
      weekStart: state.weekStart,
      kind: state.kind,
      accepted: true,
      skips: state.skips,
      completedWeeks: state.completedWeeks,
    ),
  );

  /// Suggests a different challenge for this week.
  Future<void> another() => _save(
    ChallengeState(
      weekStart: state.weekStart,
      kind: ChallengeKind.suggestedFor(state.weekStart, skips: state.skips + 1),
      accepted: false,
      skips: state.skips + 1,
      completedWeeks: state.completedWeeks,
    ),
  );

  Future<void> markCompleted() async {
    if (state.completedThisWeek) return;
    await _save(
      ChallengeState(
        weekStart: state.weekStart,
        kind: state.kind,
        accepted: state.accepted,
        skips: state.skips,
        completedWeeks: {...state.completedWeeks, dayKey(state.weekStart)},
      ),
    );
  }
}

/// Progress on this week's challenge, as a count towards its target.
final challengeProgressProvider = Provider<int>((ref) {
  final state = ref.watch(challengeProvider);
  final today = ref.watch(todayProvider);
  final week = [
    for (var d = state.weekStart; !d.isAfter(today); d = addDays(d, 1)) d,
  ];
  bool inWeek(DateTime d) =>
      !d.isBefore(state.weekStart) && !d.isAfter(today);

  switch (state.kind) {
    case ChallengeKind.fiveOnTimeDays:
    case ChallengeKind.fajrEveryDay:
    case ChallengeKind.congregation:
      final history = ref.watch(prayerHistoryProvider).value ?? const {};
      if (state.kind == ChallengeKind.congregation) {
        return week.fold(
          0,
          (sum, d) =>
              sum +
              history
                  .on(d)
                  .values
                  .where((r) => r.isPrayed && r.inCongregation)
                  .length,
        );
      }
      if (state.kind == ChallengeKind.fajrEveryDay) {
        return week
            .where(
              (d) =>
                  history.recordOf(d, Prayer.fajr)?.status ==
                  PrayerStatus.onTime,
            )
            .length;
      }
      return week
          .where(
            (d) =>
                history.on(d).values.where((r) => r.status == PrayerStatus.onTime).length >=
                5,
          )
          .length;
    case ChallengeKind.quranPages:
      return (ref.watch(quranReadingsProvider).value ?? const [])
          .where((r) => inWeek(r.day))
          .fold(0, (sum, r) => sum + r.pages);
    case ChallengeKind.studyMinutes:
      return ref.watch(studyStatsProvider).minutesThisWeek;
    case ChallengeKind.workouts:
      return ref.watch(gymStatsProvider).workoutsThisWeek;
    case ChallengeKind.adhkarDays:
      final done = ref.watch(adhkarDoneProvider).value ?? const {};
      return week.where((d) {
        final day = done[dayKey(d)] ?? const {};
        return day.contains(AdhkarCategory.morning) &&
            day.contains(AdhkarCategory.evening);
      }).length;
    case ChallengeKind.waterDays:
      final target = ref.watch(
        settingsProvider.select((s) => s.waterTargetGlasses),
      );
      final logs = ref.watch(dayLogsProvider).value ?? const {};
      return week
          .where(
            (d) => (logs[dayKey(d)]?.waterGlasses ?? 0) >= (target == 0 ? 8 : target),
          )
          .length;
    case ChallengeKind.sleepNights:
      final logs = ref.watch(dayLogsProvider).value ?? const {};
      return week
          .where((d) => (logs[dayKey(d)]?.sleepHours ?? 0) >= 7)
          .length;
  }
});

// ── Spaced revision ───────────────────────────────────────────────────────

final revisionRepositoryProvider = Provider<RevisionRepository>(
  (ref) => RevisionRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final revisionTopicsProvider = StreamProvider<List<RevisionTopic>>(
  (ref) => ref.watch(revisionRepositoryProvider).watchTopics(),
);

/// Topics due for review today (including overdue ones).
final dueRevisionsProvider = Provider<List<RevisionTopic>>((ref) {
  final today = ref.watch(todayProvider);
  return [
    for (final t in ref.watch(revisionTopicsProvider).value ?? const <RevisionTopic>[])
      if (t.isDueOn(today)) t,
  ];
});

final revisionActionsProvider = Provider<RevisionActions>(RevisionActions.new);

class RevisionActions {
  RevisionActions(this._ref);

  final Ref _ref;

  Future<void> add({required String title, String? subjectId}) {
    final now = _ref.read(clockProvider)();
    return _ref
        .read(revisionRepositoryProvider)
        .save(
          RevisionTopic(
            id: newId(),
            title: title,
            subjectId: subjectId,
            studiedOn: dateOnly(now),
            nextReview: RevisionTopic.firstReview(now),
            createdAt: now,
          ),
        );
  }

  Future<void> reviewed(RevisionTopic topic) => _ref
      .read(revisionRepositoryProvider)
      .save(topic.reviewedOn(_ref.read(todayProvider)));

  Future<void> delete(String id) =>
      _ref.read(revisionRepositoryProvider).delete(id);
}
