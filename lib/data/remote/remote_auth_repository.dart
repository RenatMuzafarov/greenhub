import 'dart:convert';

import 'package:greenhub/data/remote/api_client.dart';
import 'package:greenhub/data/remote/jwt_claims.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/services/session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [IAuthRepository] поверх REST API з JWT.
///
/// Профіль кешується локально: без мережі [currentUser] повертає останню
/// відому копію, тож офлайн-автологін працює й тут.
class RemoteAuthRepository implements IAuthRepository {
  RemoteAuthRepository(this._api, this._session, this._prefs);

  final ApiClient _api;
  final ISessionStorage _session;
  final SharedPreferencesAsync _prefs;

  static const _cacheKey = 'cache:user';

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) => _authenticate('/auth/register', {
    'name': name,
    'email': email,
    'password': password,
  });

  @override
  Future<User> login({required String email, required String password}) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  Future<User> _authenticate(String path, Map<String, String> body) async {
    final Map<String, dynamic> json;
    try {
      json = await _api.send(
        (d) => d.post<Map<String, dynamic>>(path, data: body),
      );
    } on ServerException catch (e) {
      throw AuthException(e.message);
    }
    final token = json['token'] as String;
    final user = User.fromJson(json['user'] as Map<String, dynamic>);
    await _session.write(
      Session(
        email: user.email,
        token: token,
        expiresAt: jwtExpiry(token) ?? DateTime.now(),
      ),
    );
    await _cache(user);
    return user;
  }

  @override
  Future<User?> currentUser() async {
    final session = await _session.read();
    if (session == null) return null;
    if (session.isExpired()) {
      await logout();
      return null;
    }
    try {
      final json = await _api.send((d) => d.get<Map<String, dynamic>>('/me'));
      final user = User.fromJson(json);
      await _cache(user);
      return user;
    } on NetworkException {
      return _cached();
    } on ServerException catch (e) {
      if (!e.isUnauthorized) return _cached();
      await logout();
      return null;
    }
  }

  @override
  Future<User> updateProfile(User user) async {
    final json = await _api.send(
      (d) => d.patch<Map<String, dynamic>>('/me', data: {'name': user.name}),
    );
    final saved = User.fromJson(json);
    await _cache(saved);
    return saved;
  }

  @override
  Future<void> logout() async {
    await _session.clear();
    await _prefs.remove(_cacheKey);
  }

  Future<void> _cache(User user) =>
      _prefs.setString(_cacheKey, jsonEncode(user.toJson()));

  Future<User?> _cached() async {
    final raw = await _prefs.getString(_cacheKey);
    return raw == null
        ? null
        : User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
