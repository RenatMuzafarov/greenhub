import 'package:greenhub/domain/models/user.dart';

/// Контракт підсистеми автентифікації.
///
/// UI залежить лише від цього інтерфейсу. Сьогодні його реалізує локальне
/// сховище, завтра — REST API, і жоден екран при цьому не зміниться.
abstract interface class IAuthRepository {
  /// Створює акаунт. Кидає `AuthException`, якщо email уже зайнятий.
  Future<User> register({
    required String name,
    required String email,
    required String password,
  });

  /// Перевіряє пару email/пароль. Кидає `AuthException` при невдачі.
  Future<User> login({required String email, required String password});

  /// Поточний авторизований користувач або `null`.
  Future<User?> currentUser();

  Future<User> updateProfile(User user);

  Future<void> logout();
}
