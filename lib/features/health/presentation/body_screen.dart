import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/activity.dart';
import '../domain/energy.dart';
import 'health_providers.dart';

String activityLabel(AppLocalizations l10n, ActivityType type) =>
    switch (type) {
      ActivityType.walking => l10n.actWalking,
      ActivityType.briskWalking => l10n.actBriskWalking,
      ActivityType.running => l10n.actRunning,
      ActivityType.cycling => l10n.actCycling,
      ActivityType.swimming => l10n.actSwimming,
      ActivityType.football => l10n.actFootball,
      ActivityType.basketball => l10n.actBasketball,
      ActivityType.jumpRope => l10n.actJumpRope,
      ActivityType.hiking => l10n.actHiking,
      ActivityType.yoga => l10n.actYoga,
      ActivityType.stairs => l10n.actStairs,
      ActivityType.housework => l10n.actHousework,
      ActivityType.other => l10n.actOther,
    };

IconData activityIcon(ActivityType type) => switch (type) {
  ActivityType.walking ||
  ActivityType.briskWalking => Icons.directions_walk_rounded,
  ActivityType.running => Icons.directions_run_rounded,
  ActivityType.cycling => Icons.directions_bike_rounded,
  ActivityType.swimming => Icons.pool_rounded,
  ActivityType.football => Icons.sports_soccer_rounded,
  ActivityType.basketball => Icons.sports_basketball_rounded,
  ActivityType.jumpRope => Icons.sports_gymnastics_rounded,
  ActivityType.hiking => Icons.hiking_rounded,
  ActivityType.yoga => Icons.self_improvement_rounded,
  ActivityType.stairs => Icons.stairs_rounded,
  ActivityType.housework => Icons.cleaning_services_rounded,
  ActivityType.other => Icons.bolt_rounded,
};

