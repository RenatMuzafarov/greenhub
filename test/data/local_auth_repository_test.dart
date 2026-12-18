import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/local/local_auth_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../fakes/fake_repositories.dart';

void main() {
  late SharedPreferencesAsync prefs;
  late LocalAuthRepository repo;
  late InMemorySessionStorage session;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    session = InMemorySessionStorage();
    repo = LocalAuthRepository(prefs, session);
  });

  test('реєстрація зберігає користувача та відкриває сесію', () async {
    await repo.register(
      name: 'Ірина',
      email: 'Ira@Mail.com',
      password: 'a1b2c3d4',
    );
    final user = await repo.currentUser();
    expect(user?.email, 'ira@mail.com');
  });

  test('пароль зберігається лише у вигляді хешу', () async {
    await repo.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    final raw = await prefs.getString('user:ira@mail.com');
    expect(raw, isNot(contains('a1b2c3d4')));
    expect(raw, contains('hash'));
  });

  test('повторна реєстрація з тим самим email заборонена', () async {
    await repo.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    expect(
      () => repo.register(
        name: 'Інша',
        email: 'ira@mail.com',
        password: 'x1y2z3w4',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('логін: успіх і невірний пароль', () async {
    await repo.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    await repo.logout();
    expect(await repo.currentUser(), isNull);

    expect(
      () => repo.login(email: 'ira@mail.com', password: 'wrong123'),
      throwsA(isA<AuthException>()),
    );
    final user = await repo.login(email: 'ira@mail.com', password: 'a1b2c3d4');
    expect(user.name, 'Ірина');
  });

  test('сесія має токен і термін дії; прострочена — недійсна', () async {
    await repo.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    final s = session.session!;
    expect(s.token.length, greaterThanOrEqualTo(40));
    expect(s.expiresAt.isAfter(DateTime.now()), isTrue);

    session.session = Session(
      email: s.email,
      token: s.token,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    expect(await repo.currentUser(), isNull);
    expect(session.session, isNull);
  });
}
