import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../tasks/presentation/task_providers.dart';
import '../domain/goal_steps.dart';
import '../domain/life.dart';
import 'life_providers.dart';

/// Yearly goals, automatically split into monthly and weekly targets with a
/// "where you should be by now" pace line.
class YearlyGoalsScreen extends ConsumerWidget {
  const YearlyGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final goals = ref.watch(yearlyGoalsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.yearlyGoalsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editGoal(context, ref, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.yearlyGoalAdd),
      ),
      body: goals.isEmpty
          ? EmptyState(
              icon: Icons.flag_outlined,
              title: l10n.yearlyGoalsEmpty,
              message: l10n.yearlyGoalsEmptyHint,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: goals.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final goal = goals[index];
                final expected = goal.expectedBy(today);
                final progress = goal.target <= 0
                    ? 0.0
                    : (goal.current / goal.target).clamp(0, 1).toDouble();
                final onTrack = goal.current >= expected;
                return AppCard(
                  onTap: () => _editGoal(context, ref, goal),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              goal.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            '${goal.current} / ${goal.target} ${goal.unit}',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: progress),
                      const SizedBox(height: 6),
                      Text(
                        onTrack
                            ? l10n.yearlyGoalOnTrack(
                                goal.monthlyTarget,
                                goal.weeklyTarget,
                                goal.unit,
                              )
                            : l10n.yearlyGoalBehind(
                                expected,
                                goal.monthlyTarget,
                                goal.weeklyTarget,
                                goal.unit,
                              ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: onTrack
                              ? null
                              : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _editGoal(
    BuildContext context,
    WidgetRef ref,
    YearlyGoal? existing,
  ) async {
    final l10n = context.l10n;
    final year = ref.read(todayProvider).year;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final unitController = TextEditingController(text: existing?.unit ?? '');
    var target = existing?.target ?? 100;
    var current = existing?.current ?? 0;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 4,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? l10n.yearlyGoalAdd : l10n.yearlyGoalEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: existing == null,
                  decoration: InputDecoration(
                    labelText: l10n.yearlyGoalTitle,
                    hintText: l10n.yearlyGoalTitleHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: unitController,
                  decoration: InputDecoration(
                    labelText: l10n.yearlyGoalUnit,
                    hintText: l10n.yearlyGoalUnitHint,
                  ),
                ),
                const SizedBox(height: 16),
                NumberStepper(
                  label: l10n.yearlyGoalTarget,
                  value: target,
                  min: 1,
                  max: 100000,
                  step: 10,
                  onChanged: (v) => setState(() => target = v),
                ),
                NumberStepper(
                  label: l10n.yearlyGoalCurrent,
                  value: current,
                  max: 100000,
                  step: 1,
                  onChanged: (v) => setState(() => current = v),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (existing != null)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(lifeRepositoryProvider)
                              .deleteYearlyGoal(existing.id);
                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text(
                          l10n.delete,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    if (existing != null)
                      TextButton(
                        key: const Key('goal-break-down'),
                        onPressed: () async {
                          final today = ref.read(todayProvider);
                          final controller = ref.read(taskControllerProvider);
                          final task = goalAsTask(
                            existing,
                            today,
                            stepTitle: (s) => l10n.goalStepTitle(
                              s.month,
                              s.reachTotal,
                              existing.unit,
                            ),
                            createdAt: DateTime.now(),
                            sortOrder: -1,
                          );
                          await controller.save(task);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.goalBreakDownDone(task.subtasks.length),
                                ),
                              ),
                            );
                          }
                        },
                        child: Text(l10n.goalBreakDown),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () async {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        await ref
                            .read(lifeRepositoryProvider)
                            .saveYearlyGoal(
                              YearlyGoal(
                                id: existing?.id ?? '',
                                title: title,
                                year: year,
                                target: target,
                                unit: unitController.text.trim(),
                                current: current,
                                createdAt:
                                    existing?.createdAt ?? DateTime.now(),
                              ),
                            );
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleController.dispose();
    unitController.dispose();
  }
}
