// ─────────────────────────────────────────────────────────────────────────────
//  utils/coord_formatter.dart
//
//  Helpers for displaying coordinates in multiple formats:
//    • Decimal degrees   (DD)        –  48.858370, 2.294481
//    • Degrees minutes   (DM)        –  48° 51.502' N
//    • Degrees-minutes-seconds (DMS) –  48° 51' 30.1" N
// ─────────────────────────────────────────────────────────────────────────────

class CoordFormatter {
  CoordFormatter._();

  // ── Decimal degrees (default) ─────────────────────────────────────────────

  static String toDD(double lat, double lon, {int decimals = 6}) {
    final latStr = lat.toStringAsFixed(decimals);
    final lonStr = lon.toStringAsFixed(decimals);
    return '$latStr, $lonStr';
  }

  // ── Degrees + decimal minutes ─────────────────────────────────────────────

  static String toDM(double lat, double lon) {
    return '${_dmSingle(lat, isLat: true)}  ${_dmSingle(lon, isLat: false)}';
  }

  static String _dmSingle(double value, {required bool isLat}) {
    final abs    = value.abs();
    final deg    = abs.truncate();
    final min    = (abs - deg) * 60;
    final hemi   = isLat
        ? (value >= 0 ? 'N' : 'S')
        : (value >= 0 ? 'E' : 'W');
    return "$deg° ${min.toStringAsFixed(3)}' $hemi";
  }

  // ── Degrees, minutes, seconds ─────────────────────────────────────────────

  static String toDMS(double lat, double lon) {
    return '${_dmsSingle(lat, isLat: true)}  ${_dmsSingle(lon, isLat: false)}';
  }

  static String _dmsSingle(double value, {required bool isLat}) {
    final abs    = value.abs();
    final deg    = abs.truncate();
    final minFull = (abs - deg) * 60;
    final min    = minFull.truncate();
    final sec    = (minFull - min) * 60;
    final hemi   = isLat
        ? (value >= 0 ? 'N' : 'S')
        : (value >= 0 ? 'E' : 'W');
    return "$deg° $min' ${sec.toStringAsFixed(1)}\" $hemi";
  }

  // ── What3Words-style grid ref (simplified) ────────────────────────────────
  // Returns an OSM zoom-16 tile reference, useful for sharing location.
  static String toTileRef(double lat, double lon, {int zoom = 16}) {
    final n    = (1 << zoom).toDouble();
    final xTile = ((lon + 180) / 360 * n).floor();
    final latRad = lat * 3.141592653589793 / 180.0;
    final yTile  = ((1 - _ln((1 + _sin(latRad)) / (1 - _sin(latRad))) /
                        (2 * 3.141592653589793)) /
                    2 *
                    n)
        .floor();
    return 'z${zoom}/${xTile}/${yTile}';
  }

  static double _sin(double x)  => _mathSin(x);
  static double _ln(double x)   => _mathLog(x);

  // ignore: non_constant_identifier_names
  static double _mathSin(double x) {
    // Inline sin via dart:math (avoids an extra import in this util file)
    double result = 0;
    double term   = x;
    for (int i = 1; i <= 10; i++) {
      result += term;
      term   *= -x * x / ((2 * i) * (2 * i + 1));
    }
    return result;
  }

  // ignore: non_constant_identifier_names
  static double _mathLog(double x) {
    // Newton's method for ln – good enough for tile coords
    if (x <= 0) return double.negativeInfinity;
    double result = 0;
    while (x > 1.5) { x /= 2.718281828; result++; }
    while (x < 0.75) { x *= 2.718281828; result--; }
    // Halley's method refinement
    for (int i = 0; i < 20; i++) {
      final ex = _expApprox(result);
      result += 2 * (x - ex) / (x + ex);
    }
    return result;
  }

  static double _expApprox(double x) {
    double result = 1, term = 1;
    for (int i = 1; i <= 15; i++) {
      term   *= x / i;
      result += term;
    }
    return result;
  }
}
