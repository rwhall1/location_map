// ─────────────────────────────────────────────────────────────────────────────
//  models/location_data.dart
//
//  Immutable value object carrying a GPS fix plus its status.
// ─────────────────────────────────────────────────────────────────────────────

enum LocationStatus {
  ok,
  permissionDenied,
  serviceDisabled,
  unknown,
}

class LocationData {
  final double latitude;
  final double longitude;
  final double accuracy;   // metres
  final double altitude;   // metres
  final double speed;      // m/s
  final double heading;    // degrees (0 = north)
  final DateTime timestamp;
  final LocationStatus status;

  const LocationData({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    required this.speed,
    required this.heading,
    required this.timestamp,
    required this.status,
  });

  /// Convenience factory for a permission-denied sentinel.
  factory LocationData.permissionDenied() => LocationData(
        latitude:  0,
        longitude: 0,
        accuracy:  0,
        altitude:  0,
        speed:     0,
        heading:   0,
        timestamp: DateTime.now(),
        status:    LocationStatus.permissionDenied,
      );

  /// Fallback location (null island – 0,0) when nothing is available yet.
  factory LocationData.unknown() => LocationData(
        latitude:  0,
        longitude: 0,
        accuracy:  0,
        altitude:  0,
        speed:     0,
        heading:   0,
        timestamp: DateTime.now(),
        status:    LocationStatus.unknown,
      );

  bool get isValid => status == LocationStatus.ok;

  String get speedKmh =>
      (speed * 3.6).toStringAsFixed(1);

  String get accuracyDisplay =>
      accuracy < 1000
          ? '±${accuracy.toStringAsFixed(0)} m'
          : '±${(accuracy / 1000).toStringAsFixed(1)} km';

  @override
  String toString() =>
      'LocationData(${latitude.toStringAsFixed(6)}, '
      '${longitude.toStringAsFixed(6)}, '
      'acc=${accuracyDisplay}, status=$status)';
}
