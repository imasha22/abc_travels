import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Friendly message when a list has nothing to show.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration:
            const BoxDecoration(color: kMist, shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: kPrimary),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  color: kInk, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kMuted, height: 1.4)),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}