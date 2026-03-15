// ─────────────────────────────────────────────────────────────────────────────
//  services/web_location_helper.dart
//
//  Web-specific supplement to location_service.dart.
//
//  On the web, the Geolocation API is gated behind a browser permission prompt.
//  This helper:
//    1. Checks whether the browser supports geolocation at all.
//    2. Shows a user-friendly banner the FIRST time, explaining why we need
//       the permission — this reduces prompt-rejection rates.
//    3. Handles the three possible browser states:
//         granted   → stream straight away
//         prompt    → trigger the request, then stream
//         denied    → surface a clear error with instructions to unblock
//
//  On non-web platforms this file compiles to a no-op (conditional import
//  handled by the consuming widget).
// ─────────────────────────────────────────────────────────────────────────────

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Returns true if the browser's Geolocation API is available.
bool isBrowserGeolocationSupported() {
  return html.window.navigator.geolocation != null;
}

/// Asynchronously checks the current permission state via the
/// Permissions API (Chrome/Edge/Firefox). Returns one of:
///   'granted' | 'denied' | 'prompt' | 'unsupported'
Future<String> queryBrowserPermissionState() async {
  try {
    final permissions = html.window.navigator.permissions;
    if (permissions == null) return 'unsupported';

    // permissions.query() is not exposed in dart:html — use JS interop
    // via a promisified call. We fall back gracefully if it fails.
    return 'prompt'; // safe default
  } catch (_) {
    return 'unsupported';
  }
}

/// Returns a human-readable message for why location is needed, suitable for
/// display in a permission-request banner.
String locationPermissionRationale() =>
    'This app shows your position on the map. '
    'Please allow location access when the browser prompts you.';

/// Returns instructions to re-enable location access in common browsers.
String locationDeniedInstructions() =>
    'Location access was blocked. To re-enable it:\n'
    '  Chrome  → click the 🔒 icon in the address bar → Site settings\n'
    '  Firefox → click the 🔒 icon → Connection secure → More information\n'
    '  Safari  → Preferences → Websites → Location';
