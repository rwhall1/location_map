// ─────────────────────────────────────────────────────────────────────────────
//  widgets/compass_widget.dart
//
//  Compass rose that rotates with the map bearing.
//  Tap it to reset map rotation to north.
//
//  flutter_map 6+: MapController is NOT a Listenable.
//  We use StreamBuilder on mapController.mapEventStream instead.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class CompassWidget extends StatelessWidget {
  final MapController mapController;
  const CompassWidget({super.key, required this.mapController});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MapEvent>(
      stream: mapController.mapEventStream,
      builder: (context, _) {
        // camera may not be ready on the very first frame
        double rotation = 0;
        try {
          rotation = mapController.camera.rotation;
        } catch (_) {
          return const SizedBox.shrink();
        }

        // Hide when already pointing north
        if (rotation.abs() < 0.5) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => mapController.rotate(0),
          child: Tooltip(
            message: 'Tap to point north',
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Transform.rotate(
                angle: -rotation * math.pi / 180,
                child: CustomPaint(
                  painter: _CompassPainter(
                    northColor: Colors.red,
                    southColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompassPainter extends CustomPainter {
  final Color northColor;
  final Color southColor;
  const _CompassPainter({required this.northColor, required this.southColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 * 0.55;

    final northPaint = Paint()
      ..color = northColor
      ..style = PaintingStyle.fill;
    final southPaint = Paint()
      ..color = southColor
      ..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..color = Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // North arrow
    final north = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx - r * 0.28, cy)
      ..lineTo(cx + r * 0.28, cy)
      ..close();
    canvas.drawPath(north, northPaint);
    canvas.drawPath(north, outlinePaint);

    // South arrow
    final south = Path()
      ..moveTo(cx, cy + r)
      ..lineTo(cx - r * 0.28, cy)
      ..lineTo(cx + r * 0.28, cy)
      ..close();
    canvas.drawPath(south, southPaint);
    canvas.drawPath(south, outlinePaint);

    // Centre dot
    canvas.drawCircle(
        Offset(cx, cy), r * 0.18, Paint()..color = Colors.grey.shade400);

    // 'N' label
    final tp = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(
          color: northColor,
          fontSize: size.width * 0.2,
          fontWeight: FontWeight.bold,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - r - tp.height - 1));
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.northColor != northColor || old.southColor != southColor;
}
