// ─────────────────────────────────────────────────────────────────────────────
//  widgets/search_bar_widget.dart
//
//  Search bar that queries the OSM Nominatim geocoding API and pans the map
//  to the selected result.
//
//  Usage: add <SearchBarWidget(mapController: _mapController)> to the
//  map screen Stack, positioned below the AppBar.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class NominatimResult {
  final String displayName;
  final double lat;
  final double lon;

  const NominatimResult({
    required this.displayName,
    required this.lat,
    required this.lon,
  });

  factory NominatimResult.fromJson(Map<String, dynamic> j) =>
      NominatimResult(
        displayName: j['display_name'] as String,
        lat: double.parse(j['lat'] as String),
        lon: double.parse(j['lon'] as String),
      );
}

class SearchBarWidget extends StatefulWidget {
  final MapController mapController;
  const SearchBarWidget({super.key, required this.mapController});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _controller   = TextEditingController();
  final _focusNode    = FocusNode();
  List<NominatimResult> _results  = [];
  bool _loading  = false;
  bool _expanded = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() { _results = []; });
      return;
    }

    setState(() => _loading = true);

    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q':              query,
          'format':         'json',
          'limit':          '6',
          'addressdetails': '0',
        },
      );

      final resp = await http.get(
        uri,
        headers: {
          // Nominatim usage policy requires a valid User-Agent
          'User-Agent': 'LocationMapFlutterApp/1.0 (contact@example.com)',
        },
      ).timeout(const Duration(seconds: 8));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as List<dynamic>;
        setState(() {
          _results = data
              .map((j) => NominatimResult.fromJson(j as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {
      // Silently ignore network errors in search
    } finally {
      setState(() => _loading = false);
    }
  }

  void _selectResult(NominatimResult result) {
    widget.mapController.move(LatLng(result.lat, result.lon), 14);
    setState(() {
      _results  = [];
      _expanded = false;
      _controller.clear();
    });
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Search input ──────────────────────────────────────────────
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode:  _focusNode,
                  decoration: InputDecoration(
                    hintText: 'Search places…',
                    border:      InputBorder.none,
                    isDense:     true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  textInputAction: TextInputAction.search,
                  onChanged: (v) {
                    setState(() => _expanded = v.isNotEmpty);
                    _search(v);
                  },
                  onSubmitted: _search,
                ),
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (_controller.text.isNotEmpty)
                IconButton(
                  iconSize: 18,
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() { _results = []; _expanded = false; });
                  },
                ),
            ],
          ),
        ),

        // ── Results dropdown ──────────────────────────────────────────
        if (_expanded && _results.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[900] : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _results.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 16),
                itemBuilder: (ctx, i) {
                  final r = _results[i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined, size: 18),
                    title: Text(
                      r.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    subtitle: Text(
                      '${r.lat.toStringAsFixed(4)}, '
                      '${r.lon.toStringAsFixed(4)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontFamily: 'monospace',
                      ),
                    ),
                    onTap: () => _selectResult(r),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
