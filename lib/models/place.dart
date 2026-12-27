import 'package:flutter/painting.dart';

/// A tourist destination.
class Place {
  final String id;
  final String name;
  final String category;
  final String district;
  final String description;
  final String image;
  final String bestTime;
  final String duration;
  final int price; // estimated cost in Rs.
  final double rating; // 0 to 5
  final double lat;
  final double lng;
  final Alignment imageAlign; // which part of the photo to keep when cropping

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.description,
    required this.image,
    required this.bestTime,
    required this.duration,
    required this.price,
    required this.rating,
    required this.lat,
    required this.lng,
    this.imageAlign = Alignment.center,
  });
}