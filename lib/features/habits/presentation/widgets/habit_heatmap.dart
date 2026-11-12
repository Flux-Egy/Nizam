import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/habit.dart';
import '../habit_visuals.dart';

/// A GitHub-style calendar: one column per week, one square per day.
///
/// Good habits light up the days they were done. Bad habits show clean days
/// softly and slips in red. Tap a square to toggle that day.
class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.habit,
    required this.logs,
    required this.today,
    this.onToggle,
  });

  final Habit habit;

  /// Logged `yyyy-MM-dd` day keys.
  final Set<String> logs;
  final DateTime today;

  /// Called with the tapped day and whether it is currently logged.
  final void Function(DateTime day, bool logged)? onToggle;

  static const double _cell = 18;
  static const double _gap = 4;
  static const double _labelWidth = 22;
  static const int _maxWeeks = 26;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // As many whole weeks as fit the available width.
        final fit = ((constraints.maxWidth - _labelWidth) / (_cell + _gap))
            .floor();
        final weeks = fit.clamp(4, _maxWeeks);
        final lastWeek = startOfWeek(today);
        final firstWeek = addDays(lastWeek, -7 * (weeks - 1));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month names above the first week of each month.
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _labelWidth),
              child: Row(
                children: [
                  for (var w = 0; w < weeks; w++)
                    SizedBox(
                      width: _cell + _gap,
                      height: 18,
                      child: _monthLabel(firstWeek, w, language, labelStyle),
                    ),
                ],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Weekday initials, Saturday at the top.
                SizedBox(
                  width: _labelWidth,
                  child: Column(
                    children: [
                      for (final weekday in weekdayDisplayOrder)
                        SizedBox(
                          height: _cell + _gap,
                          child: Text(
                            narrowWeekday(weekday, language),
                            style: labelStyle,
                          ),
                        ),
                    ],
                  ),
                ),
                for (var w = 0; w < weeks; w++)
                  Column(
                    children: [
                      for (var d = 0; d < 7; d++)
                        _DayCell(
                          day: addDays(firstWeek, w * 7 + d),
                          habit: habit,
                          logs: logs,
                          today: today,
                          scheme: scheme,
                          onToggle: onToggle,
                        ),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// The month name for week column [w], shown only where a month begins.
  Widget? _monthLabel(
    DateTime firstWeek,
    int w,
    String language,
    TextStyle? style,
  ) {
    final weekStart = addDays(firstWeek, w * 7);
    final weekEnd = addDays(weekStart, 6);
    final startsMonth = w == 0 || weekEnd.day <= 7;
    if (!startsMonth) return null;
    // The label is wider than one column, so let it overflow to the side.
    return OverflowBox(
      maxWidth: (_cell + _gap) * 4,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        DateFormat.MMM(language).format(weekEnd),
        style: style,
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.habit,
    required this.logs,
    required this.today,
    required this.scheme,
    required this.onToggle,
  });

  final DateTime day;
  final Habit habit;
  final Set<String> logs;
  final DateTime today;
  final ColorScheme scheme;
  final void Function(DateTime day, bool logged)? onToggle;

  @override
  Widget build(BuildContext context) {
    final isFuture = day.isAfter(today);
    final isToday = isSameDay(day, today);
    final logged = logs.contains(dayKey(day));
    final tracked = !day.isBefore(dateOnly(habit.startDay));
    final habitColor = context.colors.readable(Color(habit.colorValue));

    final Color fill;
    if (isFuture) {
      fill = scheme.surface.withValues(alpha: 0);
    } else if (habit.isBad) {
      fill = logged
          ? scheme.error
          : tracked
          ? habitColor.withValues(alpha: 0.35)
          : scheme.surfaceContainerHighest;
    } else if (logged) {
      fill = habitColor;
    } else {
      // Days the habit was not scheduled on are drawn fainter.
      fill = scheme.surfaceContainerHighest.withValues(
        alpha: habit.isScheduledOn(day) ? 1 : 0.45,
      );
    }

    final cell = Container(
      width: HabitHeatmap._cell,
      height: HabitHeatmap._cell,
      margin: const EdgeInsets.all(HabitHeatmap._gap / 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(5),
        border: isToday
            ? Border.all(color: scheme.onSurface, width: 1.6)
            : isFuture
            ? Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4))
            : null,
      ),
    );

    if (isFuture || onToggle == null) return cell;
    return Tooltip(
      message: DateFormat.MMMEd(context.languageCode).format(day),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onToggle!(day, logged),
        child: cell,
      ),
    );
  }
}
