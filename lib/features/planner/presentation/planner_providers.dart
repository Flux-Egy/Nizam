import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../../growth/presentation/growth_providers.dart';
import '../../prayer/domain/prayer.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../quran/presentation/quran_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../study/presentation/study_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/task_providers.dart';
import '../domain/day_planner.dart';

/// "Now" for the planner, refreshed every five minutes so the plan keeps
/// moving forward through the day.
final plannerNowProvider = NotifierProvider<PlannerNow, DateTime>(
  PlannerNow.new,
);

class PlannerNow extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer(const Duration(minutes: 5), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
    return ref.watch(clockProvider)();
  }
}

/// Today's plan: prayers and timed tasks as anchors, with untimed tasks,
/// the rest of the study goal and the Quran wird fitted in between.
final dayPlanProvider = Provider<DayPlan>((ref) {
  final l10n = ref.watch(l10nProvider);
  final today = ref.watch(todayProvider);
  final now = ref.watch(plannerNowProvider);
  final settings = ref.watch(settingsProvider);
  final tasks = ref.watch(todayTasksProvider).value ?? const <Task>[];
  final times = ref.watch(todayPrayerTimesProvider);

  final fixed = <PlanItem>[
    if (times != null)
      for (final prayer in Prayer.values)
        PlanItem(
          kind: PlanKind.prayer,
          title: prayerName(l10n, prayer, today),
          start: times.of(prayer),
          // Wudu, the prayer and its adhkar.
          end: times.of(prayer).add(
            Duration(minutes: prayer == Prayer.maghrib ? 15 : 20),
          ),
        ),
    for (final task in tasks)
      if (task.hasDueTime && task.dueAt != null && isSameDay(task.dueAt!, today))
        PlanItem(
          kind: PlanKind.fixedTask,
          title: task.title,
          start: task.dueAt!,
          end: task.dueAt!.add(const Duration(minutes: 30)),
          refId: task.id,
        ),
  ];

  // Most important first: urgent & important, then important, then
  // urgent, then by priority.
  int rank(Task t) => (t.isImportant ? 0 : 2) + (t.isUrgent ? 0 : 1);
  final untimed = [
    for (final t in tasks)
      if (!t.hasDueTime || t.dueAt == null || !isSameDay(t.dueAt!, today)) t,
  ]..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : b.priority.index.compareTo(a.priority.index);
    });

  final studyLeft =
      settings.studyDailyMinutes - ref.watch(studyStatsProvider).minutesToday;
  final quranLeft =
      settings.quranDailyPages - ref.watch(quranProgressProvider).pagesToday;

  final flexible = <FlexibleItem>[
    for (final t in untimed.where((t) => t.isImportant))
      FlexibleItem(kind: PlanKind.task, title: t.title, minutes: 30, refId: t.id),
    if (studyLeft > 0)
      FlexibleItem(
        kind: PlanKind.study,
        title: l10n.planStudy,
        minutes: studyLeft,
      ),
    // Spaced revision: 15 minutes per topic due today.
    for (final topic in ref.watch(dueRevisionsProvider))
      FlexibleItem(
        kind: PlanKind.study,
        title: l10n.planRevision(topic.title),
        minutes: 15,
        refId: topic.id,
      ),
    if (quranLeft > 0)
      FlexibleItem(
        kind: PlanKind.quran,
        title: l10n.planQuran(quranLeft),
        // About two minutes a page.
        minutes: (quranLeft * 2).clamp(10, 120).toInt(),
      ),
    for (final t in untimed.where((t) => !t.isImportant))
      FlexibleItem(kind: PlanKind.task, title: t.title, minutes: 30, refId: t.id),
  ];

  return DayPlanner.plan(
    day: today,
    now: now,
    dayStartMinutes: settings.dayStartMinutes,
    dayEndMinutes: settings.dayEndMinutes,
    fixed: fixed,
    flexible: flexible,
    maxBlockMinutes: settings.focusMinutes.clamp(15, 120).toInt() + 25,
  );
});
