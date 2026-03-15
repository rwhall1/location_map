// ─────────────────────────────────────────────────────────────────────────────
//  lib/utils/app_constants.dart
//
//  All magic numbers and strings in one place.
//  Import this wherever you need a shared constant rather than hard-coding.
// ─────────────────────────────────────────────────────────────────────────────

class AppConstants {
  AppConstants._();

  // ── App info ──────────────────────────────────────────────────────────────
  static const String appName        = 'Location Map';
  static const String appVersion     = '1.0.0';
  static const String appPackageName = 'com.example.location_map';

  // Contact used in Nominatim User-Agent (change to your address)
  static const String nominatimContact = 'your-email@example.com';

  // ── Map defaults ──────────────────────────────────────────────────────────
  static const double defaultZoom    = 15.0;
  static const double minZoom        = 2.0;
  static const double maxZoom        = 20.0;
  static const double zoomStep       = 1.0;

  /// Default map centre shown before a GPS fix arrives (London, UK).
  static const double defaultLat     = 51.5074;
  static const double defaultLon     = -0.1278;

  // ── Location settings ─────────────────────────────────────────────────────
  /// Minimum distance (metres) the device must move before we emit an update.
  static const int distanceFilterMetres = 5;

  /// Interval between location updates (Android).
  static const Duration locationInterval = Duration(seconds: 3);

  /// Pause after receiving a GPS fix before starting tile-load logic.
  static const Duration locationStartupDelay = Duration(milliseconds: 500);

  // ── UI durations ──────────────────────────────────────────────────────────
  static const Duration animationFast   = Duration(milliseconds: 180);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow   = Duration(milliseconds: 600);
  static const Duration pulseInterval   = Duration(milliseconds: 1600);
  static const Duration snackbarDuration = Duration(seconds: 2);

  // ── Accuracy thresholds (metres) ─────────────────────────────────────────
  static const double accuracyHigh   = 10.0;   // green
  static const double accuracyMedium = 50.0;   // orange
  // > accuracyMedium                           // red

  // ── Nominatim ─────────────────────────────────────────────────────────────
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const int    nominatimMaxResults = 6;
  static const Duration nominatimTimeout  = Duration(seconds: 8);

  // ── OSM Attribution ───────────────────────────────────────────────────────
  static const String osmUrl       = 'https://www.openstreetmap.org';
  static const String osmCopyright = '© OpenStreetMap contributors';
}
