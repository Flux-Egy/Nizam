import 'dart:math' as math;

/// The Kaaba in Makkah.
const double kaabaLatitude = 21.4225;
const double kaabaLongitude = 39.8262;

/// Direction of the Qibla from a place, in degrees clockwise from true
/// north (0–360). Uses the great-circle (shortest path) bearing.
double qiblaBearing(double latitude, double longitude) {
  const rad = math.pi / 180;
  final dLng = (kaabaLongitude - longitude) * rad;
  final lat = latitude * rad;
  final y = math.sin(dLng);
  final x =
      math.cos(lat) * math.tan(kaabaLatitude * rad) -
      math.sin(lat) * math.cos(dLng);
  final bearing = math.atan2(y, x) / rad;
  return (bearing + 360) % 360;
}

/// Great-circle distance to the Kaaba, in kilometres.
double distanceToKaabaKm(double latitude, double longitude) {
  const rad = math.pi / 180;
  const earthRadiusKm = 6371.0;
  final dLat = (kaabaLatitude - latitude) * rad;
  final dLng = (kaabaLongitude - longitude) * rad;
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(latitude * rad) *
          math.cos(kaabaLatitude * rad) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(a));
}

/// The angle (degrees, −180…180) to turn the phone by so it points at the
/// Qibla, given the phone's [heading] from true north. Positive = clockwise.
double turnTowardsQibla(double qibla, double heading) {
  final diff = (qibla - heading) % 360;
  return diff > 180 ? diff - 360 : diff;
}
