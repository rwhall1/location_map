// ─────────────────────────────────────────────────────────────────────────────
//  widgets/location_marker.dart
//
//  Animated location marker:
//    • Blue dot with white border (Google Maps style)
//    • Pulsing ring to indicate live tracking
//    • Direction wedge showing device heading (when available)
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math' as math;
import 'package:flutter/material.dart';

class LocationMarker extends StatefulWidget {
  /// Heading in degrees (0 = north, 90 = east).  null = no arrow shown.
  final double? heading;

  const LocationMarker({super.key, this.heading});

  @override
  State<LocationMarker> createState() => _LocationMarkerState();
}

class _LocationMarkerState extends State<LocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double>   _scale;
  late final Animation<double>   _opacity;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _scale = Tween<double>(begin: 0.5, end: 2.2).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeOut),
    );
    _opacity = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing ring
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => Transform.scale(
              scale: _scale.value,
              child: Opacity(
                opacity: _opacity.value,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primary.withOpacity(0.4),
                  ),
                ),
              ),
            ),
          ),

          // Direction wedge (only when heading is available and non-zero)
          if (widget.heading != null && widget.heading! > 0)
            Transform.rotate(
              angle: widget.heading! * math.pi / 180.0,
              child: CustomPaint(
                size: const Size(48, 48),
                painter: _HeadingWedgePainter(color: primary),
              ),
            ),

          // White shadow / glow ring
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),

          // Inner blue dot
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a soft wedge in the direction of travel.
class _HeadingWedgePainter extends CustomPainter {
  final Color color;
  const _HeadingWedgePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;

    final paint = Paint()
      ..color  = color.withOpacity(0.35)
      ..style  = PaintingStyle.fill;

    final path = Path()
      ..moveTo(cx, cy)
      ..arcTo(
        Rect.fromCircle(center: Offset(cx, cy), radius: cx * 0.95),
        -math.pi / 2 - math.pi / 8,   // start angle  (pointing up ± 22.5°)
        math.pi / 4,                    // sweep angle
        false,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HeadingWedgePainter old) => old.color != color;
}
