// test/location_map_test.dart
//
// Basic smoke tests.  Run with:  flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:location_map/utils/coord_formatter.dart';
import 'package:location_map/models/location_data.dart';
import 'package:location_map/models/map_state.dart';

void main() {
  // ── CoordFormatter ──────────────────────────────────────────────────────
  group('CoordFormatter', () {
    const lat =  51.5074;
    const lon =  -0.1278;

    test('toDD produces expected string', () {
      final s = CoordFormatter.toDD(lat, lon, decimals: 4);
      expect(s, contains('51.5074'));
      expect(s, contains('-0.1278'));
    });

    test('toDM contains degree symbol', () {
      final s = CoordFormatter.toDM(lat, lon);
      expect(s, contains('°'));
      expect(s, contains('N'));
      expect(s, contains('W'));
    });

    test('toDMS contains seconds marker', () {
      final s = CoordFormatter.toDMS(lat, lon);
      expect(s, contains('"'));
    });

    test('toTileRef returns a valid format', () {
      final s = CoordFormatter.toTileRef(lat, lon, zoom: 15);
      expect(s, startsWith('z15/'));
    });
  });

  // ── LocationData ──────────────────────────────────────────────────────────
  group('LocationData', () {
    test('isValid is true for ok status', () {
      final loc = LocationData(
        latitude:  51.5, longitude: -0.1,
        accuracy: 5, altitude: 10,
        speed: 0, heading: 0,
        timestamp: DateTime.now(),
        status: LocationStatus.ok,
      );
      expect(loc.isValid, isTrue);
    });

    test('isValid is false for permissionDenied', () {
      final loc = LocationData.permissionDenied();
      expect(loc.isValid, isFalse);
    });

    test('accuracyDisplay formats correctly', () {
      final loc = LocationData(
        latitude: 0, longitude: 0,
        accuracy: 12, altitude: 0,
        speed: 0, heading: 0,
        timestamp: DateTime.now(),
        status: LocationStatus.ok,
      );
      expect(loc.accuracyDisplay, equals('±12 m'));
    });

    test('speedKmh converts m/s to km/h', () {
      final loc = LocationData(
        latitude: 0, longitude: 0,
        accuracy: 0, altitude: 0,
        speed: 10.0,   // 10 m/s = 36 km/h
        heading: 0,
        timestamp: DateTime.now(),
        status: LocationStatus.ok,
      );
      expect(loc.speedKmh, equals('36.0'));
    });
  });

  // ── MapState ──────────────────────────────────────────────────────────────
  group('MapState', () {
    test('default values', () {
      const s = MapState();
      expect(s.zoom,               equals(15.0));
      expect(s.followMode,         isTrue);
      expect(s.showAccuracyCircle, isTrue);
      expect(s.tileLayer,          equals(TileLayerOption.standard));
    });

    test('copyWith updates single field', () {
      const s = MapState();
      final s2 = s.copyWith(zoom: 10.0, followMode: false);
      expect(s2.zoom,       equals(10.0));
      expect(s2.followMode, isFalse);
      // unchanged
      expect(s2.showAccuracyCircle, isTrue);
    });

    test('MapStateNotifier clamps zoom', () {
      final n = MapStateNotifier();
      n.setZoom(99);
      expect(n.state.zoom, equals(20.0));
      n.setZoom(-5);
      expect(n.state.zoom, equals(1.0));
    });

    test('toggleFollowMode flips value', () {
      final n = MapStateNotifier();
      expect(n.state.followMode, isTrue);
      n.toggleFollowMode();
      expect(n.state.followMode, isFalse);
      n.toggleFollowMode();
      expect(n.state.followMode, isTrue);
    });
  });
}
