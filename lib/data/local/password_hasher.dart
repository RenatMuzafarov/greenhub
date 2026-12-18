import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Хешування паролів: пароль ніколи не зберігається у відкритому вигляді.
///
/// Для кожного користувача генерується випадкова «сіль», тож однакові паролі
/// дають різні хеші.
abstract final class PasswordHasher {
  static final Random _random = Random.secure();

  static String newSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }
}
