import 'package:greenhub_backend/greenhub_backend.dart';
import 'package:greenhub_backend/src/passwords.dart';
import 'package:test/test.dart';

void main() {
  final jwt = Jwt('secret', lifetime: const Duration(hours: 1));

  test('підписаний токен перевіряється і повертає sub', () {
    final token = jwt.sign('a@b.com');
    expect(token.split('.'), hasLength(3));
    expect(jwt.verify(token), 'a@b.com');
  });

  test('змінений payload або чужий ключ — недійсні', () {
    final token = jwt.sign('a@b.com');
    final parts = token.split('.');
    final forged = Jwt('secret').sign('evil@b.com').split('.')[1];
    expect(jwt.verify('${parts[0]}.$forged.${parts[2]}'), isNull);
    expect(Jwt('other').verify(token), isNull);
    expect(jwt.verify('not-a-token'), isNull);
  });

  test('прострочений токен недійсний', () {
    final past = DateTime.now().subtract(const Duration(hours: 2));
    expect(jwt.verify(jwt.sign('a@b.com', now: past)), isNull);
  });

  test('PBKDF2: однаковий пароль з різною сіллю — різні хеші', () {
    final s1 = Passwords.newSalt();
    final s2 = Passwords.newSalt();
    final h1 = Passwords.hash('green2026', s1);
    expect(h1, isNot(Passwords.hash('green2026', s2)));
    expect(Passwords.verify('green2026', s1, h1), isTrue);
    expect(Passwords.verify('green2027', s1, h1), isFalse);
  });
}
