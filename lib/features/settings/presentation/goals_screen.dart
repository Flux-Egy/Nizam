import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../../stats/presentation/review_reminder.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

/// Daily targets that shape the life score and the planner.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    Future<void> set(AppSettings Function(AppSettings) update) =>
        controller.change(update);
    String none(int v, String Function(int) label) =>
        v == 0 ? l10n.quranGoalNone : label(v);
    String clock(int minutes) => DateFormat.jm(
      l10n.localeName,
    ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

    Future<void> pickTime(int current, void Function(int) apply) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      );
      if (picked != null) apply(picked.hour * 60 + picked.minute);
    }

    Widget group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          AppCard(child: Column(children: children)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.goalsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(l10n.goalsHint, style: theme.textTheme.bodyMedium),
          ),
          group(l10n.goalsDaily, [
            NumberStepper(
              label: l10n.studyDailyGoal,
              value: s.studyDailyMinutes,
              step: 15,
              max: 12 * 60,
              format: (v) => none(
                v,
                (m) => remainingLabel(l10n, Duration(minutes: m)),
              ),
              onChanged: (v) => set((s) => s.copyWith(studyDailyMinutes: v)),
            ),
            NumberStepper(
              label: l10n.waterTarget,
              value: s.waterTargetGlasses,
              max: 20,
              format: (v) => none(v, l10n.glassesCount),
              onChanged: (v) => set((s) => s.copyWith(waterTargetGlasses: v)),
            ),
            NumberStepper(
              label: l10n.calorieTarget,
              value: s.calorieTarget,
              step: 100,
              max: 6000,
              format: (v) => none(v, (c) => '$c'),
              onChanged: (v) => set((s) => s.copyWith(calorieTarget: v)),
            ),
            NumberStepper(
              label: l10n.proteinTarget,
              value: s.proteinTarget,
              step: 10,
              max: 400,
              format: (v) => none(v, (g) => '$g g'),
              onChanged: (v) => set((s) => s.copyWith(proteinTarget: v)),
            ),
            NumberStepper(
              label: l10n.carbs,
              value: s.carbTarget,
              step: 10,
              max: 800,
              format: (v) => none(v, (g) => '$g g'),
              onChanged: (v) => set((s) => s.copyWith(carbTarget: v)),
            ),
            NumberStepper(
              label: l10n.fat,
              value: s.fatTarget,
              step: 5,
              max: 300,
              format: (v) => none(v, (g) => '$g g'),
              onChanged: (v) => set((s) => s.copyWith(fatTarget: v)),
            ),
            NumberStepper(
              label: l10n.activityTarget,
              value: s.activityTargetMinutes,
              step: 10,
              max: 300,
              format: (v) => none(v, l10n.minutesShort),
              onChanged: (v) =>
                  set((s) => s.copyWith(activityTargetMinutes: v)),
            ),
          ]),
          group(l10n.focusTitle, [
            NumberStepper(
              label: l10n.focusLength,
              value: s.focusMinutes,
              step: 5,
              min: 10,
              max: 120,
              format: l10n.minutesShort,
              onChanged: (v) => set((s) => s.copyWith(focusMinutes: v)),
            ),
            NumberStepper(
              label: l10n.breakLength,
              value: s.breakMinutes,
              min: 1,
              max: 60,
              format: l10n.minutesShort,
              onChanged: (v) => set((s) => s.copyWith(breakMinutes: v)),
            ),
          ]),
          group(l10n.plannerTitle, [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.wb_sunny_outlined),
              title: Text(l10n.dayStarts),
              trailing: Text(clock(s.dayStartMinutes)),
              onTap: () => pickTime(
                s.dayStartMinutes,
                (v) => set((s) => s.copyWith(dayStartMinutes: v)),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.nightlight_outlined),
              title: Text(l10n.dayEnds),
              trailing: Text(clock(s.dayEndMinutes)),
              onTap: () => pickTime(
                s.dayEndMinutes,
                (v) => set((s) => s.copyWith(dayEndMinutes: v)),
              ),
            ),
          ]),
          group(l10n.dailyReview, [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.dailyReview),
              subtitle: Text(l10n.dailyReviewHint),
              value: s.dailyReview,
              onChanged: (v) async {
                await set((s) => s.copyWith(dailyReview: v));
                await ref.read(reviewReminderProvider).sync();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: s.dailyReview,
              leading: const Icon(Icons.schedule_rounded),
              title: Text(l10n.reminderTime),
              trailing: Text(clock(s.dailyReviewMinutes)),
              onTap: () => pickTime(s.dailyReviewMinutes, (v) async {
                await set((s) => s.copyWith(dailyReviewMinutes: v));
                await ref.read(reviewReminderProvider).sync();
              }),
            ),
          ]),
        ],
      ),
    );
  }
}
