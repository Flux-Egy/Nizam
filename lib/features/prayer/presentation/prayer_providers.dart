import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/drift_prayer_repository.dart';
import '../data/prayer_reminder_scheduler.dart';
import '../domain/prayer.dart';
import '../domain/prayer_repository.dart';
import '../domain/prayer_times.dart';

final prayerRepositoryProvider = Provider<PrayerRepository>(
  (ref) => DriftPrayerRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final prayerReminderSchedulerProvider = Provider<PrayerReminderScheduler>(
  (ref) => PrayerReminderScheduler(
    ref.watch(notificationGatewayProvider),
    l10n: () => ref.read(l10nProvider),
    loadSignature: () => ref
        .read(sharedPreferencesProvider)
        .getString('prayer_alerts_signature'),
    saveSignature: (value) => ref
        .read(sharedPreferencesProvider)
        .setString('prayer_alerts_signature', value),
  ),
);

/// Actions on the prayer log and the prayer notifications.
final prayerControllerProvider = Provider<PrayerController>(
  (ref) => PrayerController(ref),
);

class PrayerController {
  PrayerController(this._ref);

  final Ref _ref;

  Future<void> setRecord(DateTime day, Prayer prayer, PrayerRecord? record) =>
      _ref
          .read(prayerRepositoryProvider)
          .setRecord(dateOnly(day), prayer, record);

  /// Rebuilds the prayer and adhkar notifications for the coming days.
  Future<void> resyncReminders() => _ref
      .read(prayerReminderSchedulerProvider)
      .resync(_ref.read(settingsProvider), _ref.read(clockProvider)());
}

/// The location, method and Asr rule prayer times depend on. A record, so
/// providers only recompute when one of them actually changes.
typedef PrayerConfig = ({
  PrayerLocation? location,
  CalculationMethod method,
  AsrMethod asrMethod,
});

final prayerConfigProvider = Provider<PrayerConfig>(
  (ref) => ref.watch(
    settingsProvider.select(
      (s) => (
        location: s.prayerLocation,
        method: s.calculationMethod,
        asrMethod: s.asrMethod,
      ),
    ),
  ),
);

/// Prayer times on [day] at the saved location; `null` until a location has
/// been chosen.
final prayerTimesProvider = Provider.family<PrayerTimes?, DateTime>((
  ref,
  day,
) {
  final config = ref.watch(prayerConfigProvider);
  final location = config.location;
  if (location == null) return null;
  return PrayerCalculator.compute(
    day,
    location,
    method: config.method,
    asrMethod: config.asrMethod,
  );
});

/// Today's prayer times, or `null` without a location.
final todayPrayerTimesProvider = Provider<PrayerTimes?>(
  (ref) => ref.watch(prayerTimesProvider(ref.watch(todayProvider))),
);

/// "Now", refreshed the moment each prayer's time begins.
///
/// Screens that depend on which prayers have started (the checklist, the
/// life score, the "next prayer" card) watch this rather than the clock, so
/// they update on their own at Dhuhr, Asr, and so on.
final prayerNowProvider = NotifierProvider<PrayerNow, DateTime>(
  PrayerNow.new,
);

class PrayerNow extends Notifier<DateTime> {
  @override
  DateTime build() {
    ref.watch(todayProvider);
    final times = ref.watch(todayPrayerTimesProvider);
    final now = ref.watch(clockProvider)();
    final next = times?.nextAfter(now);
    if (times != null && next != null) {
      final timer = Timer(
        times.of(next).difference(now) + const Duration(seconds: 1),
        ref.invalidateSelf,
      );
      ref.onDispose(timer.cancel);
    }
    return now;
  }

  /// Re-reads the clock, e.g. when the app returns from the background.
  void refresh() => ref.invalidateSelf();
}

/// How many past days the prayer log screens look at.
const int prayerHistoryDays = 30;

/// Every prayer logged in the last [prayerHistoryDays] days.
final prayerHistoryProvider = StreamProvider<PrayerHistory>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(prayerRepositoryProvider)
      .watchHistory(since: addDays(today, -prayerHistoryDays));
});

/// One of today's five prayers, ready to show.
class PrayerSlot {
  const PrayerSlot({
    required this.prayer,
    required this.time,
    required this.record,
    required this.hasStarted,
    required this.isNext,
  });

  final Prayer prayer;
  final DateTime time;
  final PrayerRecord? record;

  /// Its time has begun, so it can be logged.
  final bool hasStarted;

  /// The next prayer to come today.
  final bool isNext;

  bool get isPrayed => record?.isPrayed ?? false;
}

/// Today's prayers with what was logged for each; `null` without a
/// location.
final todayPrayersProvider = Provider<List<PrayerSlot>?>((ref) {
  final times = ref.watch(todayPrayerTimesProvider);
  if (times == null) return null;
  final today = ref.watch(todayProvider);
  final now = ref.watch(prayerNowProvider);
  final history = ref.watch(prayerHistoryProvider).value ?? const {};
  final next = times.nextAfter(now);
  return [
    for (final prayer in Prayer.values)
      PrayerSlot(
        prayer: prayer,
        time: times.of(prayer),
        record: history.recordOf(today, prayer),
        hasStarted: !now.isBefore(times.of(prayer)),
        isNext: prayer == next,
      ),
  ];
});

/// The next prayer to come: later today, or tomorrow's Fajr after Isha.
final nextPrayerProvider = Provider<({Prayer prayer, DateTime time})?>((ref) {
  final times = ref.watch(todayPrayerTimesProvider);
  if (times == null) return null;
  final now = ref.watch(prayerNowProvider);
  final next = times.nextAfter(now);
  if (next != null) return (prayer: next, time: times.of(next));
  final tomorrow = ref.watch(
    prayerTimesProvider(addDays(ref.watch(todayProvider), 1)),
  );
  return tomorrow == null ? null : (prayer: Prayer.fajr, time: tomorrow.fajr);
});
