/// The Islamic (hijri) calendar, computed with the tabular "civil" scheme:
/// 30 years of 354 days, with 11 leap years of 355. It can sit a day off
/// from sighting-based calendars, which is expected for a fully offline
/// app; it is the same scheme most printed calendars use.
library;

/// Julian day number of 1 Muharram 1 AH (16 July 622 CE, civil epoch).
const int _hijriEpoch = 1948440;

/// A date on the hijri calendar.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;

  /// 1 = Muharram … 12 = Dhul-Hijjah.
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// The Julian day number of a Gregorian date (a local-midnight [DateTime]).
int gregorianToJdn(DateTime d) {
  // The standard Richards algorithm, in its non-negative form: Dart's ~/
  // floors negative operands (unlike C's truncating division), and the
  // flipped-sign variant (month - 14) ~/ 12 goes wrong for January and
  // February. With (14 - month) every operand here stays positive.
  final a = (14 - d.month) ~/ 12;
  final y = d.year + 4800 - a;
  final m = d.month + 12 * a - 3;
  return d.day +
      (153 * m + 2) ~/ 5 +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
}

/// The Gregorian date (local midnight) of a Julian day number.
DateTime gregorianFromJdn(int jdn) {
  final a = jdn + 32044;
  final b = (4 * a + 3) ~/ 146097;
  final c = a - (146097 * b) ~/ 4;
  final dd = (4 * c + 3) ~/ 1461;
  final e = c - (1461 * dd) ~/ 4;
  final m = (5 * e + 2) ~/ 153;
  final day = e - (153 * m + 2) ~/ 5 + 1;
  final month = m + 3 - 12 * (m ~/ 10);
  final year = 100 * b + dd - 4800 + m ~/ 10;
  return DateTime(year, month, day);
}

int _hijriToJdn(int year, int month, int day) =>
    day +
    ((59 * (month - 1) + 1) ~/ 2) +
    354 * (year - 1) +
    (3 + 11 * year) ~/ 30 +
    _hijriEpoch -
    1;

/// The hijri date of a Gregorian day.
HijriDate hijriOf(DateTime day) {
  final jdn = gregorianToJdn(day);
  final year = (30 * (jdn - _hijriEpoch) + 10646) ~/ 10631;
  // Walk the months; 12 iterations at most, and no rounding edge cases.
  var month = 1;
  while (month < 12 && jdn >= _hijriToJdn(year, month + 1, 1)) {
    month++;
  }
  final date = jdn - _hijriToJdn(year, month, 1) + 1;
  return HijriDate(year, month, date);
}

/// The Gregorian day of a hijri date.
DateTime gregorianOfHijri(HijriDate h) =>
    gregorianFromJdn(_hijriToJdn(h.year, h.month, h.day));

/// Days in [month] of [year] (30 or 29; Dhul-Hijjah has 30 in leap years).
int hijriMonthLength(int year, int month) {
  if (month % 2 == 1) return 30;
  if (month != 12) return 29;
  return _isLeapYear(year) ? 30 : 29;
}

bool _isLeapYear(int year) => (11 * year + 14) % 30 < 11;

/// A fixed yearly occasion on the hijri calendar.
class IslamicOccasion {
  const IslamicOccasion(this.month, this.day, this.key);

  final int month;
  final int day;

  /// Key into the localised names (`hijriOccasion<key>` in the arb files).
  final String key;
}

/// The occasions the app knows, in calendar order.
const List<IslamicOccasion> islamicOccasions = [
  IslamicOccasion(1, 1, 'newYear'),
  IslamicOccasion(1, 10, 'ashura'),
  IslamicOccasion(3, 12, 'mawlid'),
  IslamicOccasion(7, 27, 'israMiraj'),
  IslamicOccasion(8, 15, 'midShaban'),
  IslamicOccasion(9, 1, 'ramadan'),
  IslamicOccasion(9, 27, 'laylatAlQadr'),
  IslamicOccasion(10, 1, 'eidFitr'),
  IslamicOccasion(12, 9, 'arafah'),
  IslamicOccasion(12, 10, 'eidAdha'),
];

/// Whether [h] is one of the "white days" (13-15 of any hijri month), the
/// days of the full moon on which fasting is recommended.
bool isWhiteDay(HijriDate h) => h.day >= 13 && h.day <= 15;

/// The next [count] white days on or after [from], as Gregorian dates.
List<DateTime> nextWhiteDays(DateTime from, int count) {
  final days = <DateTime>[];
  var cursor = from;
  // White days cluster as 3 a month, so scan day by day; a 45-day window
  // always contains at least 3.
  for (var scanned = 0; scanned < 400 && days.length < count; scanned++) {
    if (isWhiteDay(hijriOf(cursor))) days.add(cursor);
    cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
  }
  return days;
}

/// The next occasion on or after [from], with its Gregorian date.
(IslamicOccasion, DateTime) nextOccasion(DateTime from) {
  final h = hijriOf(from);
  for (final year in [h.year, h.year + 1]) {
    for (final occasion in islamicOccasions) {
      final day = gregorianOfHijri(
        HijriDate(year, occasion.month, occasion.day),
      );
      if (!day.isBefore(from)) return (occasion, day);
    }
  }
  // Unreachable: the loop covers two full hijri years.
  throw StateError('no occasion found');
}
