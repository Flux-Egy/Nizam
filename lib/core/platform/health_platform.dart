import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether Health Connect can be used on this phone.
enum HealthConnectStatus { available, updateRequired, unavailable }

/// One day of totals read from Health Connect.
class HealthDayData {
  const HealthDayData({
    required this.date,
    this.steps,
    this.distanceM,
    this.activeKcal,
    this.avgHr,
    this.restingHr,
  });

  /// `yyyy-MM-dd`.
  final String date;
  final int? steps;
  final double? distanceM;
  final int? activeKcal;
  final int? avgHr;
  final int? restingHr;
}

/// A night's sleep from Health Connect (often written by a watch).
class SleepData {
  const SleepData({required this.start, required this.end, this.source = ''});

  final DateTime start;
  final DateTime end;
  final String source;
}

/// A weigh-in from Health Connect (a smart scale or another app).
class WeightData {
  const WeightData({required this.time, required this.kg, this.source = ''});

  final DateTime time;
  final double kg;
  final String source;
}

/// Steps and smartwatch data from the phone. Health Connect is Android's
/// shared health store: Samsung Health, Fitbit, Garmin Connect, Mi Fitness,
/// Zepp and others write to it, which is how watch data reaches Nizam. The
/// phone's own step counter is the fallback.
abstract interface class HealthPlatform {
  Future<HealthConnectStatus> status();

  /// Shows Health Connect's permission screen. Returns what was granted
  /// (e.g. `steps`, `sleep`, `weight`).
  Future<Set<String>> requestPermissions();
  Future<Set<String>> grantedPermissions();
  Future<List<HealthDayData>> readDays(int days);
  Future<List<SleepData>> readSleep(int days);
  Future<List<WeightData>> readWeights(int days);

  /// Health Connect's settings (or its store page if it is missing).
  Future<void> openHealthConnect();

  Future<bool> sensorAvailable();
  Future<bool> requestActivityRecognition();

  /// The step counter's total since the phone started, or null.
  Future<int?> sensorSteps();
}

/// [HealthPlatform] talking to `HealthBridge.kt` on the `nizam/health`
/// channel. Every call fails soft: no Health Connect, no permission or no
/// sensor simply means no data.
class ChannelHealthPlatform implements HealthPlatform {
  const ChannelHealthPlatform();

  static const MethodChannel _channel = MethodChannel('nizam/health');

  Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<List<Map<Object?, Object?>>> _list(String method, int days) async =>
      ((await _call<List<Object?>>(method, {'days': days})) ?? const [])
          .whereType<Map<Object?, Object?>>()
          .toList();

  @override
  Future<HealthConnectStatus> status() async =>
      switch (await _call<String>('status')) {
        'available' => HealthConnectStatus.available,
        'update_required' => HealthConnectStatus.updateRequired,
        _ => HealthConnectStatus.unavailable,
      };

  @override
  Future<Set<String>> requestPermissions() async => {
    ...?(await _call<List<Object?>>('requestPermissions'))?.whereType<String>(),
  };

  @override
  Future<Set<String>> grantedPermissions() async => {
    ...?(await _call<List<Object?>>('grantedPermissions'))?.whereType<String>(),
  };

  @override
  Future<List<HealthDayData>> readDays(int days) async => [
    for (final m in await _list('readDays', days))
      HealthDayData(
        date: m['date']! as String,
        steps: (m['steps'] as num?)?.toInt(),
        distanceM: (m['distanceM'] as num?)?.toDouble(),
        activeKcal: (m['activeKcal'] as num?)?.toInt(),
        avgHr: (m['avgHr'] as num?)?.toInt(),
        restingHr: (m['restingHr'] as num?)?.toInt(),
      ),
  ];

  @override
  Future<List<SleepData>> readSleep(int days) async => [
    for (final m in await _list('readSleep', days))
      SleepData(
        start: DateTime.fromMillisecondsSinceEpoch((m['start']! as num).toInt()),
        end: DateTime.fromMillisecondsSinceEpoch((m['end']! as num).toInt()),
        source: (m['source'] as String?) ?? '',
      ),
  ];

  @override
  Future<List<WeightData>> readWeights(int days) async => [
    for (final m in await _list('readWeights', days))
      WeightData(
        time: DateTime.fromMillisecondsSinceEpoch((m['time']! as num).toInt()),
        kg: (m['kg']! as num).toDouble(),
        source: (m['source'] as String?) ?? '',
      ),
  ];

  @override
  Future<void> openHealthConnect() async => _call<void>('openHealthConnect');

  @override
  Future<bool> sensorAvailable() async =>
      await _call<bool>('sensorAvailable') ?? false;

  @override
  Future<bool> requestActivityRecognition() async =>
      await _call<bool>('requestActivityRecognition') ?? false;

  @override
  Future<int?> sensorSteps() async => (await _call<num>('sensorSteps'))?.toInt();
}

/// Tests replace this with a fake.
final healthPlatformProvider = Provider<HealthPlatform>(
  (ref) => const ChannelHealthPlatform(),
);
