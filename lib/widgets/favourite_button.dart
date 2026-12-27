import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/app_state.dart';

/// Round heart button that saves or un-saves a destination.
class FavouriteButton extends StatelessWidget {
  final String placeId;
  final double size;

  const FavouriteButton({super.key, required this.placeId, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final isFavourite =
    context.select<AppState, bool>((s) => s.isFavourite(placeId));

    return GestureDetector(
      onTap: () => context.read<AppState>().toggleFavourite(placeId),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: kSoftShadow,
        ),
        child: Icon(
          isFavourite ? Icons.favorite : Icons.favorite_border,
          color: isFavourite ? Colors.redAccent : kMuted,
          size: size * 0.55,
        ),
      ),
    );
  }
}