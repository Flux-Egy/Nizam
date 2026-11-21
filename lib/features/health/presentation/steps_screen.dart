import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/health_sync.dart';
import '../domain/health.dart';
import 'health_providers.dart';
import 'step_source_sheet.dart';

/// Steps in detail: the last 30 days, the goal, and where the numbers come
/// from.
class StepsScreen extends ConsumerWidget {
  const StepsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final stats = ref.watch(stepsStatsProvider);
    final settings = ref.watch(settingsProvider);
    final days = ref.watch(healthDaysProvider).value ?? const <String, HealthDay>{};
    final number = NumberFormat.decimalPattern('en');
    final month = [
      for (var i = 29; i >= 0; i--) days[dayKey(addDays(today, -i))]?.steps ?? 0,
    ];
    final recorded = month.where((s) => s > 0).toList();
    final best = recorded.isEmpty ? 0 : recorded.reduce((a, b) => a > b ? a : b);
    final lastSync = ref.watch(healthSyncProvider).lastSync;
    final sourceName = switch (settings.stepSource) {
      StepSource.healthConnect => l10n.sourceHealthConnect,
      StepSource.sensor => l10n.sourceSensor,
      _ => l10n.sourceNone,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stepsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  number.format(stats.today),
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(l10n.stepsOfGoal(number.format(stats.goal))),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    Text(l10n.stepsWeekAverage(number.format(stats.weekAverage))),
                    Text(l10n.stepsBest(number.format(best))),
                    if (stats.streak.current > 0)
                      Text(
                        l10n.stepsStreak(stats.streak.current),
                        style: TextStyle(color: context.colors.streak),
                      ),
                    if (stats.streak.best > 0)
                      Text(
                        l10n.bestStreakValue(l10n.daysCount(stats.streak.best)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l10n.last30Days, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                MiniBars(
                  values: month,
                  maxValue: [stats.goal, ...month].reduce((a, b) => a > b ? a : b),
                  color: context.colors.green,
                  height: 80,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: NumberStepper(
              label: l10n.stepGoal,
              value: settings.stepGoal,
              step: 500,
              min: 1000,
              max: 50000,
              format: number.format,
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .change((s) => s.copyWith(stepGoal: v)),
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: l10n.stepsSource, icon: Icons.watch_rounded),
                Text(
                  sourceName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (lastSync != null)
                  Text(
                    l10n.lastSynced(
                      DateFormat.MMMd(l10n.localeName).add_jm().format(lastSync),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 8),
                if (settings.stepSource == StepSource.healthConnect)
                  Text(l10n.watchAppsHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => showStepSourceSheet(context),
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: Text(
                        settings.stepSource == StepSource.none
                            ? l10n.connectNow
                            : l10n.changeSource,
                      ),
                    ),
                    if (settings.stepSource == StepSource.healthConnect)
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(stepSourceActionsProvider)
                            .openHealthConnect(),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: Text(l10n.openHealthConnect),
                      ),
                    if (settings.stepSource != StepSource.none)
                      TextButton(
                        onPressed: () =>
                            ref.read(stepSourceActionsProvider).disconnect(),
                        child: Text(l10n.disconnect),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
