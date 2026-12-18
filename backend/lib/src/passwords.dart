import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Хешування паролів PBKDF2-HMAC-SHA256 (RFC 8018) з випадковою сіллю.
///
/// 10 000 ітерацій роблять перебір словником повільним; сіль — щоб однакові
/// паролі мали різні хеші.
abstract final class Passwords {
  static const iterations = 10000;
  static final _random = Random.secure();

  static String newSalt() =>
      base64Url.encode(List.generate(16, (_) => _random.nextInt(256)));

  static String hash(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = Uint8List.fromList([...utf8.encode(salt), 0, 0, 0, 1]);
    var u = hmac.convert(block).bytes;
    final result = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return base64Url.encode(result);
  }

  /// Порівняння за сталий час — без витоку через тривалість перевірки.
  static bool verify(String password, String salt, String expected) {
    final actual = hash(password, salt);
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }
}
