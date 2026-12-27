import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/app_state.dart';

/// Yellow strip (as in the wireframe) shown only when the phone is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final offline = context.select<AppState, bool>((s) => s.offline);

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: offline
          ? Container(
        width: double.infinity,
        color: const Color(0xFFFFE97A),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Row(
          children: [
            Icon(Icons.wifi_off, size: 18, color: kInk),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Offline mode: showing saved data',
                style: TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
            ),
          ],
        ),
      )
          : const SizedBox(width: double.infinity),
    );
  }
}