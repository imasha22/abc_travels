import 'package:flutter/material.dart';

/// A destination category with the picture and icon used for its tile.
class PlaceCategory {
  final String name;
  final IconData icon;
  final String image;
  final Alignment align;

  const PlaceCategory(this.name, this.icon, this.image,
      [this.align = Alignment.center]);
}

const List<PlaceCategory> kCategoryList = [
  PlaceCategory('Beach', Icons.beach_access, 'assets/Mirissa.jpg',
      Alignment.bottomCenter),
  PlaceCategory('Hills', Icons.terrain, 'assets/waterfall.jpg'),
  PlaceCategory('Culture', Icons.temple_buddhist, 'assets/Ruwanwelisaya.jpg'),
  PlaceCategory('Wildlife', Icons.pets, 'assets/ele.jpg'),
  PlaceCategory('Adventure', Icons.hiking, 'assets/advencher.jpg'),
  PlaceCategory('City', Icons.location_city, 'assets/lotus_tower.jpg'),
];

/// Names used by the filters ('All' first).
final List<String> kCategories = ['All', ...kCategoryList.map((c) => c.name)];