// ─────────────────────────────────────────────────────────────────────────────
//  widgets/accuracy_circle.dart
//  (Accuracy rendering is handled inline in map_screen.dart via CircleLayer,
//   but this file provides a standalone legend widget for the info panel.)
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// A small coloured dot + label used in the info panel.
class AccuracyLegend extends StatelessWidget {
  final double accuracyMetres;
  const AccuracyLegend({super.key, required this.accuracyMetres});

  Color _color() {
    if (accuracyMetres < 10)  return Colors.green;
    if (accuracyMetres < 50)  return Colors.orange;
    return Colors.red;
  }

  String _label() {
    if (accuracyMetres < 10)  return 'High';
    if (accuracyMetres < 50)  return 'Medium';
    return 'Low';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            color: _color(),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          _label(),
          style: TextStyle(
            fontSize: 11,
            color: _color(),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
