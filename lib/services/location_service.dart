// ─────────────────────────────────────────────────────────────────────────────
//  services/location_service.dart
//
//  Wraps geolocator to:
//    • Request permissions on Android / iOS / Web
//    • Expose a stream of [LocationData] via a Riverpod StreamProvider
//    • Expose a one-shot "get current position" future
//    • Handle all error states gracefully
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/location_data.dart';

// ── Accuracy settings ────────────────────────────────────────────────────────

/// Android: fine accuracy + foreground only.
/// Note: NOT const — ForegroundNotificationConfig is not a const constructor.
final _androidSettings = AndroidSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 0,
  intervalDuration: const Duration(seconds: 3),
  foregroundNotificationConfig: const ForegroundNotificationConfig(
    notificationTitle: 'Location Map',
    notificationText: 'Tracking your location',
    enableWakeLock: false,
  ),
);

/// Web / other platforms.
const _webSettings = LocationSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 0,
);

// ── Service class ────────────────────────────────────────────────────────────

class LocationService {
  /// Request location permissions.
  /// Returns true when permission is granted.
  static Future<bool> requestPermission() async {
    // On web, geolocator handles permission via the browser prompt.
    if (kIsWeb) return true;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Get a single current position (one-shot).
  /// geolocator 11 removed the locationSettings param from getCurrentPosition;
  /// use desiredAccuracy instead.
  static Future<Position?> getCurrentPosition() async {
    final granted = await requestPermission();
    if (!granted) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  /// Continuous stream of [LocationData].
  static Stream<LocationData> positionStream() async* {
    final granted = await requestPermission();
    if (!granted) {
      yield LocationData.permissionDenied();
      return;
    }

    final LocationSettings settings =
        kIsWeb ? _webSettings : _androidSettings;

    await for (final pos in Geolocator.getPositionStream(
      locationSettings: settings,
    )) {
      yield LocationData(
        latitude:  pos.latitude,
        longitude: pos.longitude,
        accuracy:  pos.accuracy,
        altitude:  pos.altitude,
        speed:     pos.speed,
        heading:   pos.heading,
        timestamp: pos.timestamp,
        status:    LocationStatus.ok,
      );
    }
  }
}

// ── Riverpod providers ───────────────────────────────────────────────────────

/// Streams real-time location updates.
final locationStreamProvider = StreamProvider<LocationData>((ref) {
  return LocationService.positionStream();
});

/// One-shot async provider for the initial position (used while stream loads).
final initialPositionProvider = FutureProvider<LocationData?>((ref) async {
  final pos = await LocationService.getCurrentPosition();
  if (pos == null) return null;
  return LocationData(
    latitude:  pos.latitude,
    longitude: pos.longitude,
    accuracy:  pos.accuracy,
    altitude:  pos.altitude,
    speed:     pos.speed,
    heading:   pos.heading,
    timestamp: pos.timestamp,
    status:    LocationStatus.ok,
  );
});

