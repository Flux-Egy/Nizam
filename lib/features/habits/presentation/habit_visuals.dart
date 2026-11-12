import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/weekday_selector.dart';
import '../../../l10n/l10n.dart';
import '../domain/habit.dart';
import '../domain/habit_stats.dart';

/// Icons a habit can use, by the key stored in the database.
///
/// The map is `const` on purpose: Flutter can only strip unused icons from
/// the font ("tree shaking") when every icon is a compile-time constant.
const Map<String, IconData> habitIcons = {
  'star': Icons.star_rounded,
  'bedtime': Icons.bedtime_rounded,
  'sunrise': Icons.wb_twilight_rounded,
  'book': Icons.menu_book_rounded,
  'quran': Icons.auto_stories_rounded,
  'mosque': Icons.mosque_rounded,
  'sparkle': Icons.auto_awesome_rounded,
  'school': Icons.school_rounded,
  'code': Icons.code_rounded,
  'language': Icons.translate_rounded,
  'dumbbell': Icons.fitness_center_rounded,
  'walk': Icons.directions_walk_rounded,
  'run': Icons.directions_run_rounded,
  'water': Icons.water_drop_rounded,
  'food': Icons.restaurant_rounded,
  'fruit': Icons.eco_rounded,
  'meditate': Icons.self_improvement_rounded,
  'journal': Icons.edit_note_rounded,
  'home': Icons.home_rounded,
  'savings': Icons.savings_rounded,
  'family': Icons.family_restroom_rounded,
  'heart': Icons.favorite_rounded,
  'phone_off': Icons.phonelink_erase_rounded,
  'phone': Icons.smartphone_rounded,
  'social': Icons.forum_rounded,
  'game': Icons.sports_esports_rounded,
  'tv': Icons.live_tv_rounded,
  'soda': Icons.local_drink_rounded,
  'fastfood': Icons.fastfood_rounded,
  'sweets': Icons.cake_rounded,
  'smoke': Icons.smoke_free_rounded,
};

IconData habitIcon(String key) => habitIcons[key] ?? Icons.star_rounded;

/// Colours offered in the habit editor (ARGB values).
const List<int> habitColors = [
  0xFF0E8A6E,
  0xFF43A047,
  0xFF7CB342,
  0xFFFFA000,
  0xFFFB8C00,
  0xFFF4511E,
  0xFFE53935,
  0xFFD81B60,
  0xFF8E24AA,
  0xFF5C6BC0,
  0xFF1E88E5,
  0xFF00ACC1,
  0xFF6D4C41,
  0xFF546E7A,
];

/// "Every day", "Sat, Mon, Wed" or "4 times a week".
String frequencyLabel(AppLocalizations l10n, Habit habit) {
  if (habit.isBad) return l10n.badHabitLabel;
  switch (habit.frequency) {
    case HabitFrequency.daily:
      return l10n.frequencyDaily;
    case HabitFrequency.timesPerWeek:
      return l10n.timesPerWeek(habit.timesPerWeek);
    case HabitFrequency.specificDays:
      if (habit.weekdays.length == 7) return l10n.frequencyDaily;
      // List the days in Saturday-first order.
      final names = [
        for (final weekday in const [6, 7, 1, 2, 3, 4, 5])
          if (habit.weekdays.contains(weekday))
            DateFormat(
              'EEE',
              l10n.localeName,
            ).format(DateTime(2024, 1, weekday)),
      ];
      return names.isEmpty ? l10n.frequencySpecificDays : names.join('، ');
  }
}

/// "5 days" / "3 weeks", matching how the habit's streak is counted.
String streakLabel(AppLocalizations l10n, int count, StreakUnit unit) =>
    unit == StreakUnit.weeks ? l10n.weeksCount(count) : l10n.daysCount(count);

/// "9:30 PM" for a minutes-after-midnight value.
String formatMinutesOfDay(AppLocalizations l10n, int minutes) =>
    DateFormat.jm(l10n.localeName)
        .format(DateTime(2024, 1, 1, minutes ~/ 60, minutes % 60));

/// One-letter weekday name, used as a row label in the calendars.
String narrowWeekday(int weekday, String languageCode) =>
    weekdayLabel(weekday, languageCode, narrow: true);
