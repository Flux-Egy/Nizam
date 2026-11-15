import 'dart:math' as math;

import 'prayer.dart';

/// The conventions different authorities use for Fajr and Isha.
///
/// Fajr and Isha are defined by how far the sun is below the horizon
/// ([fajrAngle], [ishaAngle], in degrees). Umm al-Qura instead puts Isha a
/// fixed [ishaMinutes] after Maghrib.
enum CalculationMethod {
  /// Egyptian General Authority of Survey. The default: the app's home
  /// market.
  egyptian(fajrAngle: 19.5, ishaAngle: 17.5),

  /// Muslim World League, common in Europe and the Far East.
  muslimWorldLeague(fajrAngle: 18, ishaAngle: 17),

  /// Umm al-Qura University, Makkah (Saudi Arabia).
  ummAlQura(fajrAngle: 18.5, ishaMinutes: 90),

  /// University of Islamic Sciences, Karachi.
  karachi(fajrAngle: 18, ishaAngle: 18),

  /// Islamic Society of North America.
  isna(fajrAngle: 15, ishaAngle: 15);

  const CalculationMethod({
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutes,
  });

  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutes;
}

/// How the start of Asr is reckoned: when an object's shadow is once
/// ([standard]: Shafi'i, Maliki, Hanbali) or twice ([hanafi]) its length.
enum AsrMethod {
  standard(1),
  hanafi(2);

  const AsrMethod(this.shadowFactor);

  final int shadowFactor;
}

/// A place prayer times are calculated for.
class PrayerLocation {
  const PrayerLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  /// Shown to the user, e.g. "القاهرة" or "My location".
  final String name;
  final double latitude;
  final double longitude;

  Map<String, Object?> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
  };

  /// Returns `null` for anything that is not a valid location.
  static PrayerLocation? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final name = json['name'];
    final lat = json['latitude'];
    final lng = json['longitude'];
    if (name is! String || lat is! num || lng is! num) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return PrayerLocation(
      name: name,
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PrayerLocation &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);
}

/// The prayer times of one day, as local [DateTime]s rounded to the minute.
class PrayerTimes {
  const PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;

  /// The end of Fajr's time. Not a prayer, but shown alongside them.
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime of(Prayer prayer) => switch (prayer) {
    Prayer.fajr => fajr,
    Prayer.dhuhr => dhuhr,
    Prayer.asr => asr,
    Prayer.maghrib => maghrib,
    Prayer.isha => isha,
  };

  /// The prayer whose time has most recently begun at [now], or `null`
  /// before Fajr.
  Prayer? currentAt(DateTime now) {
    Prayer? current;
    for (final prayer in Prayer.values) {
      if (!now.isBefore(of(prayer))) current = prayer;
    }
    return current;
  }

  /// The first prayer that starts after [now], or `null` after Isha.
  Prayer? nextAfter(DateTime now) {
    for (final prayer in Prayer.values) {
      if (now.isBefore(of(prayer))) return prayer;
    }
    return null;
  }
}

/// Astronomical prayer-time calculation.
///
/// This is the widely used algorithm published by PrayTimes.org: the sun's
/// position comes from a low-precision almanac formula that is accurate to
/// well under a minute for these purposes. Everything runs offline.
abstract final class PrayerCalculator {
  /// Sun's apparent radius plus refraction at the horizon, in degrees.
  static const double _horizon = 0.833;

