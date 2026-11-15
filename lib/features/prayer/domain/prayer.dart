import '../../../core/time/day.dart';

/// The five daily prayers, in the order they are prayed.
enum Prayer { fajr, dhuhr, asr, maghrib, isha }

/// How a prayer was prayed.
enum PrayerStatus {
  /// Within its time.
  onTime,

  /// After its time had passed (made up, "qada").
  late,

  /// Not prayed.
  missed,
}

/// What the user logged for one prayer on one day.
class PrayerRecord {
  const PrayerRecord({required this.status, this.inCongregation = false});

  final PrayerStatus status;

  /// Prayed with the congregation (jama'ah), e.g. at the mosque.
  final bool inCongregation;

  /// The prayer was prayed, on time or late.
  bool get isPrayed => status != PrayerStatus.missed;

  @override
  bool operator ==(Object other) =>
      other is PrayerRecord &&
      other.status == status &&
      other.inCongregation == inCongregation;

  @override
  int get hashCode => Object.hash(status, inCongregation);
}

/// Every logged prayer: `yyyy-MM-dd` day key → prayer → record.
typedef PrayerHistory = Map<String, Map<Prayer, PrayerRecord>>;

extension PrayerHistoryX on PrayerHistory {
  /// The records of one day (empty when nothing was logged).
  Map<Prayer, PrayerRecord> on(DateTime day) => this[dayKey(day)] ?? const {};

  PrayerRecord? recordOf(DateTime day, Prayer prayer) => on(day)[prayer];
}
