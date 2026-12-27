import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Asset picture (cropped to fill). Shows a soft placeholder if the file is missing.
class PlaceImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final double radius;
  final Alignment alignment;

  const PlaceImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.radius = 0,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          alignment: alignment,
          errorBuilder: (context, error, stackTrace) => Container(
            color: kMist,
            alignment: Alignment.center,
            child:
            const Icon(Icons.landscape_outlined, color: kPrimary, size: 32),
          ),
        ),
      ),
    );
  }
}