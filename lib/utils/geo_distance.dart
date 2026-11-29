import 'dart:math';

import 'package:latlong2/latlong.dart' hide Path;

/// Calculates real-world geographic distance and bearing
/// between two GPS coordinates using the Haversine formula.
class GeoDistance {
  static const double earthRadiusKm = 6371.0;

  /// Returns distance in kilometers between two points
  static double calculateDistanceKm(LatLng start, LatLng end) {
    final dLat = _toRadians(end.latitude - start.latitude);
    final dLon = _toRadians(end.longitude - start.longitude);

    final lat1 = _toRadians(start.latitude);
    final lat2 = _toRadians(end.latitude);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Returns compass direction (e.g., "North-East", "South") from start to target
  static String getCompassBearingHint(LatLng tappedPoint, LatLng targetPoint) {
    final dLon = _toRadians(targetPoint.longitude - tappedPoint.longitude);
    final lat1 = _toRadians(tappedPoint.latitude);
    final lat2 = _toRadians(targetPoint.latitude);

    final y = sin(dLon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);

    var bearingDegrees = (_toDegrees(atan2(y, x)) + 360) % 360;

    if (bearingDegrees >= 337.5 || bearingDegrees < 22.5) return 'North';
    if (bearingDegrees >= 22.5 && bearingDegrees < 67.5) return 'North-East';
    if (bearingDegrees >= 67.5 && bearingDegrees < 112.5) return 'East';
    if (bearingDegrees >= 112.5 && bearingDegrees < 157.5) return 'South-East';
    if (bearingDegrees >= 157.5 && bearingDegrees < 202.5) return 'South';
    if (bearingDegrees >= 202.5 && bearingDegrees < 247.5) return 'South-West';
    if (bearingDegrees >= 247.5 && bearingDegrees < 292.5) return 'West';
    return 'North-West';
  }

  static double _toRadians(double degree) => degree * pi / 180.0;
  static double _toDegrees(double radian) => radian * 180.0 / pi;
}
