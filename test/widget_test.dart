import 'package:abc_travels/data/app_database.dart';
import 'package:abc_travels/main.dart';
import 'package:abc_travels/providers/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('Welcome screen shows the Get Started button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = await tester.runAsync(
        () => AppDatabase.open(path: inMemoryDatabasePath));
    final state = await tester.runAsync(
        () => AppState.create(db!, watchConnectivity: false));

    await tester.pumpWidget(AbcTravelsApp(prefs: prefs, db: db!, state: state!));

    expect(find.text('Get Started'), findsOneWidget);
  });
}
