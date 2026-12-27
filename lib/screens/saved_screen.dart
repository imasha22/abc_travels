import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/headers.dart';
import '../widgets/place_cards.dart';
import 'destination_detail_screen.dart';

/// Saved tab: destinations the user hearted (kept on the device for offline use).
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<AppState>().savedPlaces;

    return Column(
      children: [
        ScreenHeader(
          title: 'Saved',
          subtitle: saved.isEmpty
              ? 'Your favourite places'
              : '${saved.length} saved · available offline',
        ),
        Expanded(
          child: saved.isEmpty
              ? const Center(
            child: SingleChildScrollView(
              child: EmptyState(
                icon: Icons.favorite_border,
                title: 'No saved places yet',
                message:
                'Tap the heart on a destination to keep it for offline use.',
              ),
            ),
          )
              : GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.8,
            ),
            itemCount: saved.length,
            itemBuilder: (context, index) => FeaturedCard(
              place: saved[index],
              width: double.infinity,
              margin: EdgeInsets.zero,
              onOpen: () => openPlace(context, saved[index]),
            ),
          ),
        ),
      ],
    );
  }
}