import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/life/domain/goal_steps.dart';
import 'package:nizam/features/life/domain/life.dart';

void main() {
  YearlyGoal goal(int target, int current) => YearlyGoal(
    id: 'g',
    title: 'Read',
    year: 2026,
    target: target,
    current: current,
    unit: 'books',
    createdAt: DateTime(2026),
  );

  test('splits what is left over the remaining months', () {
    final steps = goalSteps(goal(12, 0), DateTime(2026, 7, 10));
    expect(steps.length, 6);
    expect(steps.first.month, 7);
    expect(steps.last.month, 12);
    expect(steps.last.reachTotal, 12);
    expect(steps.first.reachTotal, 2);
  });

  test('finished goal has no steps', () {
    expect(goalSteps(goal(10, 10), DateTime(2026, 3, 1)), isEmpty);
  });

  test('goalAsTask makes one subtask per step', () {
    final task = goalAsTask(
      goal(12, 0),
      DateTime(2026, 11, 1),
      stepTitle: (s) => 'm${s.month}:${s.reachTotal}',
      createdAt: DateTime(2026, 11, 1),
      sortOrder: 0,
    );
    expect(task.title, 'Read');
    expect(task.subtasks.map((s) => s.title), ['m11:6', 'm12:12']);
  });
}
