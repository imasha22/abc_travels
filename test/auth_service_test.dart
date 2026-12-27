import 'package:abc_travels/data/app_database.dart';
import 'package:abc_travels/data/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<AuthService> _freshAuth() async {
  SharedPreferences.setMockInitialValues({});
  final db = await AppDatabase.open(path: inMemoryDatabasePath);
  return AuthService(db, await SharedPreferences.getInstance());
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('register then login works; wrong password fails', () async {
    final auth = await _freshAuth();
    await auth.register('Sam@Example.com', 'secret1');
    await auth.logout();
    await auth.login('sam@example.com', 'secret1');
    expect(auth.currentUser, 'sam@example.com');
    await expectLater(auth.login('sam@example.com', 'wrong'),
        throwsA(isA<AuthException>()));
  });

  test('login without an account is rejected', () async {
    final auth = await _freshAuth();
    await expectLater(auth.login('none@b.com', 'secret1'),
        throwsA(isA<AuthException>()));
  });

  test('duplicate registration is rejected', () async {
    final auth = await _freshAuth();
    await auth.register('a@b.com', 'secret1');
    await expectLater(auth.register('a@b.com', 'secret2'),
        throwsA(isA<AuthException>()));
  });
}
