import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

Response jsonOk(Object? body, {int status = 200}) =>
    Response(status, body: jsonEncode(body), headers: _json);

/// Помилка у єдиному форматі: `{"error": "текст для користувача"}`.
Response jsonError(int status, String message) =>
    Response(status, body: jsonEncode({'error': message}), headers: _json);

/// Тіло запиту як JSON-об'єкт; null — якщо тіло не є об'єктом.
Future<Map<String, dynamic>?> readJson(Request request) async {
  try {
    final body = jsonDecode(await request.readAsString());
    return body is Map<String, dynamic> ? body : null;
  } on FormatException {
    return null;
  }
}

/// Email авторизованого користувача (кладе його [authMiddleware]).
String userOf(Request request) => request.context['user']! as String;

/// Перевіряє `Authorization: Bearer <JWT>` для всіх шляхів, крім [open].
Middleware authMiddleware(
  String? Function(String token) verify, {
  required Set<String> open,
}) {
  return (inner) => (request) {
    if (open.contains(request.url.path)) return inner(request);
    final header = request.headers['authorization'] ?? '';
    final email = header.startsWith('Bearer ')
        ? verify(header.substring(7))
        : null;
    if (email == null) {
      return jsonError(401, 'Сесія недійсна або закінчилась. Увійдіть знову');
    }
    return inner(request.change(context: {'user': email}));
  };
}

/// Будь-який необроблений виняток → 500 з JSON, а не HTML-сторінка.
Middleware errorsAsJson() =>
    (inner) => (request) async {
      try {
        return await inner(request);
      } on Object catch (e, st) {
        // Деталі — лише в журнал сервера, клієнту — загальне повідомлення.
        stderr.writeln('ERROR ${request.method} ${request.url}: $e\n$st');
        return jsonError(500, 'Внутрішня помилка сервера');
      }
    };
