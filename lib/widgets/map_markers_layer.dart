// ─────────────────────────────────────────────────────────────────────────────
//  widgets/map_markers_layer.dart  +  models/bookmark.dart (inline)
//
//  Lets users long-press on the map to drop a named pin (bookmark).
//  Bookmarks are stored in Riverpod state (in-memory; persist via
//  shared_preferences if you add that package later).
//
//  Usage in map_screen.dart:
//    1. Add onLongPress: _onMapLongPress to MapOptions
//    2. Add BookmarksLayer() to the flutter_map children list
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

class Bookmark {
  final String  id;
  final String  label;
  final LatLng  position;
  final DateTime createdAt;

  Bookmark({
    required this.id,
    required this.label,
    required this.position,
    required this.createdAt,
  });

  Bookmark copyWith({String? label}) => Bookmark(
        id:        id,
        label:     label ?? this.label,
        position:  position,
        createdAt: createdAt,
      );
}

// ── State ────────────────────────────────────────────────────────────────────

class BookmarkNotifier extends StateNotifier<List<Bookmark>> {
  BookmarkNotifier() : super([]);

  void add(LatLng position, String label) {
    state = [
      ...state,
      Bookmark(
        id:        DateTime.now().millisecondsSinceEpoch.toString(),
        label:     label,
        position:  position,
        createdAt: DateTime.now(),
      ),
    ];
  }

  void remove(String id) =>
      state = state.where((b) => b.id != id).toList();

  void rename(String id, String newLabel) {
    state = state
        .map((b) => b.id == id ? b.copyWith(label: newLabel) : b)
        .toList();
  }

  void clear() => state = [];
}

final bookmarkProvider =
    StateNotifierProvider<BookmarkNotifier, List<Bookmark>>(
  (_) => BookmarkNotifier(),
);

// ── Layer widget ──────────────────────────────────────────────────────────────

/// Drop this inside flutter_map's children list to render all bookmarks.
class BookmarksLayer extends ConsumerWidget {
  const BookmarksLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarkProvider);
    if (bookmarks.isEmpty) return const SizedBox.shrink();

    return MarkerLayer(
      markers: bookmarks.map((b) => _buildMarker(context, ref, b)).toList(),
    );
  }

  Marker _buildMarker(BuildContext ctx, WidgetRef ref, Bookmark b) =>
      Marker(
        point:  b.position,
        width:  160,
        height: 60,
        alignment: Alignment.bottomCenter,
        child: _BookmarkPin(bookmark: b),
      );
}

class _BookmarkPin extends ConsumerWidget {
  final Bookmark bookmark;
  const _BookmarkPin({required this.bookmark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _showOptions(context, ref),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              bookmark.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Pin stem
          Container(
            width: 2,
            height: 10,
            color: theme.colorScheme.error,
          ),
          // Pin tip
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: theme.colorScheme.error,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(bookmarkProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _BookmarkOptionsSheet(
        bookmark: bookmark,
        notifier: notifier,
      ),
    );
  }
}

class _BookmarkOptionsSheet extends StatefulWidget {
  final Bookmark        bookmark;
  final BookmarkNotifier notifier;
  const _BookmarkOptionsSheet(
      {required this.bookmark, required this.notifier});

  @override
  State<_BookmarkOptionsSheet> createState() => _BookmarkOptionsSheetState();
}

class _BookmarkOptionsSheetState extends State<_BookmarkOptionsSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.bookmark.label);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16, 16, 16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Pin',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            decoration: const InputDecoration(
              labelText: 'Label',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Remove',
                    style: TextStyle(color: Colors.red)),
                onPressed: () {
                  widget.notifier.remove(widget.bookmark.id);
                  Navigator.pop(context);
                },
              ),
              FilledButton(
                onPressed: () {
                  widget.notifier.rename(
                      widget.bookmark.id, _ctrl.text.trim());
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Long-press handler (call from MapOptions.onLongPress) ─────────────────────

/// Show a dialog to name a new pin, then add it to the bookmark list.
Future<void> onMapLongPress(
  BuildContext context,
  WidgetRef ref,
  LatLng position,
) async {
  final ctrl = TextEditingController(
    text: '${position.latitude.toStringAsFixed(4)}, '
          '${position.longitude.toStringAsFixed(4)}',
  );

  final label = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Drop a Pin'),
      content: TextField(
        controller: ctrl,
        decoration: const InputDecoration(labelText: 'Pin name'),
        autofocus: true,
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: const Text('Add'),
        ),
      ],
    ),
  );

  if (label != null && label.isNotEmpty) {
    ref.read(bookmarkProvider.notifier).add(position, label);
  }
}
