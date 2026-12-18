import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/counter/counter_command.dart';

void main() {
  group('CounterCommand.parse', () {
    test('ціле додатне число → AddCommand', () {
      final command = CounterCommand.parse('42');
      expect(command, isA<AddCommand>());
      expect((command as AddCommand).value, 42);
    });

    test('від’ємне число та пробіли по краях', () {
      final command = CounterCommand.parse('  -7 ');
      expect((command as AddCommand).value, -7);
    });

    test('точна фраза → ResetCommand', () {
      expect(CounterCommand.parse('Avada Kedavra'), isA<ResetCommand>());
    });

    test('фраза в іншому регістрі не скидає лічильник', () {
      expect(CounterCommand.parse('avada kedavra'), isA<InvalidCommand>());
    });

    for (final input in ['', '   ', 'abc', '1.5', '2,5', '12a', '#!', '--3']) {
      test('невалідне введення «$input» → InvalidCommand', () {
        expect(CounterCommand.parse(input), isA<InvalidCommand>());
      });
    }

    test('занадто велике число відхиляється', () {
      expect(CounterCommand.parse('99999999999'), isA<InvalidCommand>());
    });
  });
}
