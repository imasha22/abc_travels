import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/categories.dart';
import '../core/place_filter.dart';
import '../data/places_data.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../widgets/place_image.dart';
import 'destination_detail_screen.dart';

/// Map tab: OpenStreetMap with a pin for every destination.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _sriLanka = LatLng(7.8731, 80.7718);

  final _mapController = MapController();
  final _searchCtrl = TextEditingController();
  String _category = 'All';
  Place? _selected;
  String? _handledFocusId;

  @override
  void dispose() {
    _mapController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Highlights a place and moves the map to it.
  void _select(Place place) {
    setState(() => _selected = place);
    final zoom = _mapController.camera.zoom;
    _mapController.move(LatLng(place.lat, place.lng), zoom < 9 ? 9 : zoom);
  }

  void _search(String text) {
    FocusScope.of(context).unfocus();
    final matches = filterPlaces(kPlaces, query: text);
    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No place found for "$text"')),
      );
      return;
    }
    _select(matches.first);
  }

  @override
  Widget build(BuildContext context) {
    // "Open in Map" from the details screen asks us to focus on a place.
    final focusId = context.select<AppState, String?>((s) => s.mapFocusId);
    if (focusId != null && focusId != _handledFocusId) {
      _handledFocusId = focusId;
      final target = placeById(focusId);
      if (target != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<AppState>().clearMapFocus();
          _handledFocusId = null;
          _select(target);
        });
      }
    }

    final visible = filterPlaces(kPlaces, category: _category);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _sriLanka,
            initialZoom: 7.2,
            minZoom: 5,
            maxZoom: 18,
            backgroundColor: kMist,
            onTap: (tapPosition, point) => setState(() => _selected = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.abctravels.abc_travels',
            ),
            MarkerLayer(
              markers: [
                for (final p in visible)
                  Marker(
                    point: LatLng(p.lat, p.lng),
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => _select(p),
                      child: Icon(
                        Icons.location_on,
                        size: _selected?.id == p.id ? 48 : 38,
                        color: _selected?.id == p.id ? kAccent : kPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        // Map credit (required by OpenStreetMap).
        Positioned(
          left: 8,
          bottom: _selected == null ? 8 : 120,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 10, color: kInk),
            ),
          ),
        ),
        // Search box and category chips on top of the map.
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: kSoftShadow,
                ),
                child: TextField(
                  controller: _searchCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _search,
                  decoration: const InputDecoration(
                    hintText: 'Search on map',
                    hintStyle: TextStyle(color: kMuted),
                    prefixIcon: Icon(Icons.search, color: kPrimary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kCategories.length,
                  separatorBuilder: (context, index) =>
                  const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final name = kCategories[index];
                    final selected = name == _category;
                    return ChoiceChip(
                      label: Text(name),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: kPrimary,
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : kInk,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() {
                        _category = name;
                        _selected = null;
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Button that shows the whole island again.
        Positioned(
          right: 16,
          bottom: _selected == null ? 24 : 136,
          child: FloatingActionButton.small(
            heroTag: null,
            backgroundColor: Colors.white,
            foregroundColor: kPrimary,
            onPressed: () {
              _mapController.move(_sriLanka, 7.2);
              setState(() => _selected = null);
            },
            child: const Icon(Icons.zoom_out_map),
          ),
        ),
        // Card for the selected place (as in the wireframe).
        if (_selected != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _SelectedCard(
              place: _selected!,
              onOpen: () => openPlace(context, _selected!),
              onClose: () => setState(() => _selected = null),
            ),
          ),
      ],
    );
  }
}

class _SelectedCard extends StatelessWidget {
  final Place place;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  const _SelectedCard({
    required this.place,
    required this.onOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: kSoftShadow,
        ),
        child: Row(
          children: [
            PlaceImage(
              path: place.image,
              width: 84,
              height: 84,
              radius: 14,
              alignment: place.imageAlign,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: kInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('${place.category} · Rs. ${place.price}',
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: kGold, size: 16),
                      Text(' ${place.rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                              color: kInk, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      const Text('view details',
                          style: TextStyle(
                              color: kPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline)),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, color: kMuted, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}