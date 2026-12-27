import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/place.dart';
import '../models/trip.dart';
import 'places_data.dart';

/// SQLite database: users, destinations, favourites and trips.
/// Works offline. The destinations table is filled from [kPlaces] on first run.
class AppDatabase {
  final Database _db;
  AppDatabase._(this._db);

  static const _version = 1;

  /// Opens (and creates) the database.
  /// Tests pass [inMemoryDatabasePath] so nothing is written to disk.
  static Future<AppDatabase> open({String? path}) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), 'abc_travels.db');
    final db = await openDatabase(dbPath, version: _version, onCreate: _create);
    return AppDatabase._(db);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        email TEXT PRIMARY KEY,
        password_hash TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE places (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        district TEXT NOT NULL,
        description TEXT NOT NULL,
        image TEXT NOT NULL,
        best_time TEXT NOT NULL,
        duration TEXT NOT NULL,
        price INTEGER NOT NULL,
        rating REAL NOT NULL,
        lat REAL NOT NULL,
        lng REAL NOT NULL,
        align_x REAL NOT NULL,
        align_y REAL NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE favourites (
        place_id TEXT PRIMARY KEY
      )''');
    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        place_ids TEXT NOT NULL
      )''');

    // Seed the bundled destinations (one batch = one fast transaction).
    final batch = db.batch();
    for (final place in kPlaces) {
      batch.insert('places', _placeToRow(place));
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() => _db.close();

  // ---------------------------------------------------------------- users

  /// Stored password hash for an email, or null when there is no account.
  Future<String?> passwordHashFor(String email) async {
    final rows = await _db.query('users',
        columns: ['password_hash'], where: 'email = ?', whereArgs: [email]);
    if (rows.isEmpty) return null;
    return rows.first['password_hash'] as String;
  }

  Future<void> insertUser(String email, String passwordHash) async {
    await _db.insert('users', {'email': email, 'password_hash': passwordHash});
  }

  // ------------------------------------------------------------- places

  Future<List<Place>> loadPlaces() async {
    final rows = await _db.query('places', orderBy: 'rowid');
    return rows.map(_placeFromRow).toList();
  }

  static Map<String, Object?> _placeToRow(Place p) => {
    'id': p.id,
    'name': p.name,
    'category': p.category,
    'district': p.district,
    'description': p.description,
    'image': p.image,
    'best_time': p.bestTime,
    'duration': p.duration,
    'price': p.price,
    'rating': p.rating,
    'lat': p.lat,
    'lng': p.lng,
    'align_x': p.imageAlign.x,
    'align_y': p.imageAlign.y,
  };

  static Place _placeFromRow(Map<String, Object?> r) => Place(
    id: r['id'] as String,
    name: r['name'] as String,
    category: r['category'] as String,
    district: r['district'] as String,
    description: r['description'] as String,
    image: r['image'] as String,
    bestTime: r['best_time'] as String,
    duration: r['duration'] as String,
    price: r['price'] as int,
    rating: (r['rating'] as num).toDouble(),
    lat: (r['lat'] as num).toDouble(),
    lng: (r['lng'] as num).toDouble(),
    imageAlign: Alignment(
      (r['align_x'] as num).toDouble(),
      (r['align_y'] as num).toDouble(),
    ),
  );

  // ---------------------------------------------------------- favourites

  Future<Set<String>> loadFavourites() async {
    final rows = await _db.query('favourites');
    return rows.map((r) => r['place_id'] as String).toSet();
  }

  Future<void> setFavourite(String placeId, bool saved) async {
    if (saved) {
      await _db.insert('favourites', {'place_id': placeId},
          conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await _db
          .delete('favourites', where: 'place_id = ?', whereArgs: [placeId]);
    }
  }

  // --------------------------------------------------------------- trips

  Future<List<Trip>> loadTrips() async {
    final rows = await _db.query('trips', orderBy: 'start_date');
    return rows
        .map((r) => Trip(
      id: r['id'] as String,
      title: r['title'] as String,
      startDate: DateTime.parse(r['start_date'] as String),
      endDate: DateTime.parse(r['end_date'] as String),
      placeIds:
      List<String>.from(jsonDecode(r['place_ids'] as String) as List),
    ))
        .toList();
  }

  /// Inserts a trip, or replaces it when the id already exists.
  Future<void> saveTrip(Trip trip) async {
    await _db.insert(
      'trips',
      {
        'id': trip.id,
        'title': trip.title,
        'start_date': trip.startDate.toIso8601String(),
        'end_date': trip.endDate.toIso8601String(),
        'place_ids': jsonEncode(trip.placeIds),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTrip(String id) async {
    await _db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}