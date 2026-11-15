import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/prayer/domain/qibla.dart';

const cairo = PrayerLocation(
  name: 'Cairo',
  latitude: 30.0444,
  longitude: 31.2357,
);
const makkah = PrayerLocation(
  name: 'Makkah',
  latitude: 21.4225,
  longitude: 39.8262,
);

/// Expects [actual] to be [expected] (UTC) give or take one minute.
void expectAbout(DateTime actual, DateTime expected) {
  final diff = actual.toUtc().difference(expected).inSeconds.abs();
  expect(
    diff,
    lessThanOrEqualTo(60),
    reason: 'got ${actual.toUtc()}, expected $expected',
  );
}

void main() {
  group('PrayerCalculator', () {
    // Reference values from an independent implementation of the same
    // algorithm; they agree with the published Egyptian timetable for Cairo
    // and the Umm al-Qura timetable for Makkah to within a couple of
    // minutes (the authorities add small safety margins).
    test('Cairo, Egyptian method', () {
      final t = PrayerCalculator.compute(DateTime(2026, 1, 14), cairo);
      expectAbout(t.fajr, DateTime.utc(2026, 1, 14, 3, 21));
      expectAbout(t.sunrise, DateTime.utc(2026, 1, 14, 4, 52));
      expectAbout(t.dhuhr, DateTime.utc(2026, 1, 14, 10, 4));
      expectAbout(t.asr, DateTime.utc(2026, 1, 14, 12, 57));
      expectAbout(t.maghrib, DateTime.utc(2026, 1, 14, 15, 16));
      expectAbout(t.isha, DateTime.utc(2026, 1, 14, 16, 38));
    });

    test('Hanafi Asr is later', () {
      final t = PrayerCalculator.compute(
        DateTime(2026, 1, 14),
        cairo,
        asrMethod: AsrMethod.hanafi,
      );
      expectAbout(t.asr, DateTime.utc(2026, 1, 14, 13, 40));
    });

    test('Makkah, Umm al-Qura: Isha is 90 minutes after Maghrib', () {
      final t = PrayerCalculator.compute(
        DateTime(2026, 3, 20),
        makkah,
        method: CalculationMethod.ummAlQura,
      );
      expectAbout(t.fajr, DateTime.utc(2026, 3, 20, 2, 9));
      expectAbout(t.dhuhr, DateTime.utc(2026, 3, 20, 9, 28));
      expectAbout(t.asr, DateTime.utc(2026, 3, 20, 12, 53));
      expectAbout(t.maghrib, DateTime.utc(2026, 3, 20, 15, 32));
      expect(t.isha.difference(t.maghrib), const Duration(minutes: 90));
    });

    test('far east of Greenwich, Fajr falls on the previous UTC day', () {
      const jakarta = PrayerLocation(
        name: 'Jakarta',
        latitude: -6.2088,
        longitude: 106.8456,
      );
      final t = PrayerCalculator.compute(
        DateTime(2026, 1, 14),
        jakarta,
        method: CalculationMethod.muslimWorldLeague,
      );
      expectAbout(t.fajr, DateTime.utc(2026, 1, 13, 21, 33));
      expectAbout(t.dhuhr, DateTime.utc(2026, 1, 14, 5, 2));
      expectAbout(t.maghrib, DateTime.utc(2026, 1, 14, 11, 15));
    });

    test('high latitude in summer still gives Fajr and Isha', () {
      // At 18° Fajr never happens in London in June; the fallback keeps it
      // a sensible time between midnight and sunrise.
      const london = PrayerLocation(
        name: 'London',
        latitude: 51.5074,
        longitude: -0.1278,
      );
      final t = PrayerCalculator.compute(
        DateTime(2026, 6, 21),
        london,
        method: CalculationMethod.muslimWorldLeague,
      );
      expect(t.fajr.isBefore(t.sunrise), isTrue);
      expect(t.sunrise.difference(t.fajr).inHours, lessThan(4));
      expect(t.isha.isAfter(t.maghrib), isTrue);
      expect(t.isha.difference(t.maghrib).inHours, lessThan(4));
    });

    test('times come in order every day of the year', () {
      for (var d = 0; d < 365; d += 5) {
        final day = DateTime(2026, 1, 1 + d);
        final t = PrayerCalculator.compute(day, cairo);
        final ordered = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
        for (var i = 1; i < ordered.length; i++) {
          expect(ordered[i].isAfter(ordered[i - 1]), isTrue, reason: '$day');
        }
      }
    });

    test('current and next prayer', () {
      final t = PrayerCalculator.compute(DateTime(2026, 1, 14), cairo);
      final beforeFajr = t.fajr.subtract(const Duration(minutes: 1));
      expect(t.currentAt(beforeFajr), isNull);
      expect(t.nextAfter(beforeFajr), Prayer.fajr);

      expect(t.currentAt(t.dhuhr), Prayer.dhuhr);
      expect(t.nextAfter(t.dhuhr), Prayer.asr);

      final night = t.isha.add(const Duration(hours: 1));
      expect(t.currentAt(night), Prayer.isha);
      expect(t.nextAfter(night), isNull);
    });
  });

  group('PrayerLocation', () {
    test('round-trips through JSON', () {
      expect(PrayerLocation.fromJson(cairo.toJson()), cairo);
    });

    test('rejects broken values', () {
      expect(PrayerLocation.fromJson(null), isNull);
      expect(PrayerLocation.fromJson({'name': 'x', 'latitude': 'a'}), isNull);
      expect(
        PrayerLocation.fromJson({
          'name': 'x',
          'latitude': 95,
          'longitude': 0,
        }),
        isNull,
      );
    });
  });

  group('Qibla', () {
    test('bearing from well-known cities', () {
      expect(qiblaBearing(30.0444, 31.2357), closeTo(136.1, 0.5)); // Cairo
      expect(qiblaBearing(51.5074, -0.1278), closeTo(119.0, 0.5)); // London
      expect(qiblaBearing(-6.2088, 106.8456), closeTo(295.2, 0.5)); // Jakarta
      expect(qiblaBearing(40.7128, -74.006), closeTo(58.5, 0.5)); // New York
    });

    test('distance from Cairo is about 1,280 km', () {
      expect(distanceToKaabaKm(30.0444, 31.2357), closeTo(1280, 30));
    });

    test('turn angle takes the short way round', () {
      expect(turnTowardsQibla(136, 100), closeTo(36, 1e-9));
      expect(turnTowardsQibla(10, 350), closeTo(20, 1e-9));
      expect(turnTowardsQibla(350, 10), closeTo(-20, 1e-9));
      expect(turnTowardsQibla(136, 136), closeTo(0, 1e-9));
    });
  });
}
