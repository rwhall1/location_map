// ─────────────────────────────────────────────────────────────────────────────
//  widgets/info_panel.dart
//
//  Frosted-glass bottom panel showing:
//    lat / lon  |  accuracy  |  altitude  |  speed  |  heading
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';

import '../models/location_data.dart';
import 'accuracy_circle.dart';
import 'coordinate_display.dart';

class InfoPanel extends ConsumerWidget {
  final AsyncValue<LocationData> locationAsync;

  const InfoPanel({super.key, required this.locationAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? Colors.black : Colors.white).withOpacity(0.72),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outline.withOpacity(0.2),
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: locationAsync.when(
            data:    (loc) => _DataRow(loc: loc),
            loading: () => const _LoadingRow(),
            error:   (e, _) => _ErrorRow(error: e),
          ),
        ),
      ),
    );
  }
}

// ── Data row ──────────────────────────────────────────────────────────────────

class _DataRow extends StatelessWidget {
  final LocationData loc;
  const _DataRow({required this.loc});

  @override
  Widget build(BuildContext context) {
    if (!loc.isValid) {
      return _errorMessage(context, _statusMessage(loc.status));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Coordinates ──────────────────────────────────────────────
        Row(
          children: [
            const Icon(Icons.location_on, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: CoordinateDisplay(
                latitude:  loc.latitude,
                longitude: loc.longitude,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // ── Stats row ────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Stat(
              icon: Icons.radar,
              label: 'Accuracy',
              value: loc.accuracyDisplay,
              trailing: AccuracyLegend(accuracyMetres: loc.accuracy),
            ),
            _Stat(
              icon: Icons.terrain,
              label: 'Altitude',
              value: '${loc.altitude.toStringAsFixed(0)} m',
            ),
            _Stat(
              icon: Icons.speed,
              label: 'Speed',
              value: '${loc.speedKmh} km/h',
            ),
            _Stat(
              icon: Icons.explore,
              label: 'Heading',
              value: _headingLabel(loc.heading),
            ),
          ],
        ),
      ],
    );
  }

  String _headingLabel(double h) {
    const dirs = ['N','NE','E','SE','S','SW','W','NW','N'];
    final idx = ((h + 22.5) / 45).floor() % 8;
    return '${h.toStringAsFixed(0)}° ${dirs[idx]}';
  }

  String _statusMessage(LocationStatus s) => switch (s) {
        LocationStatus.permissionDenied => 'Location permission denied',
        LocationStatus.serviceDisabled  => 'Location services disabled',
        _                               => 'Waiting for location…',
      };

  Widget _errorMessage(BuildContext ctx, String msg) => Row(
        children: [
          const Icon(Icons.location_off, size: 16, color: Colors.red),
          const SizedBox(width: 8),
          Text(msg, style: Theme.of(ctx).textTheme.bodyMedium),
        ],
      );
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _Stat extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Widget?  trailing;

  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.primary),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 9,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(height: 2),
          trailing!,
        ],
      ],
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(
            'Acquiring location…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      );
}

class _ErrorRow extends StatelessWidget {
  final Object error;
  const _ErrorRow({required this.error});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Location error: $error',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.red),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
}
