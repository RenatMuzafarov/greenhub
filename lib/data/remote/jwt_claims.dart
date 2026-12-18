import 'dart:convert';

/// Читає поле `exp` з JWT без перевірки підпису.
///
/// Перевіряє підпис лише сервер (секретний ключ є тільки в нього);
/// клієнту термін потрібен, щоб не надсилати свідомо прострочений токен.
DateTime? jwtExpiry(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = utf8.decode(base64Url.decode(base64.normalize(parts[1])));
    final exp = (jsonDecode(payload) as Map<String, dynamic>)['exp'];
    return exp is int
        ? DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true)
        : null;
  } on FormatException {
    return null;
  }
}
