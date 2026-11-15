import 'package:flutter/services.dart';

/// A one-off reading of where the phone is, used to calculate prayer times
/// and the Qibla. Nothing is tracked in the background.
///
/// Talks to a few lines of Kotlin in `MainActivity` over the same method
/// channel as `SystemColors`. Only coarse (network) location is requested:
/// prayer times barely change within a few kilometres.
abstract final class SystemLocation {
  static const MethodChannel _channel = MethodChannel('nizam/system');

  /// Asks for permission if needed, then returns the current position, or
  /// `null` when permission is refused, location is off, or nothing arrives
  /// within [timeout].
  static Future<({double latitude, double longitude})?> current({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    try {
      final result = await _channel
          .invokeMapMethod<String, double>('currentLocation')
          .timeout(timeout, onTimeout: () => null);
      final lat = result?['latitude'];
      final lng = result?['longitude'];
      if (lat == null || lng == null) return null;
      return (latitude: lat, longitude: lng);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
