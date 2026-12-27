import '../models/place.dart';

/// How the destination list is ordered.
enum PlaceSort { popular, priceLow, rating }

/// Filters destinations by category, text (name or district) and maximum
/// price, then sorts them.
List<Place> filterPlaces(
    List<Place> all, {
      String category = 'All',
      String query = '',
      int? maxPrice,
      PlaceSort sort = PlaceSort.popular,
    }) {
  final q = query.trim().toLowerCase();
  final result = all.where((p) {
    final okCategory = category == 'All' || p.category == category;
    final okText = p.name.toLowerCase().contains(q) ||
        p.district.toLowerCase().contains(q);
    final okPrice = maxPrice == null || p.price <= maxPrice;
    return okCategory && okText && okPrice;
  }).toList();

  switch (sort) {
    case PlaceSort.priceLow:
      result.sort((a, b) => a.price.compareTo(b.price));
      break;
    case PlaceSort.rating:
      result.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case PlaceSort.popular:
      break;
  }
  return result;
}