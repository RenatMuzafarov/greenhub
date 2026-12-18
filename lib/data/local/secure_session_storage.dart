import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:greenhub/domain/services/session_storage.dart';

/// Сесія в захищеному сховищі ОС: Android Keystore / iOS Keychain.
///
/// На відміну від SharedPreferences, дані шифруються ключем, який не можна
/// витягти з пристрою разом із файлами застосунку.
class SecureSessionStorage implements ISessionStorage {
  const SecureSessionStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _key = 'greenhub.session';

  @override
  Future<Session?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
