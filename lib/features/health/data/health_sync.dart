import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/platform/health_platform.dart';
import '../../../core/time/day.dart';
import '../domain/health.dart';
import 'health_repository.dart';

/// Where steps come from (see `AppSettings.stepSource`).
abstract final class StepSource {
  static const int none = 0;
  static const int healthConnect = 1;
  static const int sensor = 2;
}

/// What one sync brought in.
class HealthSyncResult {
  const HealthSyncResult({
    this.days = 0,
    this.sleeps = 0,
    this.weights = 0,
    this.ok = true,
  });

  final int days;
  final int sleeps;
  final int weights;

  /// False when the source could not be read (no permission, removed…).
  final bool ok;
}

/// Brings steps and smartwatch data into the local database, so history,
/// streaks and charts work offline and in one place.
///
/// - Health Connect: per-day steps, distance, calories and heart rate
///   (replacing the stored day), plus sleep and weigh-ins. Sleep and weight
///   only fill days the user has not logged by hand, so nothing typed in
///   is ever overwritten.
/// - Step sensor: the counter's total since boot is read when the app is
///   opened; the difference from the last reading is added to today. (Steps
///   taken before midnight but read after it count for the new day, which
///   is why Health Connect is preferred.)
class HealthSync {
  HealthSync({
    required HealthPlatform platform,
    required HealthRepository repository,
    required SharedPreferences prefs,
    required DateTime Function() clock,
  }) : _platform = platform,
       _repo = repository,
       _prefs = prefs,
       _clock = clock;

  final HealthPlatform _platform;
  final HealthRepository _repo;
  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  static const String lastSyncKey = 'health_last_sync';
  static const String sensorKey = 'step_sensor_reading';

  DateTime? get lastSync {
    final ms = _prefs.getInt(lastSyncKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<HealthSyncResult> sync(int source, {int days = 30}) async {
    final result = switch (source) {
      StepSource.healthConnect => await _fromHealthConnect(days),
      StepSource.sensor => await _fromSensor(),
      _ => const HealthSyncResult(ok: false),
    };
    if (result.ok) {
      await _prefs.setInt(lastSyncKey, _clock().millisecondsSinceEpoch);
    }
    return result;
  }

  Future<HealthSyncResult> _fromHealthConnect(int days) async {
    if (await _platform.status() != HealthConnectStatus.available) {
      return const HealthSyncResult(ok: false);
    }
    final today = dateOnly(_clock());

    // Daily totals.
    final totals = await _platform.readDays(days);
    for (final d in totals) {
      await _repo.saveHealthDay(
        HealthDay(
          day: parseDayKey(d.date),
          steps: d.steps ?? 0,
          distanceM: d.distanceM ?? 0,
          activeKcal: d.activeKcal ?? 0,
          avgHr: d.avgHr,
          restingHr: d.restingHr,
          source: 'health_connect',
        ),
      );
    }

    // Sleep: the night ending on a day fills that day's bed and wake times,
    // if they are still empty. With several sessions (naps), the longest.
    final sleeps = await _platform.readSleep(days);
    final logs = await _repo
        .watchDayLogs(since: addDays(today, -days))
        .first;
    final longest = <String, SleepData>{};
    for (final s in sleeps) {
      final key = dayKey(s.end);
      final current = longest[key];
      if (current == null ||
          s.end.difference(s.start) > current.end.difference(current.start)) {
        longest[key] = s;
      }
    }
    var sleepsAdded = 0;
    for (final MapEntry(key: key, value: s) in longest.entries) {
      final existing = logs[key] ?? DayLog(day: parseDayKey(key));
      if (existing.bedtimeMinutes != null || existing.wakeMinutes != null) {
        continue;
      }
      await _repo.saveDayLog(
        existing.copyWith(
          bedtimeMinutes: () => s.start.hour * 60 + s.start.minute,
          wakeMinutes: () => s.end.hour * 60 + s.end.minute,
        ),
      );
      sleepsAdded++;
    }

    // Weigh-ins: the latest of each day, on days without one of the user's.
    final weights = await _platform.readWeights(days);
    final logged = {
      for (final w in await _repo.watchWeights().first) dayKey(w.day),
    };
    final latest = <String, WeightData>{};
    for (final w in weights) {
      final key = dayKey(w.time);
      if (latest[key] == null || w.time.isAfter(latest[key]!.time)) {
        latest[key] = w;
      }
    }
    var weightsAdded = 0;
    for (final MapEntry(key: key, value: w) in latest.entries) {
      if (logged.contains(key)) continue;
      await _repo.logWeight(parseDayKey(key), w.kg);
      weightsAdded++;
    }

    return HealthSyncResult(
      days: totals.length,
      sleeps: sleepsAdded,
      weights: weightsAdded,
    );
  }

  Future<HealthSyncResult> _fromSensor() async {
    final total = await _platform.sensorSteps();
    if (total == null) return const HealthSyncResult(ok: false);
    final today = dateOnly(_clock());

    Map<String, Object?>? previous;
    try {
      final raw = _prefs.getString(sensorKey);
      if (raw != null) previous = jsonDecode(raw) as Map<String, Object?>;
    } on Object {
      previous = null;
    }
    final lastTotal = (previous?['total'] as num?)?.toInt();

    // First reading: start counting from now. After a reboot the counter
    // starts again from zero, so all of it is new.
    final added = lastTotal == null
        ? 0
        : total >= lastTotal
        ? total - lastTotal
        : total;

    final stored = await _repo.healthDay(today);
    // Readings are only kept for the sensor's own rows; a Health Connect
    // row for today is left alone.
    if (stored == null || stored.source == 'sensor') {
      await _repo.saveHealthDay(
        HealthDay(
          day: today,
          steps: (stored?.steps ?? 0) + added,
          // About 0.75 m a stride.
          distanceM: ((stored?.steps ?? 0) + added) * 0.75,
          source: 'sensor',
        ),
      );
    }
    await _prefs.setString(
      sensorKey,
      jsonEncode({'total': total, 'day': dayKey(today)}),
    );
    return const HealthSyncResult(days: 1);
  }
}
