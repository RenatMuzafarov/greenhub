/// Стан мережевого з'єднання застосунку.
abstract interface class INetworkMonitor {
  /// Чи є зараз доступ до Інтернету (не лише до Wi-Fi).
  Future<bool> isOnline();

  /// Потік змін: `true` — онлайн, `false` — офлайн. Без повторів.
  Stream<bool> get onStatusChange;
}
