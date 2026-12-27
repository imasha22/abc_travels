import 'package:flutter/material.dart';

/// Parts of the day used to pick the greeting and its colour mood.
enum DayPeriod { morning, afternoon, evening, night }

/// Greeting text and mood for a given time of day.
class DayGreeting {
  final DayPeriod period;
  final String title;
  final String subtitle;
  final String emoji;
  final Color tint;

  const DayGreeting._(
      this.period, this.title, this.subtitle, this.emoji, this.tint);

  /// Picks the greeting from the hour (defaults to the current time).
  factory DayGreeting.forTime([DateTime? time]) {
    final hour = (time ?? DateTime.now()).hour;
    if (hour >= 5 && hour < 12) {
      return const DayGreeting._(
        DayPeriod.morning,
        'Good morning, buddies',
        'Start the day with a new destination.',
        '☀️',
        Color(0xFFFFB347),
      );
    } else if (hour >= 12 && hour < 17) {
      return const DayGreeting._(
        DayPeriod.afternoon,
        'Good afternoon, buddies',
        'Plan your next adventure.',
        '🌤️',
        Color(0xFF4FA3D9),
      );
    } else if (hour >= 17 && hour < 21) {
      return const DayGreeting._(
        DayPeriod.evening,
        'Good evening, buddies',
        'Sunset plans? Pick your next trip.',
        '🌇',
        Color(0xFFE0566B),
      );
    }
    return const DayGreeting._(
      DayPeriod.night,
      'Hello, night buddies',
      'Dream up your next trip while the island sleeps.',
      '🌙',
      Color(0xFF1A237E),
    );
  }
}