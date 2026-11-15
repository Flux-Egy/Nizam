import 'prayer.dart';

/// Storage contract for the prayer log.
abstract interface class PrayerRepository {
  /// Every logged prayer on or after [since].
  Stream<PrayerHistory> watchHistory({required DateTime since});

  /// Logs [prayer] on [day] as [record], or clears it when [record] is null.
  Future<void> setRecord(DateTime day, Prayer prayer, PrayerRecord? record);
}
