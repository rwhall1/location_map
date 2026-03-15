# 📍 Location Map

A Flutter app that shows your real-time GPS location on an
**OpenStreetMap** canvas.  Runs on **Android** and **Web**.

---

## Features

| Feature | Detail |
|---|---|
| Live location | Streams GPS updates via `geolocator` |
| OSM tiles | 4 map styles: Standard, Humanitarian, CyclOSM, Topo |
| Location marker | Animated pulsing dot with heading wedge |
| Accuracy circle | Translucent ring showing GPS precision |
| Info panel | Frosted-glass bottom sheet — lat/lon, accuracy, altitude, speed, heading |
| Follow mode | Map auto-pans to stay centred on you |
| Compass | Rotates with map bearing, tap to reset north |
| Settings screen | Toggle layers, accuracy circle, compass, follow mode |
| PWA | Installable on desktop/mobile from the browser |

---

## Quick Start

### 1. Install Flutter (≥ 3.10)
```bash
# https://docs.flutter.dev/get-started/install
flutter doctor
```

### 2. Get dependencies
```bash
cd location_map
flutter pub get
```

### 3. Run on Android
```bash
# Connect a device or start an emulator first
flutter run -d android
```

### 4. Run on Web
```bash
flutter run -d chrome
# or build for deployment:
flutter build web --release
# then serve the build/web folder
```

---

## Project Structure

```
lib/
├── main.dart                  # App entry point, theme, routes
├── models/
│   ├── location_data.dart     # GPS fix value object
│   └── map_state.dart         # Riverpod state for map UI
├── services/
│   └── location_service.dart  # Geolocator wrapper + Riverpod providers
├── screens/
│   ├── map_screen.dart        # Main map screen
│   └── settings_screen.dart   # Settings
└── widgets/
    ├── location_marker.dart   # Animated pulsing dot
    ├── accuracy_circle.dart   # Accuracy legend
    ├── info_panel.dart        # Bottom frosted-glass panel
    ├── compass_widget.dart    # Rotating compass rose
    └── tile_layer_picker.dart # AppBar tile-layer popup
android/
└── app/src/main/
    └── AndroidManifest.xml    # Location permissions
web/
├── index.html                 # Flutter web bootstrap
└── manifest.json              # PWA manifest
```

---

## Android Permissions

The following permissions are declared in `AndroidManifest.xml`:

| Permission | Purpose |
|---|---|
| `ACCESS_FINE_LOCATION` | High-accuracy GPS |
| `ACCESS_COARSE_LOCATION` | Required alongside fine on API 31+ |
| `INTERNET` | Fetching OSM map tiles |
| `ACCESS_NETWORK_STATE` | Checking connectivity |

Background location is **disabled by default**. To enable it, uncomment
the lines in `AndroidManifest.xml` and add the `background` mode to
the `AndroidSettings` in `location_service.dart`.

---

## Web Permissions

The browser will show its native geolocation prompt on first use.
The app requires the page to be served over **HTTPS** in production
(localhost is exempt during development).

To suppress the browser prompt in development, you can add this to
your dev server headers:
```
Permissions-Policy: geolocation=*
```

---

## Map Tile Attribution

This app uses **OpenStreetMap** data.  Per the
[OSM tile usage policy](https://operations.osmfoundation.org/policies/tiles/),
attribution is displayed in the map via `RichAttributionWidget`.

Tile providers used:
- `tile.openstreetmap.org` – Standard
- `tile.openstreetmap.fr/hot` – Humanitarian
- `tile-cyclosm.openstreetmap.fr` – CyclOSM
- `tile.opentopomap.org` – OpenTopoMap

---

## Dependencies

| Package | Purpose |
|---|---|
| `flutter_map` | OSM tile rendering + layer system |
| `latlong2` | LatLng coordinate type |
| `geolocator` | Cross-platform GPS |
| `permission_handler` | Android/iOS permission flow |
| `flutter_riverpod` | State management |
| `url_launcher` | OSM attribution links |

---

## Building for Release

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```

### Web
```bash
flutter build web --release --web-renderer canvaskit
# Serve build/web/ via any static host (Netlify, Firebase, Nginx…)
```
