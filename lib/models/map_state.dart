// ─────────────────────────────────────────────────────────────────────────────
//  models/map_state.dart
//
//  Holds UI-level map state: zoom, follow mode, chosen tile layer, etc.
//  Managed by a Riverpod StateNotifier so widgets rebuild only when needed.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Tile layer options ────────────────────────────────────────────────────────

enum TileLayerOption {
  standard('Standard',    'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
  humanitarian('Humanitarian', 'https://a.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png'),
  cyclosm('CyclOSM',     'https://a.tile-cyclosm.openstreetmap.fr/cyclosm/{z}/{x}/{y}.png'),
  openTopo('Topo',       'https://tile.opentopomap.org/{z}/{x}/{y}.png');

  final String label;
  final String urlTemplate;
  const TileLayerOption(this.label, this.urlTemplate);
}

// ── State class ───────────────────────────────────────────────────────────────

@immutable
class MapState {
  final double zoom;
  final bool followMode;          // keep map centred on user location
  final bool showAccuracyCircle;
  final bool showCompass;
  final TileLayerOption tileLayer;

  const MapState({
    this.zoom              = 15.0,
    this.followMode        = true,
    this.showAccuracyCircle = true,
    this.showCompass       = true,
    this.tileLayer         = TileLayerOption.standard,
  });

  MapState copyWith({
    double?          zoom,
    bool?            followMode,
    bool?            showAccuracyCircle,
    bool?            showCompass,
    TileLayerOption? tileLayer,
  }) =>
      MapState(
        zoom:               zoom              ?? this.zoom,
        followMode:         followMode        ?? this.followMode,
        showAccuracyCircle: showAccuracyCircle ?? this.showAccuracyCircle,
        showCompass:        showCompass        ?? this.showCompass,
        tileLayer:          tileLayer          ?? this.tileLayer,
      );
}

// ── Notifier ─────────────────────────────────────────────────────────────────

class MapStateNotifier extends StateNotifier<MapState> {
  MapStateNotifier() : super(const MapState());

  void setZoom(double zoom) =>
      state = state.copyWith(zoom: zoom.clamp(1.0, 20.0));

  void toggleFollowMode() =>
      state = state.copyWith(followMode: !state.followMode);

  void setFollowMode(bool v) =>
      state = state.copyWith(followMode: v);

  void toggleAccuracyCircle() =>
      state = state.copyWith(showAccuracyCircle: !state.showAccuracyCircle);

  void toggleCompass() =>
      state = state.copyWith(showCompass: !state.showCompass);

  void setTileLayer(TileLayerOption layer) =>
      state = state.copyWith(tileLayer: layer);
}

// ── Provider ─────────────────────────────────────────────────────────────────

final mapStateProvider =
    StateNotifierProvider<MapStateNotifier, MapState>(
  (_) => MapStateNotifier(),
);
