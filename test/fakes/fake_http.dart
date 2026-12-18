import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Відповідь підробленого сервера: (код, JSON-тіло).
typedef FakeReply = (int, Object?);

/// Адаптер `dio` без мережі: кожен запит обробляє [handler].
/// `null` з обробника імітує відсутність з'єднання.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  FakeReply? Function(RequestOptions request) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = handler(options);
    if (reply == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final (status, body) = reply;
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// JWT з потрібним `exp` (підпис клієнт не перевіряє).
String fakeJwt(DateTime expiry) {
  String b64(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final exp = expiry.millisecondsSinceEpoch ~/ 1000;
  return '${b64({'alg': 'HS256'})}.${b64({'sub': 'a', 'exp': exp})}.sig';
}
