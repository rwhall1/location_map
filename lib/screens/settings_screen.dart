// ─────────────────────────────────────────────────────────────────────────────
//  screens/settings_screen.dart
//
//  Lets the user toggle:
//    • Accuracy circle visibility
//    • Compass visibility
//    • Tile layer selection (also available from map AppBar)
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/map_state.dart';
import '../widgets/map_markers_layer.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapState = ref.watch(mapStateProvider);
    final notifier = ref.read(mapStateProvider.notifier);
    final theme    = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Map Display ──────────────────────────────────────────────
          _SectionHeader('Map Display'),

          SwitchListTile(
            title: const Text('Show Accuracy Circle'),
            subtitle: const Text(
                'Displays a circle showing GPS accuracy radius'),
            value: mapState.showAccuracyCircle,
            onChanged: (_) => notifier.toggleAccuracyCircle(),
          ),

          SwitchListTile(
            title: const Text('Show Compass'),
            subtitle: const Text('Shows compass rose in top-right corner'),
            value: mapState.showCompass,
            onChanged: (_) => notifier.toggleCompass(),
          ),

          SwitchListTile(
            title: const Text('Follow My Location'),
            subtitle:
                const Text('Keep map centred on your position'),
            value: mapState.followMode,
            onChanged: (v) => notifier.setFollowMode(v),
          ),

          const Divider(height: 32),

          // ── Tile Layer ──────────────────────────────────────────────
          _SectionHeader('Map Style'),
          const SizedBox(height: 8),

          ...TileLayerOption.values.map((opt) => RadioListTile<TileLayerOption>(
                title: Text(opt.label),
                subtitle: Text(
                  opt.urlTemplate.replaceAll('{z}/{x}/{y}.png', '…'),
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
                value: opt,
                groupValue: mapState.tileLayer,
                onChanged: (v) {
                  if (v != null) notifier.setTileLayer(v);
                },
              )),

          const Divider(height: 32),

          // ── Saved Pins ──────────────────────────────────────────────
          _SectionHeader('Saved Pins'),
          const SizedBox(height: 8),
          _BookmarkList(),

          const Divider(height: 32),

          // ── About ────────────────────────────────────────────────────
          _SectionHeader('About'),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Location Map'),
            subtitle: const Text('v1.0.0  •  Uses OpenStreetMap data'),
          ),
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: const Text('OpenStreetMap'),
            subtitle: const Text('© OpenStreetMap contributors'),
            onTap: () {
              // url_launcher would open https://www.openstreetmap.org
              // Requires url_launcher dependency (already in pubspec.yaml)
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.2,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      );
}

// ── Bookmark list ─────────────────────────────────────────────────────────────

class _BookmarkList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarkProvider);
    final notifier  = ref.read(bookmarkProvider.notifier);

    if (bookmarks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No saved pins yet.\nLong-press on the map to drop a pin.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return Column(
      children: [
        ...bookmarks.map(
          (b) => ListTile(
            dense: true,
            leading: Icon(Icons.place,
                color: Theme.of(context).colorScheme.error),
            title: Text(b.label),
            subtitle: Text(
              '${b.position.latitude.toStringAsFixed(5)}, '
              '${b.position.longitude.toStringAsFixed(5)}',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              tooltip: 'Remove pin',
              onPressed: () => notifier.remove(b.id),
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          icon: const Icon(Icons.delete_sweep_outlined),
          label: const Text('Clear all pins'),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          onPressed: () {
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Clear all pins?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: () {
                      notifier.clear();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
