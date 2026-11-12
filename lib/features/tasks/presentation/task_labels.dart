import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../domain/task.dart';

/// Display helpers: the text, icon and colour that go with each task enum.

extension TaskPriorityUi on TaskPriority {
  String label(AppLocalizations l10n) => switch (this) {
    TaskPriority.none => l10n.priorityNone,
    TaskPriority.low => l10n.priorityLow,
    TaskPriority.medium => l10n.priorityMedium,
    TaskPriority.high => l10n.priorityHigh,
  };

  Color color(BuildContext context) => switch (this) {
    TaskPriority.none => Theme.of(context).colorScheme.outline,
    TaskPriority.low => context.colors.blue,
    TaskPriority.medium => context.colors.orange,
    TaskPriority.high => context.colors.red,
  };
}

extension TaskCategoryUi on TaskCategory {
  String label(AppLocalizations l10n) => switch (this) {
    TaskCategory.study => l10n.categoryStudy,
    TaskCategory.gym => l10n.categoryGym,
    TaskCategory.home => l10n.categoryHome,
    TaskCategory.personal => l10n.categoryPersonal,
    TaskCategory.deen => l10n.categoryDeen,
  };

  IconData get icon => switch (this) {
    TaskCategory.study => Icons.school_rounded,
    TaskCategory.gym => Icons.fitness_center_rounded,
    TaskCategory.home => Icons.home_rounded,
    TaskCategory.personal => Icons.person_rounded,
    TaskCategory.deen => Icons.mosque_rounded,
  };

  Color color(BuildContext context) => switch (this) {
    TaskCategory.study => context.colors.purple,
    TaskCategory.gym => context.colors.red,
    TaskCategory.home => context.colors.brown,
    TaskCategory.personal => context.colors.blue,
    TaskCategory.deen => context.colors.green,
  };
}

extension RecurrenceTypeUi on RecurrenceType {
  String label(AppLocalizations l10n) => switch (this) {
    RecurrenceType.none => l10n.repeatNone,
    RecurrenceType.daily => l10n.repeatDaily,
    RecurrenceType.weekdays => l10n.repeatWeekdays,
    RecurrenceType.weekly => l10n.repeatWeekly,
    RecurrenceType.monthly => l10n.repeatMonthly,
  };
}

extension QuadrantUi on Quadrant {
  String title(AppLocalizations l10n) => switch (this) {
    Quadrant.doNow => l10n.quadrantDoNow,
    Quadrant.schedule => l10n.quadrantSchedule,
    Quadrant.quick => l10n.quadrantQuick,
    Quadrant.later => l10n.quadrantLater,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    Quadrant.doNow => l10n.quadrantDoNowHint,
    Quadrant.schedule => l10n.quadrantScheduleHint,
    Quadrant.quick => l10n.quadrantQuickHint,
    Quadrant.later => l10n.quadrantLaterHint,
  };

  Color color(BuildContext context) => switch (this) {
    Quadrant.doNow => context.colors.red,
    Quadrant.schedule => context.colors.green,
    Quadrant.quick => context.colors.orange,
    Quadrant.later => context.colors.slate,
  };
}

/// Reminder choices offered in the editor, in minutes before the due time.
const List<int> reminderOptions = [0, 10, 30, 60, 24 * 60];

String reminderLabel(AppLocalizations l10n, int? minutes) => switch (minutes) {
  null => l10n.reminderNone,
  0 => l10n.reminderAtTime,
  10 => l10n.reminder10Min,
  30 => l10n.reminder30Min,
  60 => l10n.reminder1Hour,
  _ => l10n.reminder1Day,
};

/// "Today", "Tomorrow", "Yesterday" or a short date such as "Thu 12 Nov".
String formatDay(AppLocalizations l10n, DateTime day, DateTime today) {
  final diff = daysBetween(today, day);
  return switch (diff) {
    0 => l10n.today,
    1 => l10n.tomorrow,
    -1 => l10n.yesterday,
    _ => DateFormat(
      day.year == today.year ? 'EEE d MMM' : 'd MMM y',
      l10n.localeName,
    ).format(day),
  };
}

String formatTime(AppLocalizations l10n, DateTime time) =>
    DateFormat.jm(l10n.localeName).format(time);

/// The due label of a task, e.g. "Tomorrow · 5:30 PM".
String formatDue(AppLocalizations l10n, Task task, DateTime today) {
  final due = task.dueAt!;
  final day = formatDay(l10n, due, today);
  return task.hasDueTime ? '$day · ${formatTime(l10n, due)}' : day;
}
