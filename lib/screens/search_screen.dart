import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/categories.dart';
import '../core/place_filter.dart';
import '../data/places_data.dart';
import '../widgets/empty_state.dart';
import '../widgets/headers.dart';
import '../widgets/place_cards.dart';
import 'destination_detail_screen.dart';

/// Search tab: text search, category chips, sort order and a budget slider.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _category = 'All';
  PlaceSort _sort = PlaceSort.popular;
  double _maxPrice = 4000;

  void _clearFilters() {
    setState(() {
      _query = '';
      _category = 'All';
      _sort = PlaceSort.popular;
      _maxPrice = 4000;
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = filterPlaces(
      kPlaces,
      category: _category,
      query: _query,
      maxPrice: _maxPrice.round(),
      sort: _sort,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenHeader(title: 'Search', subtitle: 'Find your next stop'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            // The key makes the box empty again after "Clear filters".
            key: ValueKey('search-$_query'.isEmpty ? 'a' : 'search-box'),
            controller: TextEditingController.fromValue(
              TextEditingValue(
                text: _query,
                selection: TextSelection.collapsed(offset: _query.length),
              ),
            ),
            onChanged: (value) => _query = value,
            onSubmitted: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by name or district',
              hintStyle: const TextStyle(color: kMuted),
              prefixIcon: const Icon(Icons.search, color: kPrimary),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: kLine),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: kLine),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: kPrimary, width: 1.5),
              ),
            ),
          ),
        ),
        const SectionTitle(title: 'Category'),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: kCategories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final name = kCategories[index];
              final selected = name == _category;
              return ChoiceChip(
                label: Text(name),
                selected: selected,
                showCheckmark: false,
                selectedColor: kPrimary,
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? kPrimary : kLine),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : kInk,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _category = name),
              );
            },
          ),
        ),
        const SectionTitle(title: 'Sort by'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<PlaceSort>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: PlaceSort.popular, label: Text('Popular')),
              ButtonSegment(value: PlaceSort.priceLow, label: Text('Price')),
              ButtonSegment(value: PlaceSort.rating, label: Text('Rating')),
            ],
            selected: {_sort},
            onSelectionChanged: (set) => setState(() => _sort = set.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Budget',
                  style: TextStyle(
                      color: kInk, fontSize: 18, fontWeight: FontWeight.w700)),
              Text('up to Rs. ${_maxPrice.round()}',
                  style: const TextStyle(
                      color: kAccent, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Slider(
            value: _maxPrice,
            min: 500,
            max: 4000,
            divisions: 7,
            label: 'Rs. ${_maxPrice.round()}',
            activeColor: kPrimary,
            onChanged: (value) => setState(() => _maxPrice = value),
          ),
        ),
        SectionTitle(title: 'Results', trailing: '${results.length} places'),
        if (results.isEmpty)
          EmptyState(
            icon: Icons.search_off,
            title: 'No destinations found',
            message: 'Try a different name, category or a higher budget.',
            action: OutlinedButton(
              onPressed: _clearFilters,
              child: const Text('Clear filters'),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final place in results)
                  PlaceCard(
                    place: place,
                    onOpen: () => openPlace(context, place),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}