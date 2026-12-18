import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/remote/api_client.dart';
import 'package:greenhub/data/remote/remote_auth_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../fakes/fake_http.dart';
import '../fakes/fake_repositories.dart';

void main() {
  late FakeHttpAdapter server;
  late InMemorySessionStorage session;
  late RemoteAuthRepository repo;
  final expiry = DateTime.utc(2030);
  final userJson = {
    'name': 'Ірина Мельник',
    'email': 'ira@mail.com',
    'createdAt': '2026-12-01T10:00:00Z',
  };

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    session = InMemorySessionStorage();
    server = FakeHttpAdapter(
      (r) => switch (r.path) {
        '/auth/login' => (200, {'token': fakeJwt(expiry), 'user': userJson}),
        '/me' => (200, userJson),
        _ => (404, {'error': 'Немає такого'}),
      },
    );
    final api = ApiClient(
      baseUrl: 'http://test/api',
      session: session,
      adapter: server,
    );
    repo = RemoteAuthRepository(api, session, SharedPreferencesAsync());
  });

  test('логін: JWT у сесії, термін дії з токена, Bearer у запитах', () async {
    final user = await repo.login(email: 'ira@mail.com', password: 'a1b2c3d4');
    expect(user.firstName, 'Ірина');
    expect(session.session!.expiresAt, expiry);

    await repo.currentUser();
    final auth = server.requests.last.headers['Authorization'];
    expect(auth, 'Bearer ${session.session!.token}');
  });

  test('помилка сервера → AuthException з текстом сервера', () async {
    server.handler = (_) => (401, {'error': 'Невірний email або пароль'});
    expect(
      () => repo.login(email: 'ira@mail.com', password: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Невірний email або пароль',
        ),
      ),
    );
  });

  test('офлайн: профіль із кешу (офлайн-автологін)', () async {
    await repo.login(email: 'ira@mail.com', password: 'a1b2c3d4');
    server.handler = (_) => null;
    final user = await repo.currentUser();
    expect(user?.email, 'ira@mail.com');
  });

  test('401 на /me → сесію видалено, користувача немає', () async {
    await repo.login(email: 'ira@mail.com', password: 'a1b2c3d4');
    server.handler = (_) => (401, {'error': 'Сесія недійсна'});
    expect(await repo.currentUser(), isNull);
    expect(session.session, isNull);
  });

  test('без мережі логін → NetworkException', () async {
    server.handler = (_) => null;
    expect(
      () => repo.login(email: 'ira@mail.com', password: 'a1b2c3d4'),
      throwsA(isA<NetworkException>()),
    );
  });

  test('монітор мережі офлайн → запит не надсилається взагалі', () async {
    final api = ApiClient(
      baseUrl: 'http://test/api',
      session: session,
      network: FakeNetworkMonitor(online: false),
      adapter: server,
    );
    final offline = RemoteAuthRepository(
      api,
      session,
      SharedPreferencesAsync(),
    );
    await expectLater(
      () => offline.login(email: 'ira@mail.com', password: 'a1b2c3d4'),
      throwsA(isA<NetworkException>()),
    );
    expect(server.requests, isEmpty);
  });
}
