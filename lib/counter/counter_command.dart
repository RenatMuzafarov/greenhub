/// Команда, отримана з поля введення після валідації.
///
/// Парсер нічого не знає про UI: він лише перетворює рядок на одну з
/// трьох команд, тому його легко покрити юніт-тестами.
sealed class CounterCommand {
  const CounterCommand();

  /// Фраза, що обнуляє лічильник (порівняння чутливе до регістру).
  static const resetPhrase = 'Avada Kedavra';

  /// Максимальне за модулем число, яке можна ввести за один раз.
  static const maxStep = 1000000000;

  static final RegExp _integer = RegExp(r'^[+-]?\d+$');
  static final RegExp _decimal = RegExp(r'^[+-]?\d*[.,]\d+$');

  /// Розбирає [raw] і повертає команду. Ніколи не кидає винятків.
  static CounterCommand parse(String raw) {
    final input = raw.trim();
    if (input.isEmpty) {
      return const InvalidCommand('Поле порожнє — введіть ціле число');
    }
    if (input == resetPhrase) {
      return const ResetCommand();
    }
    if (_decimal.hasMatch(input)) {
      return const InvalidCommand('Дробові числа не підтримуються');
    }
    if (!_integer.hasMatch(input)) {
      return InvalidCommand('«$input» не є цілим числом');
    }
    final value = int.tryParse(input);
    if (value == null || value.abs() > maxStep) {
      return const InvalidCommand('Число завелике: допустимо ±$maxStep');
    }
    return AddCommand(value);
  }
}

/// Додати [value] до поточного значення лічильника.
final class AddCommand extends CounterCommand {
  const AddCommand(this.value);

  final int value;
}

/// Скинути лічильник до нуля.
final class ResetCommand extends CounterCommand {
  const ResetCommand();
}

/// Невалідне введення: стан не змінюється, користувач бачить [message].
final class InvalidCommand extends CounterCommand {
  const InvalidCommand(this.message);

  final String message;
}
