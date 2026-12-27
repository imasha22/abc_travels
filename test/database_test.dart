import 'package:abc_travels/data/app_database.dart';
import 'package:abc_travels/data/places_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('destinations are seeded into the database on first run', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final places = await db.loadPlaces();
    expect(places.length, kPlaces.length);
    expect(places.first.name, kPlaces.first.name);
    await db.close();
  });

  test('favourites can be added and removed', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    await db.setFavourite('p1', true);
    expect(await db.loadFavourites(), {'p1'});
    await db.setFavourite('p1', false);
    expect(await db.loadFavourites(), isEmpty);
    await db.close();
  });
}
