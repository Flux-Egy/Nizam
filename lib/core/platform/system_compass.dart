import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One compass reading.
class CompassReading {
  const CompassReading({required this.heading, required this.accuracy});

  /// Degrees clockwise from true north, 0–360.
  final double heading;

  /// Android sensor accuracy: 0 (unreliable) … 3 (high). Below 2 the user
  /// should calibrate by moving the phone in a figure of eight.
  final int accuracy;

  bool get needsCalibration => accuracy < 2;
}

/// The phone's heading, read from the rotation-vector sensor by a few lines
/// of Kotlin in `MainActivity`. Only runs while something listens.
abstract final class SystemCompass {
  static const EventChannel _channel = EventChannel('nizam/compass');

  /// Readings for a phone at [latitude], [longitude] (used to correct
  /// magnetic north to true north). Emits an error when the phone has no
  /// compass.
  static Stream<CompassReading> readings(double latitude, double longitude) =>
      _channel
          .receiveBroadcastStream({
            'latitude': latitude,
            'longitude': longitude,
          })
          .map((event) {
            final map = event as Map<Object?, Object?>;
            return CompassReading(
              heading: (map['heading']! as num).toDouble(),
              accuracy: (map['accuracy'] as num?)?.toInt() ?? 3,
            );
          });
}

/// Where compass readings come from. Tests replace it with a fake stream.
final compassSourceProvider =
    Provider<Stream<CompassReading> Function(double, double)>(
      (ref) => SystemCompass.readings,
    );
