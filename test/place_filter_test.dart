import 'package:abc_travels/core/place_filter.dart';
import 'package:abc_travels/data/places_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('filters by category', () {
    final hills = filterPlaces(kPlaces, category: 'Hills');
    expect(hills.isNotEmpty, true);
    expect(hills.every((p) => p.category == 'Hills'), true);
  });

  test('filters by name text, ignoring case', () {
    final result = filterPlaces(kPlaces, query: 'ELLA');
    expect(result.map((p) => p.name), contains('Ella Rock'));
  });

  test('filters by maximum price', () {
    final cheap = filterPlaces(kPlaces, maxPrice: 1500);
    expect(cheap.every((p) => p.price <= 1500), true);
  });

  test('sorts by price, lowest first', () {
    final prices = filterPlaces(kPlaces, sort: PlaceSort.priceLow)
        .map((p) => p.price)
        .toList();
    final sorted = [...prices]..sort();
    expect(prices, sorted);
  });

  test('returns an empty list when nothing matches', () {
    expect(filterPlaces(kPlaces, query: 'zzzz'), isEmpty);
  });
}
