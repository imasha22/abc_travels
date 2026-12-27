import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/app_colors.dart';
import '../core/greeting.dart';
import '../widgets/app_logo.dart';
import '../widgets/fade_in_up.dart';
import 'login_screen.dart';

/// Cinematic intro: photo slideshow, letterbox bars and a time-based greeting.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  static const _secondsPerSlide = 6;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // One controller drives the whole slideshow (no timers needed).
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _secondsPerSlide * kWelcomeSlides.length),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  /// One photo, slowly zooming in (Ken Burns effect).
  Widget _slide(String path, double scale) {
    return Transform.scale(
      scale: scale,
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimary, kPrimaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }

  /// Crossfades from the current photo to the next one near the end of each slide.
  Widget _buildSlides() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final count = kWelcomeSlides.length;
        final t = _controller.value * count;
        final index = t.floor() % count;
        final progress = t - t.floor();
        final fade = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            _slide(kWelcomeSlides[(index + 1) % count], 1.0),
            Opacity(
              opacity: 1 - fade,
              child: _slide(kWelcomeSlides[index], 1.0 + 0.12 * progress),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final greeting = DayGreeting.forTime();
    final padding = MediaQuery.of(context).padding;
    final barTop = padding.top + 24;
    final barBottom = padding.bottom + 24;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildSlides(),
          // Colour mood for the time of day, fading to dark at the bottom.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  greeting.tint.withAlpha(120),
                  const Color(0x33000000),
                  const Color(0xE6000000),
                ],
                stops: const [0, 0.45, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, barTop + 16, 24, barBottom + 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeInUp(
                  child: Row(
                    children: [
                      AppLogo(size: 56),
                      SizedBox(width: 12),
                      Text(
                        'ABC Travels',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Text(
                    '${greeting.emoji}\n${greeting.title}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeInUp(
                  delay: const Duration(milliseconds: 800),
                  child: Text(
                    greeting.subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 4),
                const FadeInUp(
                  delay: Duration(milliseconds: 1000),
                  child: Text(
                    'Explore, Plan, Go offline',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 28),
                FadeInUp(
                  delay: const Duration(milliseconds: 1300),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: _start,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Get Started', style: TextStyle(fontSize: 18)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Black cinema bars at the top and bottom.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: barTop,
            child: const ColoredBox(color: Colors.black),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: barBottom,
            child: const ColoredBox(color: Colors.black),
          ),
        ],
      ),
    );
  }
}