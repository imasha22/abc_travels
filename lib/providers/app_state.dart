import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../models/place.dart';
import '../models/trip.dart';

/// Shared app state: destinations, favourites, trips, selected tab, map focus
/// and online status. Widgets listen to it with Provider. Data is kept in
/// memory for speed and written to the SQLite database on every change.
class AppState extends ChangeNotifier {
  final AppDatabase _db;
  final List<Place> _places;
  final Set<String> _favourites;
  final List<Trip> _trips;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  int _tab = 0;
  String? _mapFocusId;
  bool _offline = false;

  AppState._(this._db, this._places, this._favourites, this._trips);

  /// Loads everything from the database, then returns the ready state.
  static Future<AppState> create(
      AppDatabase db, {
        bool watchConnectivity = true,
      }) async {
    final state = AppState._(
      db,
      await db.loadPlaces(),
      await db.loadFavourites(),
      await db.loadTrips(),
    );
    if (watchConnectivity) state._watchConnectivity();
    return state;
  }

  // ---------------------------------------------------------------- tabs

  int get tab => _tab;
  String? get mapFocusId => _mapFocusId;
  bool get offline => _offline;

  void setTab(int index) {
    if (index == _tab) return;
    _tab = index;
    notifyListeners();
  }

  /// Switches to the Map tab and asks it to focus on a destination.
  void openMap(String placeId) {
    _mapFocusId = placeId;
    _tab = 2;
    notifyListeners();
  }

  /// Called by the map once it has handled the focus request.
  void clearMapFocus() => _mapFocusId = null;

  // -------------------------------------------------------- destinations

  /// All destinations, read from the SQLite `places` table.
  List<Place> get places => List.unmodifiable(_places);

  Place? findPlace(String id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  // ----------------------------------------------------------- favourites

  bool isFavourite(String id) => _favourites.contains(id);

  List<Place> get savedPlaces =>
      _places.where((p) => _favourites.contains(p.id)).toList();

  Future<void> toggleFavourite(String id) async {
    final nowSaved = !_favourites.remove(id);
    if (nowSaved) _favourites.add(id);
    notifyListeners();
    await _db.setFavourite(id, nowSaved);
  }

  // ---------------------------------------------------------------- trips

  /// Trips ordered by start date.
  List<Trip> get trips {
    final list = [..._trips];
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  Trip? tripById(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  /// Creates a trip, or replaces it when the id already exists.
  Future<void> saveTrip(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) {
      _trips.add(trip);
    } else {
      _trips[index] = trip;
    }
    notifyListeners();
    await _db.saveTrip(trip);
  }

  Future<void> deleteTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _db.deleteTrip(id);
  }

  Future<void> addPlaceToTrip(String tripId, String placeId) async {
    final trip = tripById(tripId);
    if (trip == null || trip.placeIds.contains(placeId)) return;
    await saveTrip(trip.copyWith(placeIds: [...trip.placeIds, placeId]));
  }

  /// Estimated cost per person: the sum of the place prices.
  int budgetFor(Trip trip) {
    var total = 0;
    for (final id in trip.placeIds) {
      total += findPlace(id)?.price ?? 0;
    }
    return total;
  }

  // --------------------------------------------------------- connectivity

  Future<void> _watchConnectivity() async {
    final connectivity = Connectivity();
    try {
      _setOffline(await connectivity.checkConnectivity());
    } catch (_) {
      // Status unknown: assume online.
    }
    _connectivitySub =
        connectivity.onConnectivityChanged.listen(_setOffline, onError: (_) {});
  }

  void _setOffline(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (offline != _offline) {
      _offline = offline;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}