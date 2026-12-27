import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/date_format.dart';
import '../data/places_data.dart';
import '../models/place.dart';
import '../models/trip.dart';
import '../providers/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/headers.dart';
import '../widgets/place_image.dart';
import 'trip_actions.dart';

String _plural(int n, String word) => '$n ${n == 1 ? word : '${word}s'}';

/// Trips tab: all planned trips with edit and delete.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<AppState>().trips;

    return Stack(
      children: [
        Column(
          children: [
            ScreenHeader(
              title: 'My Trips',
              subtitle: trips.isEmpty
                  ? 'Plan your first adventure'
                  : '${_plural(trips.length, 'trip')} planned',
            ),
            Expanded(
              child: trips.isEmpty
                  ? Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    icon: Icons.luggage_outlined,
                    title: 'No trips yet',
                    message:
                    'Pick your dates, add places and see your estimated budget.',
                    action: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: kAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => openTripEditor(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Plan a trip'),
                    ),
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                itemCount: trips.length,
                itemBuilder: (context, index) =>
                    _TripCard(trip: trips[index]),
              ),
            ),
          ],
        ),
        if (trips.isNotEmpty)
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              onPressed: () => openTripEditor(context),
              icon: const Icon(Icons.add),
              label: const Text('New trip'),
            ),
          ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  final Trip trip;
  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final places = trip.placeIds.map(placeById).whereType<Place>().toList();
    final cover = places.isEmpty ? null : places.first;

    return GestureDetector(
      onTap: () => openTripEditor(context, trip),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: kSoftShadow,
        ),
        child: Column(
          children: [
            // Cover photo (first place) with the status and title.
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(22)),
              child: SizedBox(
                height: 130,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (cover != null)
                      PlaceImage(path: cover.image, alignment: cover.imageAlign)
                    else
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [kPrimary, kPrimaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Icon(Icons.luggage,
                              color: Colors.white38, size: 48),
                        ),
                      ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0x00000000), Color(0xB3000000)],
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _StatusChip(status: trip.status()),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Text(
                        trip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Meta(Icons.calendar_today_outlined,
                            formatRange(trip.startDate, trip.endDate)),
                      ),
                      _Meta(Icons.wb_sunny_outlined, _plural(trip.days, 'day')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _Meta(Icons.place_outlined,
                            _plural(places.length, 'place')),
                      ),
                      Text(
                        'Est. Rs. ${state.budgetFor(trip)}',
                        style: const TextStyle(
                            color: kAccent,
                            fontWeight: FontWeight.w700,
                            fontSize: 15),
                      ),
                    ],
                  ),
                  if (places.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final p in places.take(5))
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ClipOval(
                              child: PlaceImage(
                                path: p.image,
                                width: 34,
                                height: 34,
                                alignment: p.imageAlign,
                              ),
                            ),
                          ),
                        if (places.length > 5)
                          Text('+${places.length - 5}',
                              style: const TextStyle(color: kMuted)),
                      ],
                    ),
                  ],
                  const Divider(height: 24, color: kLine),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => openTripEditor(context, trip),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.redAccent),
                          onPressed: () => confirmAndDeleteTrip(context, trip),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: kPrimary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kInk, fontSize: 13)),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TripStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    var label = 'Upcoming';
    var color = kPrimary;
    if (status == TripStatus.ongoing) {
      label = 'Ongoing';
      color = const Color(0xFF2E9E5B);
    } else if (status == TripStatus.past) {
      label = 'Past';
      color = const Color(0xFF8A9A9F);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}