/// Activity & body: today's energy balance, activities, weight and the
/// profile calories are estimated from.
class BodyScreen extends ConsumerWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final energy = ref.watch(energyTodayProvider);
    final activities = [
      for (final a in ref.watch(activitiesProvider).value ?? const <Activity>[])
        if (isSameDay(a.day, today)) a,
    ];
    final weights = ref.watch(weightsProvider).value ?? const <WeightEntry>[];
    final measurements =
        ref.watch(measurementsProvider).value ?? const <Measurement>[];
    final settings = ref.watch(settingsProvider);
    final bmr = ref.watch(bmrProvider);
    final target = energy.target;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bodyTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (_) => const _ActivitySheet(),
        ),
        icon: const Icon(Icons.directions_run_rounded),
        label: Text(l10n.logActivity),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // ── Energy balance ───────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.energyToday,
                  icon: Icons.local_fire_department_rounded,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ProgressRing(
                      progress: target == null || target == 0
                          ? 0
                          : energy.eaten / target,
                      color: (energy.remaining ?? 0) < 0
                          ? scheme.error
                          : context.colors.green,
                      trackColor: scheme.surfaceContainerHighest,
                      size: 110,
                      strokeWidth: 10,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            target == null
                                ? '${energy.eaten}'
                                : '${energy.remaining!.abs()}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            target == null
                                ? l10n.kcalEaten
                                : (energy.remaining! >= 0
                                      ? l10n.kcalLeft
                                      : l10n.kcalOver),
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Line(
                            Icons.restaurant_rounded,
                            l10n.kcalEatenValue(energy.eaten),
                          ),
                          _Line(
                            Icons.local_fire_department_rounded,
                            l10n.kcalBurned(energy.burned),
                          ),
                          _Line(
                            Icons.timer_outlined,
                            l10n.activeMinutes(energy.activeMinutes),
                          ),
                          if (target != null)
                            _Line(Icons.flag_rounded, l10n.kcalTarget(target)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (target == null) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.energyNeedsProfile,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Today's activities ───────────────────────────────────────────
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.todayActivities,
                  icon: Icons.directions_run_rounded,
                ),
                if (activities.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.activitiesEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final a in activities)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(activityIcon(a.type), color: scheme.primary),
                    title: Text(activityLabel(l10n, a.type)),
                    subtitle: Text(
                      [
                        l10n.minutesShort(a.minutes),
                        if (a.distanceKm > 0)
                          l10n.kmValue(a.distanceKm.toStringAsFixed(1)),
                        l10n.kcalBurned(a.calories),
                      ].join(' · '),
                    ),
                    trailing: IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () =>
                          ref.read(healthActionsProvider).deleteActivity(a.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Weight ───────────────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.weightTitle,
                  icon: Icons.monitor_weight_rounded,
                  actionLabel: l10n.logWeight,
                  onAction: () => _logWeight(context, ref),
                ),
                Text(
                  weights.isEmpty
                      ? l10n.weightEmpty
                      : l10n.weightNow(
                          weights.last.weightKg.toStringAsFixed(1),
                          weights.length > 1
                              ? (weights.last.weightKg - weights.first.weightKg)
                                    .toStringAsFixed(1)
                              : '0',
                        ),
                  style: theme.textTheme.titleSmall,
                ),
                if (weights.length > 1) ...[
                  const SizedBox(height: 10),
                  MiniBars(
                    values: [
                      for (final w in weights.skip(
                        (weights.length - 12).clamp(0, weights.length),
                      ))
                        w.weightKg,
                    ],
                    color: context.colors.blue,
                    height: 56,
                    labels: [
                      for (final w in weights.skip(
                        (weights.length - 12).clamp(0, weights.length),
                      ))
                        DateFormat.Md(l10n.localeName).format(w.day),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Measurements ─────────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.measurementsTitle,
                  icon: Icons.straighten_rounded,
                  actionLabel: l10n.logMeasurements,
                  onAction: () => _logMeasurement(context, ref),
                ),
                if (measurements.isEmpty)
                  Text(
                    l10n.measurementsEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else ...[
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      for (final entry in [
                        (l10n.measurementsWaist, measurements.last.waistCm),
                        (l10n.measurementsChest, measurements.last.chestCm),
                        (l10n.measurementsHips, measurements.last.hipsCm),
                        (l10n.measurementsArm, measurements.last.armCm),
                      ])
                        if (entry.$2 != null)
                          Text(
                            l10n.measurementsValue(
                              entry.$1,
                              entry.$2!.toStringAsFixed(1),
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final waist = [
                        for (final m in measurements)
                          if (m.waistCm != null) m,
                      ];
                      if (waist.length < 2) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: MiniBars(
                          values: [
                            for (final m in waist.skip(
                              (waist.length - 12).clamp(0, waist.length),
                            ))
                              m.waistCm!,
                          ],
                          color: context.colors.blue,
                          height: 56,
                          labels: [
                            for (final m in waist.skip(
                              (waist.length - 12).clamp(0, waist.length),
                            ))
                              DateFormat.Md(l10n.localeName).format(m.day),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Profile ──────────────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.profileTitle,
                  icon: Icons.person_rounded,
                ),
                Text(
                  bmr == null ? l10n.profileHint : l10n.bmrValue(bmr),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                NumberStepper(
                  label: l10n.heightCm,
                  value: settings.heightCm == 0 ? 170 : settings.heightCm,
                  min: 100,
                  max: 230,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(heightCm: v)),
                ),
                NumberStepper(
                  label: l10n.birthYear,
                  value: settings.birthYear == 0
                      ? today.year - 20
                      : settings.birthYear,
                  min: today.year - 100,
                  max: today.year - 8,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(birthYear: v)),
                ),
                const SizedBox(height: 8),
                SegmentedButton<Sex>(
                  showSelectedIcon: false,
                  emptySelectionAllowed: true,
                  segments: [
                    ButtonSegment(value: Sex.male, label: Text(l10n.male)),
                    ButtonSegment(value: Sex.female, label: Text(l10n.female)),
                  ],
                  selected: {
                    if (settings.sexIndex != 0) Sex.values[settings.sexIndex],
                  },
                  onSelectionChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change(
                        (s) =>
                            s.copyWith(sexIndex: v.isEmpty ? 0 : v.first.index),
                      ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<WeightGoal>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: WeightGoal.lose,
                      label: Text(l10n.goalLose),
                    ),
                    ButtonSegment(
                      value: WeightGoal.maintain,
                      label: Text(l10n.goalMaintain),
                    ),
                    ButtonSegment(
                      value: WeightGoal.gain,
                      label: Text(l10n.goalGain),
                    ),
                  ],
                  selected: {WeightGoal.values[settings.weightGoalIndex]},
                  onSelectionChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change(
                        (s) => s.copyWith(weightGoalIndex: v.first.index),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.estimatesNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logMeasurement(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final today = ref.read(todayProvider);
    final existing =
        ref.read(measurementsProvider).value ?? const <Measurement>[];
    Measurement? current;
    for (final m in existing) {
      if (dayKey(m.day) == dayKey(today)) current = m;
    }
    // Values are kept in half-centimetres so the stepper moves in 0.5 cm;
    // 0 means "not measured".
    int half(double? cm) => cm == null ? 0 : (cm * 2).round();
    var waist = half(current?.waistCm);
    var chest = half(current?.chestCm);
    var hips = half(current?.hipsCm);
    var arm = half(current?.armCm);
    String cm(int v) => (v / 2).toStringAsFixed(1);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.logMeasurements),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NumberStepper(
                label: l10n.measurementsWaist,
                value: waist,
                max: 400,
                format: cm,
                onChanged: (v) => setState(() => waist = v),
              ),
              NumberStepper(
                label: l10n.measurementsChest,
                value: chest,
                max: 400,
                format: cm,
                onChanged: (v) => setState(() => chest = v),
              ),
              NumberStepper(
                label: l10n.measurementsHips,
                value: hips,
                max: 400,
                format: cm,
                onChanged: (v) => setState(() => hips = v),
              ),
              NumberStepper(
                label: l10n.measurementsArm,
                value: arm,
                max: 200,
                format: cm,
                onChanged: (v) => setState(() => arm = v),
              ),
            ],
          ),
          actions: [
            if (current != null)
              TextButton(
                onPressed: () async {
                  await ref
                      .read(healthActionsProvider)
                      .deleteMeasurement(today);
                  if (context.mounted) Navigator.of(context).pop(false);
                },
                child: Text(
                  l10n.delete,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved ?? false) {
      double? toCm(int v) => v == 0 ? null : v / 2;
      final measurement = Measurement(
        day: today,
        waistCm: toCm(waist),
        chestCm: toCm(chest),
        hipsCm: toCm(hips),
        armCm: toCm(arm),
      );
      if (measurement.isEmpty) {
        await ref.read(healthActionsProvider).deleteMeasurement(today);
      } else {
        await ref.read(healthActionsProvider).logMeasurement(measurement);
      }
    }
  }

  Future<void> _logWeight(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final current = ref.read(currentWeightProvider);
    var tenths = (current * 10).round();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.logWeight),
          content: NumberStepper(
            label: l10n.weightKg,
            value: tenths,
            min: 300,
            max: 3000,
            format: (v) => (v / 10).toStringAsFixed(1),
            onChanged: (v) => setState(() => tenths = v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved ?? false) {
      await ref.read(healthActionsProvider).logWeight(tenths / 10);
    }
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet();

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  ActivityType _type = ActivityType.walking;
  int _minutes = 30;
  int _halfKm = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final weight = ref.watch(currentWeightProvider);
    final calories = Energy.burned(
      met: _type.met,
      weightKg: weight,
      minutes: _minutes,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.logActivity,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in ActivityType.values)
                  ChoiceChip(
                    avatar: Icon(activityIcon(type), size: 18),
                    label: Text(activityLabel(l10n, type)),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            NumberStepper(
              label: l10n.durationLabel,
              value: _minutes,
              step: 5,
              min: 5,
              max: 600,
              format: l10n.minutesShort,
              onChanged: (v) => setState(() => _minutes = v),
            ),
            if (_type.hasDistance)
              NumberStepper(
                label: l10n.distanceKm,
                value: _halfKm,
                max: 400,
                format: (v) => v.isEven ? '${v ~/ 2}' : '${v / 2}',
                onChanged: (v) => setState(() => _halfKm = v),
              ),
            const SizedBox(height: 8),
            Text(
              l10n.kcalBurnedEstimate(calories),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref
                    .read(healthActionsProvider)
                    .addActivity(
                      type: _type,
                      minutes: _minutes,
                      distanceKm: _type.hasDistance ? _halfKm / 2 : 0,
                    );
                navigator.pop();
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
