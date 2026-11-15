import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/planner/domain/day_planner.dart';

void main() {
  final day = DateTime(2026, 1, 14);
  DateTime at(int h, [int m = 0]) => DateTime(2026, 1, 14, h, m);

  PlanItem prayer(String name, DateTime start) => PlanItem(
    kind: PlanKind.prayer,
    title: name,
    start: start,
    end: start.add(const Duration(minutes: 20)),
  );

  DayPlan plan({
    required DateTime now,
    List<PlanItem> fixed = const [],
    List<FlexibleItem> flexible = const [],
    int start = 7 * 60,
    int end = 23 * 60,
  }) => DayPlanner.plan(
    day: day,
    now: now,
    dayStartMinutes: start,
    dayEndMinutes: end,
    fixed: fixed,
    flexible: flexible,
  );

  test('places work after now, rounded up, with a rest after it', () {
    final p = plan(
      now: at(9, 2),
      flexible: const [
        FlexibleItem(kind: PlanKind.task, title: 'A', minutes: 30),
      ],
    );
    final work = p.items.where((i) => i.kind == PlanKind.task).single;
    expect(work.start, at(9, 5));
    expect(work.end, at(9, 35));
    expect(p.unscheduled, isEmpty);
    // No trailing rest after the last block.
    expect(p.items.last.kind, PlanKind.task);
  });

  test('never overlaps a prayer', () {
    final p = plan(
      now: at(11, 30),
      fixed: [prayer('Dhuhr', at(12))],
      flexible: const [
        FlexibleItem(kind: PlanKind.task, title: 'A', minutes: 45),
      ],
    );
    final work = p.items.where((i) => i.kind == PlanKind.task).single;
    // 11:30–12:15 would hit Dhuhr at 12:00, so it moves after 12:20.
    expect(work.start, at(12, 20));
  });

  test('splits long study into blocks with breaks', () {
    final p = plan(
      now: at(8),
      flexible: const [
        FlexibleItem(kind: PlanKind.study, title: 'S', minutes: 120),
      ],
    );
    final blocks = p.items.where((i) => i.kind == PlanKind.study).toList();
    expect(blocks, hasLength(3));
    expect(blocks.fold(0, (s, b) => s + b.duration.inMinutes), 120);
    expect(p.items.where((i) => i.kind == PlanKind.rest), hasLength(2));
    expect(p.plannedMinutes, 120);
  });

  test('what does not fit before the end of the day is unscheduled', () {
    final p = plan(
      now: at(22, 30),
      flexible: const [
        FlexibleItem(kind: PlanKind.task, title: 'fits', minutes: 20),
        FlexibleItem(kind: PlanKind.task, title: 'too late', minutes: 30),
      ],
    );
    expect(p.items.map((i) => i.title), contains('fits'));
    expect(p.unscheduled.single.title, 'too late');
  });

  test('starts at the start of the day when planned early', () {
    final p = plan(
      now: at(5),
      flexible: const [
        FlexibleItem(kind: PlanKind.task, title: 'A', minutes: 30),
      ],
    );
    expect(p.items.single.start, at(7));
  });
}
