import 'package:material_ui/material_ui.dart';

/// Велике табло з поточним значенням лічильника.
///
/// Нове значення «в'їжджає» з анімацією, тому користувач одразу бачить,
/// що стан змінився.
class CounterDisplay extends StatelessWidget {
  const CounterDisplay({required this.value, super.key});

  final int value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = value < 0 ? scheme.error : scheme.primary;
    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Text(
              'Поточне значення',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$value',
                key: ValueKey<int>(value),
                style: Theme.of(context).textTheme.displayLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
