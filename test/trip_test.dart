import 'package:abc_travels/data/app_database.dart';
import 'package:abc_travels/models/trip.dart';
import 'package:abc_travels/providers/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final trip = Trip(
    id: '1',
    title: 'Ella escape',
    startDate: DateTime(2027, 1, 10),
    endDate: DateTime(2027, 1, 12),
    placeIds: const ['p7', 'p9'],
  );

  test('days counts the first and the last day', () {
    expect(trip.days, 3);
  });

  test('JSON round trip keeps the data', () {
    final copy = Trip.fromJson(trip.toJson());
    expect(copy.title, 'Ella escape');
    expect(copy.startDate, trip.startDate);
    expect(copy.placeIds, ['p7', 'p9']);
  });

  test('status is upcoming, ongoing or past', () {
    expect(trip.status(DateTime(2027, 1, 1)), TripStatus.upcoming);
    expect(trip.status(DateTime(2027, 1, 11)), TripStatus.ongoing);
    expect(trip.status(DateTime(2027, 2, 1)), TripStatus.past);
  });

  test('AppState saves, edits and deletes trips and budget adds up', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final state = await AppState.create(db, watchConnectivity: false);

    await state.saveTrip(trip);
    expect(state.trips.length, 1);
    expect(state.budgetFor(trip), 3800);

    await state.saveTrip(trip.copyWith(title: 'Tea trails'));
    expect(state.trips.first.title, 'Tea trails');

    await state.deleteTrip('1');
    expect(state.trips, isEmpty);
    await db.close();
  });
}
