import 'package:flutter/services.dart';

/// One app's screen time today.
class AppUsage {
  const AppUsage({required this.label, required this.minutes});

  final String label;
  final int minutes;
}

/// Today's screen time from the phone's usage stats (Android only). The
/// user grants access in the system settings; [granted] is false until then.
class ScreenTime {
  const ScreenTime({
    required this.granted,
    this.totalMinutes = 0,
    this.topApps = const [],
  });

  final bool granted;
  final int totalMinutes;
  final List<AppUsage> topApps;
}

/// Talks to the "nizam/usage" channel (see UsageStatsBridge.kt).
abstract final class UsageStats {
  static const MethodChannel _channel = MethodChannel('nizam/usage');

  static Future<bool> hasPermission() async {
    try {
      return await _channel.invokeMethod<bool>('hasPermission') ?? false;
    } on Object {
      return false;
    }
  }

  /// Opens the system screen where usage access is granted.
  static Future<void> openSettings() =>
      _channel.invokeMethod<void>('openSettings');

  /// Today's totals, or [ScreenTime.granted] false when access is missing.
  static Future<ScreenTime> readDay() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>('readDay');
      if (raw == null || raw['granted'] != true) {
        return const ScreenTime(granted: false);
      }
      final apps = [
        for (final app in (raw['apps'] as List? ?? const []))
          if (app case {'label': String label, 'minutes': num minutes})
            AppUsage(label: label, minutes: minutes.toInt()),
      ];
      return ScreenTime(
        granted: true,
        totalMinutes: (raw['totalMinutes'] as num?)?.toInt() ?? 0,
        topApps: apps,
      );
    } on Object {
      return const ScreenTime(granted: false);
    }
  }
}
