import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/drift_task_repository.dart';
import '../data/task_reminder_scheduler.dart';
import '../domain/task.dart';
import '../domain/task_filters.dart';
import '../domain/task_repository.dart';
import 'task_controller.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => DriftTaskRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final taskReminderSchedulerProvider = Provider<TaskReminderScheduler>(
  (ref) => TaskReminderScheduler(
    ref.watch(notificationGatewayProvider),
    // Read lazily so the scheduler always sees the latest settings.
    isEnabled: () => ref.read(settingsProvider).taskReminders,
    l10n: () => ref.read(l10nProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Actions on tasks (add, complete, delete…).
final taskControllerProvider = Provider<TaskController>(
  (ref) => TaskController(
    ref.watch(taskRepositoryProvider),
    ref.watch(taskReminderSchedulerProvider),
    ref.watch(clockProvider),
  ),
);

/// Live list of every open task. The view providers below slice it up.
final openTasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchOpen(),
);

/// Live list of completed tasks, newest first.
final completedTasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchCompleted(),
);

/// Open tasks due today or overdue.
final todayTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(openTasksProvider)
      .whenData((open) => TaskFilters.today(open, today));
});

/// Today's top three picks.
final topTodayProvider = Provider<List<Task>>((ref) {
  final today = ref.watch(todayProvider);
  final open = ref.watch(openTasksProvider).value ?? const <Task>[];
  return open.where((t) => isTopOn(t, today)).toList();
});

/// Tasks marked "not today": due today or overdue but deferred for today.
final deferredTodayProvider = Provider<List<Task>>((ref) {
  final today = ref.watch(todayProvider);
  final open = ref.watch(openTasksProvider).value ?? const <Task>[];
  final day = dateOnly(today);
  return open.where((t) {
    if (!isDeferredOn(t, day)) return false;
    final due = t.dueDay;
    return due != null && !due.isAfter(day);
  }).toList();
});

/// Open tasks due after today, followed by undated ones.
final upcomingTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(openTasksProvider)
      .whenData((open) => TaskFilters.upcoming(open, today));
});

/// Tasks that were ticked off today.
final completedTodayProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(completedTasksProvider)
      .whenData((done) => TaskFilters.completedOn(done, today));
});
