// ─────────────────────────────────────────────────────────────────────────────
//  widgets/permission_banner.dart
//
//  Shown at the top of the map when location permission is denied or pending.
//  Tapping "Enable" re-triggers the geolocator permission request.
//  Tapping "Dismiss" hides the banner for the session.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/location_data.dart';
import '../services/location_service.dart';

/// Shows itself only when the location stream carries a permissionDenied value.
class PermissionBanner extends ConsumerStatefulWidget {
  const PermissionBanner({super.key});

  @override
  ConsumerState<PermissionBanner> createState() => _PermissionBannerState();
}

class _PermissionBannerState extends ConsumerState<PermissionBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    final locAsync = ref.watch(locationStreamProvider);

    // Only render when we know permission was denied
    final show = locAsync.when(
      data:    (loc) => loc.status == LocationStatus.permissionDenied,
      loading: () => false,
      error:   (_, __) => false,
    );
    if (!show) return const SizedBox.shrink();

    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      elevation: 4,
      color: isDark ? Colors.orange.shade900 : Colors.orange.shade100,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.location_off,
                color: isDark ? Colors.orange.shade200 : Colors.orange.shade800,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Location access denied. '
                  'Tap "Enable" to grant permission.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? Colors.orange.shade100
                        : Colors.orange.shade900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor:
                      isDark ? Colors.orange.shade200 : Colors.orange.shade900,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: () async {
                  final granted = await LocationService.requestPermission();
                  if (granted && mounted) {
                    // Invalidate the stream so it restarts with permission
                    ref.invalidate(locationStreamProvider);
                    setState(() => _dismissed = true);
                  }
                },
                child: const Text('Enable'),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                iconSize: 18,
                icon: const Icon(Icons.close),
                color: isDark ? Colors.orange.shade200 : Colors.orange.shade900,
                onPressed: () => setState(() => _dismissed = true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
