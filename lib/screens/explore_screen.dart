import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/categories.dart';
import '../core/greeting.dart';
import '../core/place_filter.dart';
import '../data/auth_service.dart';
import '../data/places_data.dart';
import '../providers/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/fade_in_up.dart';
import '../widgets/headers.dart';
import '../widgets/place_cards.dart';
import '../widgets/place_image.dart';
import 'destination_detail_screen.dart';
import 'welcome_screen.dart';

/// Explore tab: greeting, search, category tiles, featured places and a list.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _category = 'All';
  String _query = '';

  Future<void> _logout() async {
    final auth = context.read<AuthService>();
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    await auth.logout();
    state.setTab(0);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final greeting = DayGreeting.forTime();
    final results = filterPlaces(kPlaces, category: _category, query: _query);
    final showFeatured = _category == 'All' && _query.trim().isEmpty;
    final featured =
    filterPlaces(kPlaces, sort: PlaceSort.rating).take(6).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Greeting + profile menu.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: FadeInUp(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${greeting.emoji} ${greeting.title}',
                          style:
                          const TextStyle(color: kMuted, fontSize: 14)),
                      const SizedBox(height: 4),
                      const Text('Where to next?',
                          style: TextStyle(
                              color: kInk,
                              fontSize: 28,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'logout') _logout();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                        value: 'logout', child: Text('Log out')),
                  ],
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: kSoftShadow,
                    ),
                    child: const Icon(Icons.person_outline, color: kPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Search box.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search destination or district',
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
        // Category photo tiles (All, Beach, Hills, Culture, ...).
        const SizedBox(height: 16),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: kCategoryList.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _CategoryTile(
                  label: 'All',
                  icon: Icons.apps,
                  selected: _category == 'All',
                  onTap: () => setState(() => _category = 'All'),
                );
              }
              final c = kCategoryList[index - 1];
              return _CategoryTile(
                label: c.name,
                icon: c.icon,
                image: c.image,
                align: c.align,
                selected: _category == c.name,
                onTap: () => setState(() => _category = c.name),
              );
            },
          ),
        ),
        if (showFeatured) ...[
          const SectionTitle(title: 'Popular right now'),
          SizedBox(
            height: 270,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 20, right: 6),
              itemCount: featured.length,
              itemBuilder: (context, index) => FeaturedCard(
                place: featured[index],
                onOpen: () => openPlace(context, featured[index]),
              ),
            ),
          ),
        ],
        SectionTitle(
          title: _category == 'All' ? 'All destinations' : _category,
          trailing: '${results.length} places',
        ),
        if (results.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No destinations found',
            message: 'Try another name or category.',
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

/// Small photo tile used as a category filter.
class _CategoryTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? image;
  final Alignment align;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.label,
    required this.icon,
    this.image,
    this.align = Alignment.center,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 84,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? kAccent : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                PlaceImage(path: image!, alignment: align)
              else
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kPrimary, kPrimaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x22000000), Color(0xAA000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: Colors.white, size: 18),
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}