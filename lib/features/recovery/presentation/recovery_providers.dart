import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/recovery_reminder_scheduler.dart';
import '../data/recovery_repository.dart';
import '../domain/recovery.dart';

final recoveryRepositoryProvider = Provider<RecoveryRepository>(
  (ref) => RecoveryRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Seeds the built-in replacement actions once, so the plan is never empty.
final recoveryBootstrapProvider = FutureProvider<void>(
  (ref) => ref.watch(recoveryRepositoryProvider).ensureBuiltinActions(),
);

final recoveryEventsProvider = StreamProvider<List<RecoveryEvent>>(
  (ref) => ref.watch(recoveryRepositoryProvider).watchEvents(),
);

/// Streak, patterns and counts, recomputed from the log.
final recoveryStatsProvider = Provider<RecoveryStats>((ref) {
  final events = ref.watch(recoveryEventsProvider).value ?? const <RecoveryEvent>[];
  return computeRecoveryStats(events: events, today: ref.watch(todayProvider));
});

final recoveryPlanProvider = StreamProvider<List<RecoveryPlanItem>>(
  (ref) => ref.watch(recoveryRepositoryProvider).watchPlan(),
);

/// The reasons he wrote, in his order.
final recoveryReasonsProvider = Provider<List<RecoveryPlanItem>>(
  (ref) => [
    for (final item in ref.watch(recoveryPlanProvider).value ?? const <RecoveryPlanItem>[])
      if (item.kind == RecoveryPlanKind.reason) item,
  ],
);

/// Replacement actions, the ones that actually helped him first.
final recoveryActionsProvider = Provider<List<RecoveryPlanItem>>((ref) {
  final actions = [
    for (final item in ref.watch(recoveryPlanProvider).value ?? const <RecoveryPlanItem>[])
      if (item.kind == RecoveryPlanKind.action) item,
  ];
  actions.sort((a, b) {
    final byHelp = b.helpRate.compareTo(a.helpRate);
    if (byHelp != 0) return byHelp;
    return a.sortOrder.compareTo(b.sortOrder);
  });
  return actions;
});

final recoveryStepsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(recoveryRepositoryProvider).watchDoneSteps(),
);

final recoveryReminderControllerProvider =
    Provider<RecoveryReminderController>(RecoveryReminderController.new);

/// Rebuilds the daily nudge from the current settings and log.
class RecoveryReminderController {
  RecoveryReminderController(this._ref);

  final Ref _ref;

  RecoveryReminderScheduler get _scheduler => RecoveryReminderScheduler(
    _ref.read(notificationGatewayProvider),
    isEnabled: () => _ref.read(settingsProvider).recoveryNightReminder,
    l10n: () => _ref.read(l10nProvider),
  );

  Future<void> resync() async {
    final settings = _ref.read(settingsProvider);
    final minutes = reminderMinuteFor(
      _ref.read(recoveryStatsProvider),
      fallbackMinutes: settings.recoveryReminderMinutes,
    );
    await _scheduler.sync(minutesOfDay: minutes);
  }

  Future<void> cancel() => _scheduler.cancel();
}
