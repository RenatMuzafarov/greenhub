/// Помилка автентифікації з повідомленням, придатним для показу користувачу.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}
