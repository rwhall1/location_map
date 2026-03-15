// ─────────────────────────────────────────────────────────────────────────────
//  widgets/tile_layer_picker.dart
//
//  AppBar action button that shows a popup menu to switch tile layers.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/map_state.dart';

class TileLayerPickerButton extends StatelessWidget {
  final TileLayerOption current;
  final ValueChanged<TileLayerOption> onChanged;

  const TileLayerPickerButton({
    super.key,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TileLayerOption>(
      tooltip: 'Map style',
      icon: const Icon(Icons.layers_outlined),
      onSelected: onChanged,
      itemBuilder: (_) => TileLayerOption.values
          .map(
            (opt) => PopupMenuItem<TileLayerOption>(
              value: opt,
              child: Row(
                children: [
                  Icon(
                    opt == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: opt == current
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Text(opt.label),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
