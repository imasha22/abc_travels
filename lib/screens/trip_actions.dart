import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/app_state.dart';
import 'trip_edit_screen.dart';

/// Opens the trip editor (new trip when [trip] is null).
void openTripEditor(BuildContext context, [Trip? trip]) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => TripEditScreen(trip: trip)),
  );
}

/// Asks for confirmation, deletes the trip and offers UNDO.
Future<void> confirmAndDeleteTrip(
    BuildContext context,
    Trip trip, {
      bool closeScreen = false,
    }) async {
  final state = context.read<AppState>();
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete trip?'),
      content: Text('"${trip.title}" will be removed from this device.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  await state.deleteTrip(trip.id);
  if (closeScreen) navigator.pop();
  messenger.showSnackBar(
    SnackBar(
      content: Text('Deleted "${trip.title}"'),
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () => state.saveTrip(trip),
      ),
    ),
  );
}