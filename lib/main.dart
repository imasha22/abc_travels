import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/app_colors.dart';
import 'data/app_database.dart';
import 'data/auth_service.dart';
import 'providers/app_state.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await AppDatabase.open();
  final state = await AppState.create(db);
  runApp(AbcTravelsApp(prefs: prefs, db: db, state: state));
}

/// Root widget: providers, travel theme and the first screen.
class AbcTravelsApp extends StatelessWidget {
  final SharedPreferences prefs;
  final AppDatabase db;
  final AppState state;

  const AbcTravelsApp({
    super.key,
    required this.prefs,
    required this.db,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final auth = AuthService(db, prefs);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        Provider<AuthService>.value(value: auth),
      ],
      child: MaterialApp(
        title: 'ABC Travels',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kPrimary)
              .copyWith(primary: kPrimary, secondary: kAccent),
          scaffoldBackgroundColor: kSand,
          appBarTheme: const AppBarTheme(
            backgroundColor: kSand,
            foregroundColor: kInk,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: false,
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: kMist,
            elevation: 8,
          ),
        ),
        // The app always opens on the Welcome screen.
        home: const WelcomeScreen(),
      ),
    );
  }
}