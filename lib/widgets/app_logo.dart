import 'package:flutter/material.dart';
import '../core/app_assets.dart';
import '../core/app_colors.dart';

/// Round app logo with an icon fallback if the file is missing.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: Colors.white,
        padding: EdgeInsets.all(size * 0.06),
        child: Image.asset(
          kLogoAsset,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.travel_explore, color: kPrimary, size: size * 0.6),
        ),
      ),
    );
  }
}