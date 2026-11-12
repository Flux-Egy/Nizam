/// Small, dependency-free helpers for working with calendar days.
///
/// Throughout the app a "day" is a local [DateTime] at midnight, and it is
/// persisted as a `yyyy-MM-dd` string (a "day key"). Storing days as text
/// keeps them independent of time zones and DST shifts.
library;

/// Strips the time part, returning local midnight of [d].
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Formats [d] as a `yyyy-MM-dd` key.
String dayKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Parses a `yyyy-MM-dd` key back into a local-midnight [DateTime].
DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Adds [days] calendar days to [day].
///
/// Uses the calendar constructor instead of `Duration(days: n)` so that a
/// 23- or 25-hour DST day never shifts the result onto the wrong date.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Whole calendar days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Weekdays in the order an Egyptian week is displayed: Saturday → Friday.
/// Values follow Dart's convention (Monday = 1 … Sunday = 7).
const List<int> weekdayDisplayOrder = [
  DateTime.saturday,
  DateTime.sunday,
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
];

/// The Saturday that starts the week containing [day].
DateTime startOfWeek(DateTime day) {
  final d = dateOnly(day);
  // Saturday = 6 in Dart. Days elapsed since the most recent Saturday:
  final sinceSaturday = (d.weekday - DateTime.saturday + 7) % 7;
  return addDays(d, -sinceSaturday);
}

/// Packs a set of weekdays (1–7) into a bitmask for storage.
int weekdaysToMask(Iterable<int> weekdays) {
  var mask = 0;
  for (final w in weekdays) {
    mask |= 1 << (w - 1);
  }
  return mask;
}

/// Unpacks a bitmask written by [weekdaysToMask].
Set<int> weekdaysFromMask(int mask) => {
  for (var w = 1; w <= 7; w++)
    if (mask & (1 << (w - 1)) != 0) w,
};
