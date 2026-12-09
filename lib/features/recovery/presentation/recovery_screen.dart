import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/domain/nizam_module.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/recovery.dart';
import 'recovery_labels.dart';
import 'recovery_providers.dart';
import 'recovery_sheets.dart';

/// The recovery section: the streak, the patterns his own log shows, his plan
/// and the one-time steps that put distance between him and it.
///
/// Deliberately plain: numbers he can act on, no lectures, no red crosses.
class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    if (settings.hiddenModules.contains(NizamModule.recovery.name)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.recoveryTitle)),
        body: EmptyState(
          icon: Icons.shield_outlined,
          title: l10n.recoveryDisabled,
        ),
      );
    }
    // Seeds the built-in replacement actions the first time the page opens.
    ref.watch(recoveryBootstrapProvider);
    final stats = ref.watch(recoveryStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recoveryTitle),
        actions: [
          IconButton(
            tooltip: l10n.recoveryNightReminder,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showRecoverySettings(context),
          ),
          IconButton(
            tooltip: l10n.recoveryHistory,
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push(AppRoutes.recoveryHistory),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.recoveryUrge),
        icon: const Icon(Icons.bolt_rounded),
        label: Text(l10n.recoveryUrgeNow),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _StreakCard(stats: stats),
          if (stats.isEmpty) ...[
            const SizedBox(height: 12),
            const _IntroCard(),
          ],
          const SizedBox(height: 12),
          _PatternsCard(stats: stats),
          const SizedBox(height: 12),
          const _ReasonsCard(),
          const SizedBox(height: 12),
          const _ActionsCard(),
          const SizedBox(height: 12),
          const _FrictionCard(),
          const SizedBox(height: 12),
          const _PrivacyCard(),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.stats});

  final RecoveryStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department_rounded, color: colors.streak),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.recoveryStreakLabel,
                  style: text.titleSmall,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.recoveryDaysCount(stats.currentStreak),
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.streak,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                icon: Icons.emoji_events_rounded,
                label: l10n.recoveryBestStreak,
                value: l10n.recoveryDaysCount(stats.bestStreak),
                color: colors.amber,
              ),
              _Chip(
                icon: Icons.bolt_rounded,
                label: l10n.recoveryThisWeek,
                value: l10n.recoveryUrgesCount(stats.urgesThisWeek),
                color: colors.orange,
              ),
              if (stats.totalUrges > 0)
                _Chip(
                  icon: Icons.check_circle_outline_rounded,
                  label: l10n.recoveryResistedShare,
                  value: '${(stats.resistedShare * 100).round()}%',
                  color: colors.green,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: text.labelSmall?.copyWith(color: color),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: colors.blue),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.recoveryNoLogsYet)),
        ],
      ),
    );
  }
}

class _PatternsCard extends StatelessWidget {
  const _PatternsCard({required this.stats});

  final RecoveryStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final top = stats.topTriggers.take(4).toList();
    final peak = stats.hourly.fold<int>(0, (m, v) => v > m ? v : m);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.recoveryPatterns,
            icon: Icons.insights_rounded,
          ),
          const SizedBox(height: 10),
          if (stats.totalUrges == 0)
            Text(l10n.recoveryNotEnoughData)
          else ...[
            if (stats.riskiestHour != null)
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 18, color: colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.recoveryRiskyHour(
                        hourLabel(l10n, stats.riskiestHour!),
                      ),
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            if (top.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(l10n.recoveryTopTriggers, style: text.labelMedium),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final entry in top)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${triggerLabel(l10n, entry.key)} · ${entry.value}',
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Text(l10n.recoveryHoursTitle, style: text.labelMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var hour = 0; hour < 24; hour++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Tooltip(
                          message: hourLabel(l10n, hour),
                          child: Container(
                            height: 6 + (peak == 0 ? 0 : 44 * stats.hourly[hour] / peak),
                            decoration: BoxDecoration(
                              color: hour == stats.riskiestHour
                                  ? colors.orange
                                  : colors.blue.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReasonsCard extends ConsumerWidget {
  const _ReasonsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final reasons = ref.watch(recoveryReasonsProvider);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.recoveryReasons,
            icon: Icons.favorite_rounded,
          ),
          const SizedBox(height: 4),
          Text(l10n.recoveryReasonsHint, style: Theme.of(context).textTheme.bodySmall),
          if (reasons.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.recoveryNoReasonYet),
            )
          else
            for (final reason in reasons)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(Icons.arrow_left_rounded, color: colors.purple),
                title: Text(reason.label),
                trailing: IconButton(
                  tooltip: l10n.recoveryDelete,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => ref
                      .read(recoveryRepositoryProvider)
                      .deletePlanItem(reason.id),
                ),
              ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => showRecoveryPlanEditor(
                context,
                kind: RecoveryPlanKind.reason,
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.recoveryAddReason),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsCard extends ConsumerWidget {
  const _ActionsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final actions = ref.watch(recoveryActionsProvider);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.recoveryActions,
            icon: Icons.timer_rounded,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.recoveryActionsHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          for (final action in actions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(Icons.play_circle_outline_rounded, color: colors.green),
              title: Text(actionLabel(l10n, action.label)),
              subtitle: action.timesHelped == 0
                  ? null
                  : Text(l10n.recoveryHelpedTimes(action.timesHelped)),
              trailing: action.builtin
                  ? null
                  : IconButton(
                      tooltip: l10n.recoveryDelete,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => ref
                          .read(recoveryRepositoryProvider)
                          .deletePlanItem(action.id),
                    ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => showRecoveryPlanEditor(
                context,
                kind: RecoveryPlanKind.action,
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.recoveryAddAction),
            ),
          ),
        ],
      ),
    );
  }
}

class _FrictionCard extends ConsumerWidget {
  const _FrictionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final done = ref.watch(recoveryStepsProvider).value ?? const <String>{};
    final total = frictionStepKeys.length;
    final progress = total == 0 ? 0.0 : done.length / total;
    return AppCard(
      onTap: () => context.push(AppRoutes.recoveryFriction),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.recoveryFriction,
            icon: Icons.lock_outline_rounded,
          ),
          const SizedBox(height: 6),
          Text(l10n.recoveryFrictionHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: colors.blue.withValues(alpha: 0.15),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(l10n.recoveryFrictionProgress(done.length, total)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.lock_rounded, color: colors.slate),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.recoveryPrivacyHint)),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.settings),
              child: Text(l10n.recoveryOpenPrivacy),
            ),
          ),
        ],
      ),
    );
  }
}
