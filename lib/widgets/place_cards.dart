import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/place.dart';
import 'favourite_button.dart';
import 'place_image.dart';

/// List row: picture, name, district, rating, category and price.
class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onOpen;

  const PlaceCard({super.key, required this.place, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: kSoftShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlaceImage(
                path: place.image,
                width: 96,
                height: 96,
                radius: 14,
                alignment: place.imageAlign,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: kInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: kMuted),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            place.district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                            const TextStyle(color: kMuted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: kGold, size: 16),
                        const SizedBox(width: 2),
                        Text(place.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                color: kInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        _Tag(place.category),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Rs. ${place.price}',
                      style: const TextStyle(
                          color: kAccent,
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              FavouriteButton(placeId: place.id, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: kMist,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: const TextStyle(
              color: kPrimary, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

/// Big picture card with the name on top of a dark fade.
class FeaturedCard extends StatelessWidget {
  final Place place;
  final VoidCallback onOpen;
  final double width;
  final EdgeInsets margin;

  const FeaturedCard({
    super.key,
    required this.place,
    required this.onOpen,
    this.width = 230,
    this.margin = const EdgeInsets.only(right: 14),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        width: width,
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: kSoftShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceImage(path: place.image, alignment: place.imageAlign),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x00000000), Color(0xCC000000)],
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: FavouriteButton(placeId: place.id, size: 34),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.white70),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            place.district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ),
                        const Icon(Icons.star_rounded, color: kGold, size: 16),
                        const SizedBox(width: 2),
                        Text(place.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}