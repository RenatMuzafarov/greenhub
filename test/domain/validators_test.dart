import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/domain/validators.dart';

void main() {
  group('Validators.email', () {
    test('коректний email', () {
      expect(Validators.email('user@mail.com'), isNull);
      expect(Validators.email('  a.b+c@sub.domain.ua '), isNull);
    });
    test('без @ або без домену', () {
      expect(Validators.email('user.mail.com'), contains('@'));
      expect(Validators.email('user@mail'), contains('домен'));
      expect(Validators.email(''), isNotNull);
    });
  });

  group('Validators.password', () {
    test('мінімум 8 символів', () {
      expect(Validators.password('abc123'), contains('8'));
    });
    test('літери та цифри обовʼязкові', () {
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('green2026'), isNull);
    });
    test('підтвердження пароля', () {
      final confirm = Validators.confirm(() => 'green2026');
      expect(confirm('green2026'), isNull);
      expect(confirm('green2027'), isNotNull);
    });
  });

  group('Validators.name', () {
    test('імʼя без цифр', () {
      expect(Validators.name('Олександр Коваль'), isNull);
      expect(Validators.name("Мар'яна Іваненко-Ткач"), isNull);
      expect(Validators.name('Ivan3'), contains('цифр'));
      expect(Validators.name('A'), isNotNull);
    });
  });
}
