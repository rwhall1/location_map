// ─────────────────────────────────────────────────────────────────────────────
//  widgets/coordinate_display.dart
//
//  Tappable coordinate chip inside the info panel.
//  Each tap cycles through DD → DM → DMS → DD formats.
//  Long-press copies to clipboard.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/coord_formatter.dart';

enum _CoordFormat { dd, dm, dms }

class CoordinateDisplay extends StatefulWidget {
  final double latitude;
  final double longitude;

  const CoordinateDisplay({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<CoordinateDisplay> createState() => _CoordinateDisplayState();
}

class _CoordinateDisplayState extends State<CoordinateDisplay> {
  _CoordFormat _format = _CoordFormat.dd;

  String get _formatted => switch (_format) {
        _CoordFormat.dd  => CoordFormatter.toDD(widget.latitude, widget.longitude),
        _CoordFormat.dm  => CoordFormatter.toDM(widget.latitude, widget.longitude),
        _CoordFormat.dms => CoordFormatter.toDMS(widget.latitude, widget.longitude),
      };

  String get _formatLabel => switch (_format) {
        _CoordFormat.dd  => 'DD',
        _CoordFormat.dm  => 'DM',
        _CoordFormat.dms => 'DMS',
      };

  void _nextFormat() {
    setState(() {
      _format = _CoordFormat
          .values[(_format.index + 1) % _CoordFormat.values.length];
    });
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _formatted));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied: $_formatted'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap:      _nextFormat,
      onLongPress: _copyToClipboard,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withOpacity(0.4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Format badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color:        theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _formatLabel,
                style: TextStyle(
                  color:      theme.colorScheme.onPrimary,
                  fontSize:   9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Coordinate text
            Text(
              _formatted,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                fontSize:   12,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.copy_outlined,
              size: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
