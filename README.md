# ABC Travels

An all-in-one, offline-capable tourist app for Sri Lanka, built with Flutter.
Module: SE 3303 Mobile Application Development (ICBT).

## Links
- Source code: https://github.com/imasha22/abc_travels
- Release APK: https://github.com/imasha22/abc_travels/releases
- Figma prototype: https://www.figma.com/proto/SRfUE9ZIv3d45hyFJRy7hQ/ABC_travels?node-id=28-44&p=f&t=ZqHfyStRdg6mZc8p-1&scaling=scale-down&content-scaling=fixed&page-id=0%3A1&starting-point-node-id=28%3A44

## Features
- Register and log in (passwords stored as SHA-256 hashes)
- Explore 18 Sri Lankan destinations with photos, categories and districts
- Search and filter places
- Destination details (best time, duration, price, rating)
- Map view with pins (OpenStreetMap)
- Favourites (saved places)
- Plan trips: create, edit and delete trips with chosen places and dates
- Works offline: all data is stored locally in SQLite
- Offline banner when there is no internet connection

## Tech stack
- Flutter / Dart, Material 3
- State management: `provider`
- Local database: `sqflite`
- Session: `shared_preferences`
- Password hashing: `crypto`
- Map: `flutter_map` + `latlong2`
- Connectivity: `connectivity_plus`

## Project structure
```
lib/
  core/        colours, validators, helpers
  data/        SQLite database, auth service, seed data
  models/      Place, Trip
  providers/   AppState (ChangeNotifier)
  screens/     app screens
  widgets/     reusable widgets
test/          unit and widget tests
assets/        destination photos
```

## How to run
1. Install Flutter and Android Studio (with an Android emulator, or a phone with USB debugging).
2. Clone the project:
   ```
   git clone https://github.com/imasha22/abc_travels.git
   cd abc_travels
   ```
3. Get packages and run:
   ```
   flutter pub get
   flutter run
   ```

## Run the tests
```
flutter test
```

## Build a release APK
```
flutter build apk --release
```
The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Notes
- Android only (tested on Android).
- Map tiles need internet. Everything else works offline.
- Favourites and trips are stored per device (one user per device).