  /// Times for [day] (only its date is used) at [location].
  ///
  /// The result is in the phone's local time zone, so daylight saving time
  /// is handled by the system rather than by a stored offset.
  static PrayerTimes compute(
    DateTime day,
    PrayerLocation location, {
    CalculationMethod method = CalculationMethod.egyptian,
    AsrMethod asrMethod = AsrMethod.standard,
  }) {
    final lat = location.latitude;
    final lng = location.longitude;
    // Julian date at local noon-ish, shifted by longitude, as PrayTimes does.
    final jd = _julianDate(day.year, day.month, day.day) - lng / (15 * 24);

    double midDay(double t) => _fix(12 - _sun(jd + t).equationOfTime, 24);

    // Hours (local solar time) when the sun is [angle] degrees below the
    // horizon, before noon ([morning]) or after it. NaN where it never is,
    // which happens to Fajr and Isha near the poles in summer.
    // Sunrise and sunset are clamped instead (midnight sun / polar night),
    // so the result is always a usable time.
    double sunAngleTime(
      double angle,
      double t, {
      required bool morning,
      bool clamp = false,
    }) {
      final decl = _sun(jd + t).declination;
      final noon = midDay(t);
      var cosT =
          (-_sin(angle) - _sin(decl) * _sin(lat)) / (_cos(decl) * _cos(lat));
      if (cosT < -1 || cosT > 1) {
        if (!clamp) return double.nan;
        cosT = cosT.clamp(-1.0, 1.0);
      }
      final hours = _acos(cosT) / 15;
      return noon + (morning ? -hours : hours);
    }

    double asrTime(double t) {
      final decl = _sun(jd + t).declination;
      final angle = -_acot(
        asrMethod.shadowFactor + _tan((lat - decl).abs()),
      );
      return sunAngleTime(angle, t, morning: false, clamp: true);
    }

    // First guesses (as day fractions) for where each event falls; one pass
    // from these is accurate enough.
    final sunrise = sunAngleTime(
      _horizon,
      6 / 24,
      morning: true,
      clamp: true,
    );
    final sunset = sunAngleTime(
      _horizon,
      18 / 24,
      morning: false,
      clamp: true,
    );
    final dhuhr = midDay(12 / 24);
    final asr = asrTime(13 / 24);
    var fajr = sunAngleTime(method.fajrAngle, 5 / 24, morning: true);
    var isha = method.ishaMinutes != null
        ? sunset + method.ishaMinutes! / 60
        : sunAngleTime(method.ishaAngle!, 18 / 24, morning: false);

    // High latitudes: Fajr and Isha may not exist, or fall absurdly far
    // from sunrise/sunset. Cap them with the "angle-based" rule: at most
    // angle/60 of the night away from sunrise/sunset.
    final night = 24 - (sunset - sunrise);
    final fajrLimit = method.fajrAngle / 60 * night;
    if (fajr.isNaN || sunrise - fajr > fajrLimit) fajr = sunrise - fajrLimit;
    if (method.ishaMinutes == null) {
      final ishaLimit = method.ishaAngle! / 60 * night;
      if (isha.isNaN || isha - sunset > ishaLimit) isha = sunset + ishaLimit;
    }

    // Local solar hours → UTC hours → local DateTime.
    final midnightUtc = DateTime.utc(day.year, day.month, day.day);
    DateTime toLocal(double hours) {
      final minutes = ((hours - lng / 15) * 60).round();
      return midnightUtc.add(Duration(minutes: minutes)).toLocal();
    }

    return PrayerTimes(
      fajr: toLocal(fajr),
      sunrise: toLocal(sunrise),
      dhuhr: toLocal(dhuhr),
      asr: toLocal(asr),
      maghrib: toLocal(sunset),
      isha: toLocal(isha),
    );
  }

  // ── Sun position ──────────────────────────────────────────────────────

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double declination, double equationOfTime}) _sun(double jd) {
    final d = jd - 2451545.0;
    final g = _fix(357.529 + 0.98560028 * d, 360);
    final q = _fix(280.459 + 0.98564736 * d, 360);
    final l = _fix(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g), 360);
    final e = 23.439 - 0.00000036 * d;
    final ra = _atan2(_cos(e) * _sin(l), _cos(l)) / 15;
    return (
      declination: _asin(_sin(e) * _sin(l)),
      equationOfTime: q / 15 - _fix(ra, 24),
    );
  }

  // ── Degree-based trigonometry ─────────────────────────────────────────

  static const double _rad = math.pi / 180;

  static double _sin(double d) => math.sin(d * _rad);
  static double _cos(double d) => math.cos(d * _rad);
  static double _tan(double d) => math.tan(d * _rad);
  static double _asin(double x) => math.asin(x) / _rad;
  static double _acos(double x) => math.acos(x) / _rad;
  static double _atan2(double y, double x) => math.atan2(y, x) / _rad;
  static double _acot(double x) => math.atan(1 / x) / _rad;

  /// [a] wrapped into `[0, b)`.
  static double _fix(double a, double b) {
    final r = a - b * (a / b).floor();
    return r < 0 ? r + b : r;
  }
}
