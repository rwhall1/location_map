// ─────────────────────────────────────────────────────────────────────────────
//  screens/map_screen.dart
//
//  The main screen.  Hosts:
//    • flutter_map with OpenStreetMap tiles
//    • Real-time user-location marker + accuracy circle
//    • Compass overlay
//    • FAB column: centre-on-me, zoom in, zoom out
//    • Bottom info panel (coords, accuracy, speed, heading)
//    • AppBar with tile-layer switcher and settings link
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/location_data.dart';
import '../models/map_state.dart';
import '../services/location_service.dart';
import '../widgets/location_marker.dart';
import '../widgets/accuracy_circle.dart';
import '../widgets/info_panel.dart';
import '../widgets/compass_widget.dart';
import '../widgets/tile_layer_picker.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/permission_banner.dart';
import '../widgets/map_markers_layer.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late final MapController _mapController;

  // Default centre (London) shown before we get a GPS fix
  static const _defaultCenter = LatLng(51.5074, -0.1278);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────

  /// Pan the map to the given position.
  void _flyTo(LatLng target, {double? zoom}) {
    _mapController.move(
      target,
      zoom ?? ref.read(mapStateProvider).zoom,
    );
  }

  /// Centre on the user's last known location.
  void _centreOnMe() {
    final loc = ref.read(locationStreamProvider).valueOrNull;
    if (loc != null && loc.isValid) {
      _flyTo(LatLng(loc.latitude, loc.longitude));
    }
  }

  void _zoomIn() {
    final z = ref.read(mapStateProvider).zoom + 1;
    ref.read(mapStateProvider.notifier).setZoom(z);
    _mapController.move(_mapController.camera.center, z);
  }

  void _zoomOut() {
    final z = ref.read(mapStateProvider).zoom - 1;
    ref.read(mapStateProvider.notifier).setZoom(z);
    _mapController.move(_mapController.camera.center, z);
  }

  // ── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final mapState   = ref.watch(mapStateProvider);
    final locAsync   = ref.watch(locationStreamProvider);
    final initAsync  = ref.watch(initialPositionProvider);

    // Use stream data, falling back to one-shot initial position while
    // the stream hasnds't delivered its first fix yet.
    final effectiveLoc = locAsync.hasValue && locAsync.value!.isValid
        ? locAsync
        : initAsync.hasValue && initAsync.value != null
            ? AsyncValue.data(initAsync.value!)
            : locAsync;

    // When follow-mode is on and we get a new location, pan the map.
    ref.listen<AsyncValue<LocationData>>(locationStreamProvider, (_, next) {
      if (!mapState.followMode) return;
      next.whenData((loc) {
        if (loc.isValid) {
          _flyTo(LatLng(loc.latitude, loc.longitude));
        }
      });
    });

    // Also fly to initial position when it arrives (before stream fires)
    ref.listen<AsyncValue<LocationData?>>(initialPositionProvider, (_, next) {
      if (!mapState.followMode) return;
      next.whenData((loc) {
        if (loc != null && loc.isValid) {
          _flyTo(LatLng(loc.latitude, loc.longitude));
        }
      });
    });

    // Build layer lists
    final markerLayer = _buildMarkerLayer(effectiveLoc);
    final circleLayer = mapState.showAccuracyCircle
        ? _buildAccuracyLayer(effectiveLoc)
        : null;

    return Scaffold(
      // ── AppBar ──────────────────────────────────────────────────────
      appBar: AppBar(
        title: const Text('My Location'),
        actions: [
          // Tile layer picker
          TileLayerPickerButton(
            current: mapState.tileLayer,
            onChanged: (layer) =>
                ref.read(mapStateProvider.notifier).setTileLayer(layer),
          ),
          // Follow-mode toggle
          IconButton(
            tooltip: mapState.followMode
                ? 'Following – tap to unlock'
                : 'Tap to follow location',
            icon: Icon(
              mapState.followMode
                  ? Icons.gps_fixed
                  : Icons.gps_not_fixed,
              color: mapState.followMode
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            onPressed: () =>
                ref.read(mapStateProvider.notifier).toggleFollowMode(),
          ),
          // Settings
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),

      // ── Body ────────────────────────────────────────────────────────
      body: Stack(
        children: [
          // ── Map ───────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: mapState.zoom,
              minZoom: 2,
              maxZoom: 20,
              // When user manually pans, disable follow mode
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture && mapState.followMode) {
                  ref.read(mapStateProvider.notifier).setFollowMode(false);
                }
                // Keep zoom state in sync
                ref.read(mapStateProvider.notifier).setZoom(pos.zoom ?? mapState.zoom);
              },
              // Long-press drops a named bookmark pin
              onLongPress: (_, latLng) =>
                  onMapLongPress(context, ref, latLng),
            ),
            children: [
              // Tile layer
              TileLayer(
                urlTemplate: mapState.tileLayer.urlTemplate,
                userAgentPackageName: 'com.example.location_map',
                maxZoom: 20,
                tileProvider: NetworkTileProvider(),
              ),
              // Accuracy circle (below marker)
              if (circleLayer != null) circleLayer,
              // Bookmark pins
              const BookmarksLayer(),
              // Location marker
              markerLayer,
              // OSM attribution (required by OSM tile usage policy)
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    '© OpenStreetMap contributors',
                    onTap: () {/* url_launcher call */},
                  ),
                ],
              ),
            ],
          ),

          // ── Compass ──────────────────────────────────────────────
          if (mapState.showCompass)
            Positioned(
              top: 12,
              right: 12,
              child: CompassWidget(mapController: _mapController),
            ),

          // ── Permission denied banner ─────────────────────────────
          const Positioned(
            top: 0, left: 0, right: 0,
            child: PermissionBanner(),
          ),

          // ── Search bar ───────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 60,   // leave room for compass
            child: SearchBarWidget(mapController: _mapController),
          ),

          // ── Info panel ──────────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: InfoPanel(locationAsync: effectiveLoc),
          ),
        ],
      ),

      // ── FABs ────────────────────────────────────────────────────────
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Centre on me
            FloatingActionButton(
              heroTag: 'centre',
              tooltip: 'Centre on my location',
              onPressed: _centreOnMe,
              child: const Icon(Icons.my_location),
            ),
            const SizedBox(height: 8),
            // Zoom in
            FloatingActionButton.small(
              heroTag: 'zoom_in',
              tooltip: 'Zoom in',
              onPressed: _zoomIn,
              child: const Icon(Icons.add),
            ),
            const SizedBox(height: 4),
            // Zoom out
            FloatingActionButton.small(
              heroTag: 'zoom_out',
              tooltip: 'Zoom out',
              onPressed: _zoomOut,
              child: const Icon(Icons.remove),
            ),
          ],
        ),
      ),
    );
  }

  // ── Layer builders ─────────────────────────────────────────────────

  Widget _buildMarkerLayer(AsyncValue<LocationData> locAsync) {
    return locAsync.when(
      data: (loc) {
        if (!loc.isValid) return const SizedBox.shrink();
        return MarkerLayer(
          markers: [
            Marker(
              point: LatLng(loc.latitude, loc.longitude),
              width: 48,
              height: 48,
              child: LocationMarker(heading: loc.heading),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildAccuracyLayer(AsyncValue<LocationData> locAsync) {
    return locAsync.when(
      data: (loc) {
        if (!loc.isValid || loc.accuracy <= 0) {
          return const SizedBox.shrink();
        }
        return CircleLayer(
          circles: [
            CircleMarker(
              point:  LatLng(loc.latitude, loc.longitude),
              radius: loc.accuracy,          // metres
              useRadiusInMeter: true,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withOpacity(0.15),
              borderColor: Theme.of(context)
                  .colorScheme
                  .primary
                  .withOpacity(0.5),
              borderStrokeWidth: 1.5,
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error:   (_, __) => const SizedBox.shrink(),
    );
  }
}
