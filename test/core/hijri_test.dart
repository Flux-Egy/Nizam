import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/hijri.dart';

void main() {
  group('hijriOf', () {
    test('known anchors of the civil calendar', () {
      // 1 Ramadan 1446 = 1 March 2025.
      expect(hijriOf(DateTime(2025, 3, 1)), const HijriDate(1446, 9, 1));
      // 1 Muharram 1447 = 27 June 2025 on the civil (tabular) calendar;
      // sighting-based calendars had it a day earlier.
      expect(hijriOf(DateTime(2025, 6, 27)), const HijriDate(1447, 1, 1));
      // 1 Shawwal 1446 (Eid al-Fitr) = 31 March 2025 on the civil calendar
      // (30 March by sighting; Ramadan has 30 days in the tabular scheme).
      expect(hijriOf(DateTime(2025, 3, 31)), const HijriDate(1446, 10, 1));
    });

    test('round trip hijri -> gregorian -> hijri', () {
      for (final h in [
        const HijriDate(1446, 9, 1),
        const HijriDate(1447, 1, 13),
        const HijriDate(1447, 12, 10),
        const HijriDate(1448, 6, 29),
      ]) {
        expect(hijriOf(gregorianOfHijri(h)), h);
      }
    });

    test('month lengths alternate, Dhul-Hijjah follows leap years', () {
      expect(hijriMonthLength(1447, 1), 30);
      expect(hijriMonthLength(1447, 2), 29);
      // 1447 is a leap year in the civil scheme.
      expect(hijriMonthLength(1447, 12), 30);
      expect(hijriMonthLength(1446, 12), 29);
    });
  });

  group('white days', () {
    test('13-15 are white days, 12 and 16 are not', () {
      expect(isWhiteDay(const HijriDate(1447, 5, 13)), isTrue);
      expect(isWhiteDay(const HijriDate(1447, 5, 15)), isTrue);
      expect(isWhiteDay(const HijriDate(1447, 5, 12)), isFalse);
      expect(isWhiteDay(const HijriDate(1447, 5, 16)), isFalse);
    });

    test('nextWhiteDays returns ascending white days', () {
      final days = nextWhiteDays(DateTime(2025, 3, 1), 6);
      expect(days.length, 6);
      for (final d in days) {
        expect(isWhiteDay(hijriOf(d)), isTrue);
      }
      for (var i = 1; i < days.length; i++) {
        expect(days[i].isAfter(days[i - 1]), isTrue);
      }
    });
  });

  group('nextOccasion', () {
    test('Ramadan comes after mid-Shaban', () {
      final (occasion, day) = nextOccasion(DateTime(2025, 3, 1));
      expect(occasion.key, 'ramadan');
      expect(day, DateTime(2025, 3, 1));
    });

    test('wraps into the next hijri year', () {
      final (occasion, _) = nextOccasion(DateTime(2025, 6, 28));
      expect(occasion.key, 'ashura');
    });
  });
}
