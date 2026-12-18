/// Ліхтарик пристрою (реалізація — нативний плагін).
abstract interface class IFlashlight {
  /// Перемикає ліхтарик; повертає новий стан.
  ///
  /// Кидає `UnsupportedFeatureException`, якщо платформа чи пристрій
  /// не мають спалаху.
  Future<bool> toggle();
}
