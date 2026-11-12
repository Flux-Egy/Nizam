import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../time/day.dart';

/// Seven toggle chips, Saturday to Friday, for choosing weekdays.
class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// Selected weekdays (Monday = 1 … Sunday = 7).
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final weekday in weekdayDisplayOrder)
          _DayDot(
            label: weekdayLabel(weekday, context.languageCode, narrow: true),
            tooltip: weekdayLabel(weekday, context.languageCode),
            isSelected: selected.contains(weekday),
            scheme: scheme,
            onTap: () {
              final next = {...selected};
              if (!next.remove(weekday)) next.add(weekday);
              onChanged(next);
            },
          ),
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.tooltip,
    required this.isSelected,
    required this.scheme,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final bool isSelected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? scheme.primary : scheme.surfaceContainerHighest,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// The name of [weekday] (Monday = 1 … Sunday = 7) in the given language.
/// [narrow] returns the one-letter form used in compact calendars.
String weekdayLabel(int weekday, String languageCode, {bool narrow = false}) {
  // 1 January 2024 was a Monday, so this lands on the wanted weekday.
  final date = DateTime(2024, 1, weekday);
  return DateFormat(narrow ? 'EEEEE' : 'EEEE', languageCode).format(date);
}
