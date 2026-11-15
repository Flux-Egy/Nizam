import '../../../l10n/app_localizations.dart';
import '../domain/prayer.dart';
import '../domain/prayer_times.dart';

/// Text for the prayer enums. Free of Flutter widgets, so the notification
/// scheduler can use it too.

/// The prayer's name. On Fridays Dhuhr is called Jumu'ah when [day] is
/// given.
String prayerName(AppLocalizations l10n, Prayer prayer, [DateTime? day]) =>
    switch (prayer) {
      Prayer.fajr => l10n.prayerFajr,
      Prayer.dhuhr when day?.weekday == DateTime.friday => l10n.prayerJumuah,
      Prayer.dhuhr => l10n.prayerDhuhr,
      Prayer.asr => l10n.prayerAsr,
      Prayer.maghrib => l10n.prayerMaghrib,
      Prayer.isha => l10n.prayerIsha,
    };

String prayerStatusLabel(AppLocalizations l10n, PrayerStatus status) =>
    switch (status) {
      PrayerStatus.onTime => l10n.prayerStatusOnTime,
      PrayerStatus.late => l10n.prayerStatusLate,
      PrayerStatus.missed => l10n.prayerStatusMissed,
    };

String calculationMethodLabel(
  AppLocalizations l10n,
  CalculationMethod method,
) => switch (method) {
  CalculationMethod.egyptian => l10n.methodEgyptian,
  CalculationMethod.muslimWorldLeague => l10n.methodMwl,
  CalculationMethod.ummAlQura => l10n.methodUmmAlQura,
  CalculationMethod.karachi => l10n.methodKarachi,
  CalculationMethod.isna => l10n.methodIsna,
};

/// "1 h 20 min" / "45 min" style duration, rounded up to the minute.
String remainingLabel(AppLocalizations l10n, Duration duration) {
  final totalMinutes = (duration.inSeconds / 60).ceil();
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return l10n.minutesShort(minutes);
  return l10n.hoursMinutesShort(hours, minutes);
}
