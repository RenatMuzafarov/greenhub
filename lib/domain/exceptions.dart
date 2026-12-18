/// Базовий виняток застосунку з повідомленням для користувача.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Помилка автентифікації (невірний пароль, зайнятий email…).
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Сервер недоступний: немає мережі, тайм-аут, відмова з'єднання.
class NetworkException extends AppException {
  const NetworkException([
    super.message = "Немає з'єднання з сервером. Перевірте мережу",
  ]);
}

/// Функція недоступна на цьому пристрої чи платформі (напр., ліхтарик).
class UnsupportedFeatureException extends AppException {
  const UnsupportedFeatureException(super.message);
}

/// Сервер відповів кодом не 2xx.
class ServerException extends AppException {
  const ServerException(super.message, {required this.statusCode});

  final int statusCode;

  bool get isUnauthorized => statusCode == 401;
}
