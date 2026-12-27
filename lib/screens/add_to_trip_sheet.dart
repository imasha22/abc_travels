import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/date_format.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import 'trip_edit_screen.dart';

/// Bottom sheet: pick a trip for this place, or start a new trip with it.
Future<void> showAddToTripSheet(BuildContext context, Place place) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => _AddToTripSheet(place: place),
  );
}

class _AddToTripSheet extends StatelessWidget {
  final Place place;
  const _AddToTripSheet({required this.place});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final trips = state.trips;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add ${place.name} to a trip',
                style: const TextStyle(
                    color: kInk, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (trips.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('You have no trips yet. Create your first one!',
                    style: TextStyle(color: kMuted)),
              ),
            for (final trip in trips)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                      color: kMist, shape: BoxShape.circle),
                  child: const Icon(Icons.luggage, color: kPrimary),
                ),
                title: Text(trip.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle:
                Text(formatRange(trip.startDate, trip.endDate)),
                trailing: trip.placeIds.contains(place.id)
                    ? const Icon(Icons.check_circle, color: kPrimary)
                    : const Icon(Icons.add_circle_outline, color: kMuted),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  if (trip.placeIds.contains(place.id)) {
                    messenger.showSnackBar(SnackBar(
                      content: Text('${place.name} is already in this trip'),
                    ));
                    return;
                  }
                  await state.addPlaceToTrip(trip.id, place.id);
                  navigator.pop();
                  messenger.showSnackBar(SnackBar(
                    content: Text('Added ${place.name} to "${trip.title}"'),
                  ));
                },
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kAccent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TripEditScreen(initialPlaceIds: [place.id]),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Create a new trip'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}