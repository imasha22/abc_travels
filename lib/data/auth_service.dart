import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_database.dart';

/// Error shown to the user (wrong password, duplicate account, ...).
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Register/login. Accounts live in the SQLite `users` table and passwords are
/// stored as SHA-256 hashes, never as text. The logged-in email is kept in
/// shared preferences so the user stays signed in.
class AuthService {
  final AppDatabase _db;
  final SharedPreferences _prefs;
  AuthService(this._db, this._prefs);

  static const _sessionKey = 'session_email';

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  /// Email of the logged-in user, or null.
  String? get currentUser => _prefs.getString(_sessionKey);

  Future<void> register(String email, String password) async {
    final key = email.trim().toLowerCase();
    if (await _db.passwordHashFor(key) != null) {
      throw const AuthException('An account with this email already exists');
    }
    await _db.insertUser(key, _hash(password));
    await _prefs.setString(_sessionKey, key);
  }

  Future<void> login(String email, String password) async {
    final key = email.trim().toLowerCase();
    final stored = await _db.passwordHashFor(key);
    if (stored == null) {
      throw const AuthException(
          'No account found for this email. Tap "Create account" first.');
    }
    if (stored != _hash(password)) {
      throw const AuthException('Wrong password. Try again.');
    }
    await _prefs.setString(_sessionKey, key);
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
  }
}