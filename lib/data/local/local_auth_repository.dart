import 'dart:convert';
import 'dart:math';

import 'package:greenhub/app/app_config.dart';
import 'package:greenhub/data/local/password_hasher.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Облікові записи — у key-value сховищі (`user:<email>`), а сесія —
/// у захищеному сховищі [ISessionStorage] з токеном і терміном дії.
class LocalAuthRepository implements IAuthRepository {
  LocalAuthRepository(this._prefs, this._session);

  final SharedPreferencesAsync _prefs;
  final ISessionStorage _session;
  final Random _random = Random.secure();

  static String _userKey(String email) => 'user:${email.toLowerCase()}';

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = _userKey(email.trim());
    if (await _prefs.containsKey(key)) {
      throw const AuthException('Користувач з таким email уже існує');
    }
    final salt = PasswordHasher.newSalt();
    final user = User(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      createdAt: DateTime.now(),
    );
    await _prefs.setString(
      key,
      jsonEncode({
        ..._toJson(user),
        'salt': salt,
        'hash': PasswordHasher.hash(password, salt),
      }),
    );
    await _startSession(user.email);
    return user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final record = await _read(email.trim());
    final salt = record?['salt'] as String?;
    if (record == null ||
        salt == null ||
        PasswordHasher.hash(password, salt) != record['hash']) {
      throw const AuthException('Невірний email або пароль');
    }
    final user = _fromJson(record);
    await _startSession(user.email);
    return user;
  }

  @override
  Future<User?> currentUser() async {
    final session = await _session.read();
    if (session == null) return null;
    if (session.isExpired()) {
      await _session.clear();
      return null;
    }
    final record = await _read(session.email);
    return record == null ? null : _fromJson(record);
  }

  @override
  Future<User> updateProfile(User user) async {
    final record = await _read(user.email);
    if (record == null) throw const AuthException('Акаунт не знайдено');
    record.addAll(_toJson(user));
    await _prefs.setString(_userKey(user.email), jsonEncode(record));
    return user;
  }

  @override
  Future<void> logout() => _session.clear();

  Future<void> _startSession(String email) {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return _session.write(
      Session(
        email: email,
        token: base64UrlEncode(bytes),
        expiresAt: DateTime.now().add(AppConfig.sessionLifetime),
      ),
    );
  }

  Future<Map<String, Object?>?> _read(String email) async {
    final raw = await _prefs.getString(_userKey(email));
    return raw == null ? null : jsonDecode(raw) as Map<String, Object?>;
  }

  static Map<String, Object?> _toJson(User u) => {
    'name': u.name,
    'email': u.email,
    'createdAt': u.createdAt.toIso8601String(),
  };

  static User _fromJson(Map<String, Object?> json) => User(
    name: json['name']! as String,
    email: json['email']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
  );
}
