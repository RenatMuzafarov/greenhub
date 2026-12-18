import 'package:greenhub/domain/models/session.dart';

/// Сховище сесії. Реалізація має бути захищеною (Keystore / Keychain).
abstract interface class ISessionStorage {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}
