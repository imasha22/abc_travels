import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/app_state.dart';
import '../widgets/offline_banner.dart';
import 'explore_screen.dart';
import 'map_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'trips_screen.dart';

/// Main shell: offline banner on top and the 5-tab bottom navigation
/// (Explore, Search, Map, Trips, Saved) from the wireframe.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // A tab is created the first time it is opened (saves memory and data).
  final List<bool> _opened = [true, false, false, false, false];

  static const List<Widget> _screens = [
    ExploreScreen(),
    SearchScreen(),
    MapScreen(),
    TripsScreen(),
    SavedScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tab);
    _opened[tab] = true;

    return Scaffold(
      backgroundColor: kSand,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              // IndexedStack keeps each tab's state when switching tabs.
              child: IndexedStack(
                index: tab,
                children: [
                  for (var i = 0; i < _screens.length; i++)
                    _opened[i] ? _screens[i] : const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: context.read<AppState>().setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: kPrimary),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search, color: kPrimary),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: kPrimary),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage, color: kPrimary),
            label: 'Trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: kPrimary),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}