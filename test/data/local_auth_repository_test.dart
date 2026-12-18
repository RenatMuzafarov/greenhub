import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/local/local_auth_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SharedPreferencesAsync prefs;
  late LocalAuthRepository repo;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    repo = LocalAuthRepository(prefs);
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
}
