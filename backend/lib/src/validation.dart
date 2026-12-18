/// Серверна валідація: клієнту довіряти не можна, тому правила
/// дублюються тут (ті самі, що в застосунку).
abstract final class Validation {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _letters = RegExp(r'[A-Za-zА-Яа-яІіЇїЄєҐґ]');
  static final _digit = RegExp(r'\d');
  static final _deviceTypes = {'fan', 'pump', 'lamp', 'heater'};

  static String? registration(Map<String, dynamic> body) {
    final name = body['name'];
    final email = body['email'];
    final password = body['password'];
    if (name is! String || name.trim().length < 2 || _digit.hasMatch(name)) {
      return "Ім'я: щонайменше 2 літери, без цифр";
    }
    if (email is! String || !_email.hasMatch(email.trim())) {
      return 'Некоректний email';
    }
    if (password is! String ||
        password.length < 8 ||
        !_letters.hasMatch(password) ||
        !_digit.hasMatch(password)) {
      return 'Пароль: щонайменше 8 символів, літери й цифри';
    }
    return null;
  }

  static String? device(Map<String, dynamic> body) {
    final name = body['name'];
    final zone = body['zone'];
    if (name is! String || name.trim().isEmpty || name.length > 40) {
      return 'Назва пристрою: 1–40 символів';
    }
    if (zone is! String || zone.trim().isEmpty || zone.length > 40) {
      return 'Зона: 1–40 символів';
    }
    if (!_deviceTypes.contains(body['type'])) return 'Невідомий тип пристрою';
    if (body['isOn'] != null && body['isOn'] is! bool) {
      return 'Поле isOn має бути булевим';
    }
    return null;
  }
}
