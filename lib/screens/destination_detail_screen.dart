import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../data/places_data.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../widgets/fade_in_up.dart';
import '../widgets/favourite_button.dart';
import '../widgets/place_cards.dart';
import '../widgets/place_image.dart';
import 'add_to_trip_sheet.dart';

/// Opens the details screen for a destination.
void openPlace(BuildContext context, Place place) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => DestinationDetailScreen(place: place)),
  );
}

/// Destination details: photo, facts, description, map and "Add to trip".
class DestinationDetailScreen extends StatelessWidget {
  final Place place;
  const DestinationDetailScreen({super.key, required this.place});

  /// Same-category places first, then the best rated.
  List<Place> _related() {
    final others = kPlaces.where((p) => p.id != place.id).toList();
    others.sort((a, b) {
      final sa = a.category == place.category ? 0 : 1;
      final sb = b.category == place.category ? 0 : 1;
      if (sa != sb) return sa.compareTo(sb);
      return b.rating.compareTo(a.rating);
    });
    return others.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final saved =
    context.select<AppState, bool>((s) => s.isFavourite(place.id));
    final related = _related();

    return Scaffold(
      backgroundColor: kSand,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 340,
            backgroundColor: kPrimaryDark,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: kInk,
                ),
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FavouriteButton(placeId: place.id, size: 40),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PlaceImage(path: place.image, alignment: place.imageAlign),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x66000000),
                          Color(0x00000000),
                          Color(0x99000000),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name,
                        style: const TextStyle(
                            color: kInk,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: kAccent, size: 18),
                        const SizedBox(width: 4),
                        Text('${place.district}, Sri Lanka',
                            style: const TextStyle(color: kMuted)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          Icon(
                            i < place.rating.round()
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: kGold,
                            size: 22,
                          ),
                        const SizedBox(width: 8),
                        Text(place.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                color: kInk, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _InfoChip(Icons.sell_outlined, 'Rs. ${place.price}'),
                        _InfoChip(Icons.schedule, place.duration),
                        _InfoChip(Icons.wb_sunny_outlined, place.bestTime),
                        _InfoChip(Icons.category_outlined, place.category),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text('About',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(place.description,
                        style: const TextStyle(color: kInk, height: 1.55)),
                    const SizedBox(height: 22),
                    const Text('Location',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    _MiniMap(place: place),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 12),
              child: const Text('You may also like',
                  style: TextStyle(
                      color: kInk, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 230,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20, right: 6),
                itemCount: related.length,
                itemBuilder: (context, index) => FeaturedCard(
                  place: related[index],
                  width: 190,
                  onOpen: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DestinationDetailScreen(place: related[index]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      // Wireframe buttons: Save and + Add to trip.
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: saved ? Colors.redAccent : kPrimary,
                      minimumSize: const Size.fromHeight(50),
                      side: BorderSide(
                          color: saved ? Colors.redAccent : kPrimary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: () =>
                        context.read<AppState>().toggleFavourite(place.id),
                    icon: Icon(
                        saved ? Icons.favorite : Icons.favorite_border),
                    label: Text(saved ? 'Saved' : 'Save'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: () => showAddToTripSheet(context, place),
                    icon: const Icon(Icons.add),
                    label: const Text('Add to trip',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kMist,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: kPrimary),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: kPrimaryDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Small non-interactive map with a pin and an "Open in Map" button.
class _MiniMap extends StatelessWidget {
  final Place place;
  const _MiniMap({required this.place});

  @override
  Widget build(BuildContext context) {
    final point = LatLng(place.lat, place.lng);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 180,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 10.5,
                backgroundColor: kMist,
                interactionOptions:
                const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.abctravels.abc_travels',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_on,
                          color: kAccent, size: 44),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 10,
              bottom: 10,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: kPrimary,
                ),
                onPressed: () {
                  context.read<AppState>().openMap(place.id);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Open in Map'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}