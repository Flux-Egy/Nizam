import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/health_sync.dart';
import 'health_providers.dart';
import 'step_source_sheet.dart';
import 'screen_time_card.dart';

/// The Health tab: today's rings, quick logging, steps and watch data, and
/// the food, activity and sleep sections.
class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    // Fresh numbers when the tab opens (cheap: one read of a month).
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync(quiet: true));
  }

  Future<void> _sync({bool quiet = false}) async {
    if (_syncing || ref.read(settingsProvider).stepSource == StepSource.none) {
      return;
    }
    setState(() => _syncing = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final result = await ref.read(stepSourceActionsProvider).syncNow();
    if (!mounted) return;
    setState(() => _syncing = false);
    if (!quiet) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.ok ? l10n.healthSynced : l10n.healthSyncFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = ref.watch(settingsProvider.select((s) => s.stepSource));

    final cards = <Widget>[
      const _Rings(),
      const _QuickLog(),
      if (source == StepSource.none)
        const _ConnectCard()
      else
        const _StepsCard(),
      const _HeartCard(),
      const ScreenTimeCard(),
      const _Sections(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.healthTitle),
        actions: [
          if (source != StepSource.none)
            IconButton(
              tooltip: l10n.healthSyncNow,
              onPressed: _syncing ? null : _sync,
              icon: _syncing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _sync,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, i) => FadeSlideIn(
            key: ValueKey(cards[i].runtimeType),
            index: i,
            child: cards[i],
          ),
        ),
      ),
    );
  }
}

/// Four rings: steps, water, calories and active minutes.
class _Rings extends ConsumerWidget {
  const _Rings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final settings = ref.watch(settingsProvider);
    final steps = ref.watch(stepsStatsProvider);
    final water = ref.watch(todayLogProvider.select((l) => l.waterGlasses));
    final energy = ref.watch(energyTodayProvider);

    final rings = [
      (
        Icons.directions_walk_rounded,
        l10n.ringSteps,
        steps.today,
        settings.stepSource == StepSource.none ? 0 : steps.goal,
        colors.green,
        AppRoutes.steps,
      ),
      (
        Icons.water_drop_rounded,
        l10n.ringWater,
        water,
        settings.waterTargetGlasses,
        colors.blue,
        AppRoutes.nutrition,
      ),
      (
        Icons.restaurant_rounded,
        l10n.ringFood,
        energy.eaten,
        energy.target ?? 0,
        colors.orange,
        AppRoutes.nutrition,
      ),
      (
        Icons.bolt_rounded,
        l10n.ringMove,
        energy.activeMinutes,
        settings.activityTargetMinutes,
        colors.purple,
        AppRoutes.body,
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      child: Row(
        children: [
          for (final (icon, label, value, goal, color, route) in rings)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push(route),
                child: Column(
                  children: [
                    ProgressRing(
                      progress: goal == 0 ? 0 : value / goal,
                      color: color,
                      trackColor: color.withValues(alpha: 0.18),
                      size: 64,
                      strokeWidth: 7,
                      child: Icon(
                        goal > 0 && value >= goal ? Icons.check_rounded : icon,
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      NumberFormat.decimalPattern('en').format(value),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      goal == 0
                          ? label
                          : '$label / ${NumberFormat.decimalPattern('en').format(goal)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One-tap logging for the things logged most.
class _QuickLog extends ConsumerWidget {
  const _QuickLog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final items = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.water_drop_rounded,
        l10n.quickWater,
        colors.blue,
        () async {
          final messenger = ScaffoldMessenger.of(context);
          HapticFeedback.lightImpact();
          final glasses = ref.read(todayLogProvider).waterGlasses + 1;
          await ref.read(healthActionsProvider).addWater(1);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.waterLogged(glasses))));
        },
      ),
      (
        Icons.restaurant_rounded,
        l10n.addMeal,
        colors.orange,
        () => context.push(AppRoutes.nutrition),
      ),
      (
        Icons.directions_run_rounded,
        l10n.logActivity,
        colors.purple,
        () => context.push(AppRoutes.body),
      ),
      (
        Icons.bedtime_rounded,
        l10n.sleepMoodTitle,
        colors.slate,
        () => context.push(AppRoutes.sleep),
      ),
    ];
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (icon, label, color, onTap) = items[i];
          return Material(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(23),
            child: InkWell(
              borderRadius: BorderRadius.circular(23),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shown until a step source is chosen.
class _ConnectCard extends StatelessWidget {
  const _ConnectCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      highlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.watch_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.connectStepsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.connectStepsBody),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => showStepSourceSheet(context),
            icon: const Icon(Icons.link_rounded),
            label: Text(l10n.connectNow),
          ),
        ],
      ),
    );
  }
}

/// Today's steps against the goal, with the week.
class _StepsCard extends ConsumerWidget {
  const _StepsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = ref.watch(stepsStatsProvider);
    final day = ref.watch(todayHealthProvider);
    final today = ref.watch(todayProvider);
    final number = NumberFormat.decimalPattern('en');
    final reached = stats.goal > 0 && stats.today >= stats.goal;

