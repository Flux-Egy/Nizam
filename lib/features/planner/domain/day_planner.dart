/// What a block in the day plan is.
enum PlanKind { prayer, fixedTask, task, study, quran, rest }

/// One block on the day's timeline.
class PlanItem {
  const PlanItem({
    required this.kind,
    required this.title,
    required this.start,
    required this.end,
    this.refId,
  });

  final PlanKind kind;
  final String title;
  final DateTime start;
  final DateTime end;

  /// The task or subject this block is for, if any.
  final String? refId;

  Duration get duration => end.difference(start);

  /// Fixed blocks (prayers, tasks with a set time) are not moved by the
  /// planner.
  bool get isFixed => kind == PlanKind.prayer || kind == PlanKind.fixedTask;
}

/// Something the planner should find time for.
class FlexibleItem {
  const FlexibleItem({
    required this.kind,
    required this.title,
    required this.minutes,
    this.refId,
  });

  final PlanKind kind;
  final String title;
  final int minutes;
  final String? refId;
}

/// The result: a timeline, plus whatever did not fit.
class DayPlan {
  const DayPlan({required this.items, required this.unscheduled});

  final List<PlanItem> items;
  final List<FlexibleItem> unscheduled;

  int get plannedMinutes => items
      .where((i) => !i.isFixed && i.kind != PlanKind.rest)
      .fold(0, (sum, i) => sum + i.duration.inMinutes);
}

/// Builds a realistic plan for the rest of the day.
///
/// Prayers and timed tasks are anchors. Flexible work is placed, in the
/// order given (most important first), into the free gaps between them,
/// starting no earlier than [now] and the start of the day window, and
/// ending by the end of the window. A short rest follows every block so the
/// day is not packed back to back. Work longer than [maxBlockMinutes] is
/// split into several blocks with breaks, like the focus timer.
abstract final class DayPlanner {
  static DayPlan plan({
    required DateTime day,
    required DateTime now,
    required int dayStartMinutes,
    required int dayEndMinutes,
    required List<PlanItem> fixed,
    required List<FlexibleItem> flexible,
    int restMinutes = 10,
    int maxBlockMinutes = 50,
  }) {
    DateTime at(int minutes) =>
        DateTime(day.year, day.month, day.day, 0, minutes);
    final windowStart = at(dayStartMinutes);
    final windowEnd = at(dayEndMinutes);
    // Never plan in the past; round "now" up to the next 5 minutes.
    var cursor = now.isAfter(windowStart) ? _roundUp(now) : windowStart;

    final anchors = [...fixed]..sort((a, b) => a.start.compareTo(b.start));

    // Split long items into blocks of at most maxBlockMinutes.
    final queue = <FlexibleItem>[
      for (final item in flexible)
        for (final part in _split(item.minutes, maxBlockMinutes))
          FlexibleItem(
            kind: item.kind,
            title: item.title,
            minutes: part,
            refId: item.refId,
          ),
    ];

    final placed = <PlanItem>[];
    final unscheduled = <FlexibleItem>[];

    /// The first anchor that overlaps [start, end), if any.
    PlanItem? clash(DateTime start, DateTime end) {
      for (final a in anchors) {
        if (a.start.isBefore(end) && a.end.isAfter(start)) return a;
      }
      return null;
    }

    for (final item in queue) {
      var start = cursor;
      DateTime? slot;
      while (true) {
        final end = start.add(Duration(minutes: item.minutes));
        if (end.isAfter(windowEnd)) break;
        final blocking = clash(start, end);
        if (blocking == null) {
          slot = start;
          break;
        }
        start = blocking.end;
      }
      if (slot == null) {
        unscheduled.add(item);
        continue;
      }
      final end = slot.add(Duration(minutes: item.minutes));
      placed.add(
        PlanItem(
          kind: item.kind,
          title: item.title,
          start: slot,
          end: end,
          refId: item.refId,
        ),
      );
      final restEnd = end.add(Duration(minutes: restMinutes));
      if (restMinutes > 0 && clash(end, restEnd) == null) {
        placed.add(
          PlanItem(kind: PlanKind.rest, title: '', start: end, end: restEnd),
        );
        cursor = restEnd;
      } else {
        cursor = end;
      }
    }

    // A trailing rest after the last block is noise.
    if (placed.isNotEmpty && placed.last.kind == PlanKind.rest) {
      placed.removeLast();
    }

    final items = [
      for (final a in anchors)
        if (!a.end.isBefore(windowStart) || a.kind == PlanKind.prayer) a,
      ...placed,
    ]..sort((a, b) => a.start.compareTo(b.start));
    return DayPlan(items: items, unscheduled: unscheduled);
  }

  static DateTime _roundUp(DateTime t) {
    final extra = (5 - t.minute % 5) % 5;
    final base = DateTime(t.year, t.month, t.day, t.hour, t.minute);
    final rounded = base.add(Duration(minutes: extra));
    return rounded.isBefore(t) ? rounded.add(const Duration(minutes: 5)) : rounded;
  }

  static List<int> _split(int minutes, int max) {
    if (minutes <= 0) return const [];
    final parts = (minutes / max).ceil();
    final base = minutes ~/ parts;
    final remainder = minutes % parts;
    return [for (var i = 0; i < parts; i++) base + (i < remainder ? 1 : 0)];
  }
}
