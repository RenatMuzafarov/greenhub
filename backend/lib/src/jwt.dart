import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Мінімальна реалізація JSON Web Token (HS256, RFC 7519).
///
/// Токен = base64url(header).base64url(payload).base64url(HMAC-SHA256).
/// Підпис гарантує, що клієнт не змінив `sub` чи `exp`.
class Jwt {
  Jwt(String secret, {this.lifetime = const Duration(days: 7)})
    : _hmac = Hmac(sha256, utf8.encode(secret));

  final Hmac _hmac;
  final Duration lifetime;

  static final _header = _b64(utf8.encode('{"alg":"HS256","typ":"JWT"}'));

  String sign(String subject, {DateTime? now}) {
    final issued = now ?? DateTime.now();
    final payload = _b64(
      utf8.encode(
        jsonEncode({
          'sub': subject,
          'iat': _seconds(issued),
          'exp': _seconds(issued.add(lifetime)),
        }),
      ),
    );
    final body = '$_header.$payload';
    return '$body.${_signature(body)}';
  }

  /// Повертає `sub`, якщо підпис правильний і термін не минув, інакше null.
  String? verify(String token, {DateTime? now}) {
    final parts = token.split('.');
    if (parts.length != 3 || parts[0] != _header) return null;
    if (_signature('${parts[0]}.${parts[1]}') != parts[2]) return null;
    try {
      final claims =
          jsonDecode(utf8.decode(base64Url.decode(base64.normalize(parts[1]))))
              as Map<String, dynamic>;
      final exp = claims['exp'] as int;
      if (_seconds(now ?? DateTime.now()) >= exp) return null;
      return claims['sub'] as String;
    } on FormatException {
      return null;
    }
  }

  String _signature(String body) =>
      _b64(_hmac.convert(utf8.encode(body)).bytes);

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static int _seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
}
