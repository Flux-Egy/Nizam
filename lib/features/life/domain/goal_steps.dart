import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../tasks/domain/task.dart';
import 'life.dart';

/// One monthly milestone of a yearly goal.
class GoalStep {
  const GoalStep({required this.month, required this.reachTotal});

  /// 1-12.
  final int month;

  /// Cumulative amount to have reached by the end of [month].
  final int reachTotal;
}

/// Splits what is left of [goal] evenly over the remaining months of the
/// year (the current month included). Empty when the goal is already done.
List<GoalStep> goalSteps(YearlyGoal goal, DateTime today) {
  final left = goal.target - goal.current;
  if (left <= 0) return const [];
  final startMonth = today.year < goal.year
      ? 1
      : (today.year > goal.year ? 12 : today.month);
  final months = 12 - startMonth + 1;
  final steps = <GoalStep>[];
  for (var i = 1; i <= months; i++) {
    steps.add(
      GoalStep(
        month: startMonth + i - 1,
        reachTotal: goal.current + (left * i / months).ceil(),
      ),
    );
  }
  return steps;
}

/// Builds one task for [goal] whose subtasks are its monthly steps.
/// [stepTitle] formats a step; the task is due at the end of the year.
Task goalAsTask(
  YearlyGoal goal,
  DateTime today, {
  required String Function(GoalStep step) stepTitle,
  required DateTime createdAt,
  required int sortOrder,
}) {
  final steps = goalSteps(goal, today);
  return Task(
    id: newId(),
    title: goal.title,
    createdAt: createdAt,
    dueAt: dateOnly(DateTime(goal.year, 12, 31)),
    priority: TaskPriority.medium,
    sortOrder: sortOrder,
    subtasks: [
      for (var i = 0; i < steps.length; i++)
        Subtask(id: newId(), title: stepTitle(steps[i]), sortOrder: i),
    ],
  );
}