    return AppCard(
      onTap: () => context.push(AppRoutes.steps),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.stepsTitle,
            icon: Icons.directions_walk_rounded,
            actionLabel: l10n.seeAll,
            onAction: () => context.push(AppRoutes.steps),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                number.format(stats.today),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: reached ? context.colors.success : null,
                ),
              ),
              const SizedBox(width: 8),
              // Shrinks rather than overflowing on narrow phones or with
              // large text.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.stepsOfGoal(number.format(stats.goal)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: stats.goal == 0
                  ? 0
                  : (stats.today / stats.goal).clamp(0, 1).toDouble(),
              minHeight: 10,
              color: context.colors.green,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Text(l10n.kmValue((day.distanceM / 1000).toStringAsFixed(1))),
              if (day.activeKcal > 0) Text(l10n.kcalBurned(day.activeKcal)),
              if (stats.streak.current > 0)
                Text(
                  l10n.stepsStreak(stats.streak.current),
                  style: TextStyle(color: context.colors.streak),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MiniBars(
            values: stats.lastSevenDays,
            maxValue: [
              stats.goal,
              ...stats.lastSevenDays,
            ].reduce((a, b) => a > b ? a : b),
            color: context.colors.green,
            height: 52,
            labels: [
              for (var i = 6; i >= 0; i--)
                shortWeekday(addDays(today, -i), l10n.localeName),
            ],
          ),
        ],
      ),
    );
  }
}

/// Heart rate, when a watch provides it.
class _HeartCard extends ConsumerWidget {
  const _HeartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final day = ref.watch(todayHealthProvider);
    if (day.avgHr == null && day.restingHr == null) {
      return const SizedBox.shrink();
    }
    return AppCard(
      child: Row(
        children: [
          Icon(Icons.favorite_rounded, color: context.colors.red, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.heartRate,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (day.restingHr != null)
                  Text(l10n.restingHeartRate(day.restingHr!)),
                if (day.avgHr != null) Text(l10n.averageHeartRate(day.avgHr!)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The detailed sections.
class _Sections extends StatelessWidget {
  const _Sections();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final sections = [
      (
        Icons.restaurant_rounded,
        l10n.nutritionTitle,
        l10n.sectionFoodHint,
        colors.orange,
        AppRoutes.nutrition,
      ),
      (
        Icons.directions_run_rounded,
        l10n.bodyTitle,
        l10n.sectionBodyHint,
        colors.purple,
        AppRoutes.body,
      ),
      (
        Icons.bedtime_rounded,
        l10n.sleepMoodTitle,
        l10n.sectionSleepHint,
        colors.slate,
        AppRoutes.sleep,
      ),
      (
        Icons.directions_walk_rounded,
        l10n.stepsTitle,
        l10n.sectionStepsHint,
        colors.green,
        AppRoutes.steps,
      ),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (icon, title, hint, color, route) in sections)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              title: Text(title),
              subtitle: Text(hint),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(route),
            ),
        ],
      ),
    );
  }
}
