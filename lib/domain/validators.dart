/// Бізнес-правила валідації вхідних даних.
///
/// Кожен метод повертає `null`, якщо значення коректне, або текст помилки —
/// саме такий контракт очікує `TextFormField.validator`.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$');
  static final _hasDigit = RegExp(r'\d');
  static final _hasLetter = RegExp(r'[A-Za-zА-Яа-яІіЇїЄєҐґ]');
  static final _nameChars = RegExp(r"^[A-Za-zА-Яа-яІіЇїЄєҐґ' -]+$");

  static const minPasswordLength = 8;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Введіть email';
    if (!v.contains('@')) return 'Email має містити символ @';
    if (!_email.hasMatch(v)) return 'Email має містити домен, напр. mail.com';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.length < minPasswordLength) {
      return 'Пароль — щонайменше $minPasswordLength символів';
    }
    if (!_hasDigit.hasMatch(v) || !_hasLetter.hasMatch(v)) {
      return 'Пароль має містити літери та цифри';
    }
    return null;
  }

  static String? Function(String?) confirm(String Function() original) {
    return (value) => value == original() ? null : 'Паролі не збігаються';
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 2) return "Ім'я — щонайменше 2 символи";
    if (_hasDigit.hasMatch(v)) return "Ім'я не може містити цифр";
    if (!_nameChars.hasMatch(v)) return "Ім'я містить недопустимі символи";
    return null;
  }

  static String? required(String? value, {String field = 'Поле'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field не може бути порожнім';
    if (v.length > 40) return '$field — не довше 40 символів';
    return null;
  }
}
