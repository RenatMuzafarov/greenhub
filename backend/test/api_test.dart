import 'dart:convert';

import 'package:greenhub_backend/greenhub_backend.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Handler app;

  setUp(() async => app = buildHandler(await Store.open(), Jwt('test')));

  Future<(int, dynamic)> call(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    final res = await app(
      Request(
        method,
        Uri.parse('http://localhost/api$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': ?(token == null ? null : 'Bearer $token')},
      ),
    );
    final text = await res.readAsString();
    return (res.statusCode, text.isEmpty ? null : jsonDecode(text));
  }

  const ira = {
    'name': 'Ірина',
    'email': 'Ira@Mail.com',
    'password': 'a1b2c3d4',
  };

  test('реєстрація → JWT, повтор — 409, слабкий пароль — 422', () async {
    final (code, body) = await call('POST', '/auth/register', body: ira);
    expect(code, 201);
    expect(body['user'], containsPair('email', 'ira@mail.com'));
    expect(body['user'], isNot(contains('hash')));
    expect((await call('POST', '/auth/register', body: ira)).$1, 409);
    final weak = {...ira, 'email': 'x@y.com', 'password': '1234'};
    expect((await call('POST', '/auth/register', body: weak)).$1, 422);
  });

  test('логін: невірний пароль — 401, правильний — токен', () async {
    await call('POST', '/auth/register', body: ira);
    final bad = {'email': 'ira@mail.com', 'password': 'wrong123'};
    expect((await call('POST', '/auth/login', body: bad)).$1, 401);
    final (code, body) = await call('POST', '/auth/login', body: ira);
    expect(code, 200);
    final (_, me) = await call('GET', '/me', token: body['token']);
    expect(me['name'], 'Ірина');
  });

  test('без токена — 401', () async {
    expect((await call('GET', '/devices')).$1, 401);
    expect((await call('GET', '/devices', token: 'abc')).$1, 401);
  });

  test('CRUD пристроїв і ізоляція користувачів', () async {
    final (_, s) = await call('POST', '/auth/register', body: ira);
    final token = s['token'] as String;
    const fan = {'name': 'Вентилятор', 'type': 'fan', 'zone': 'А'};
    final (created, device) = await call(
      'POST',
      '/devices',
      body: fan,
      token: token,
    );
    expect(created, 201);
    final id = device['id'];
    final (updated, d2) = await call(
      'PUT',
      '/devices/$id',
      body: {...fan, 'isOn': true},
      token: token,
    );
    expect((updated, d2['isOn']), (200, true));

    final other = {...ira, 'email': 'bob@mail.com'};
    final (_, s2) = await call('POST', '/auth/register', body: other);
    final (_, foreign) = await call('GET', '/devices', token: s2['token']);
    expect(foreign, isEmpty);
    final (del404, _) = await call(
      'DELETE',
      '/devices/$id',
      token: s2['token'],
    );
    expect(del404, 404);

    expect((await call('DELETE', '/devices/$id', token: token)).$1, 204);
    final (_, list) = await call('GET', '/devices', token: token);
    expect(list, isEmpty);
  });
}
