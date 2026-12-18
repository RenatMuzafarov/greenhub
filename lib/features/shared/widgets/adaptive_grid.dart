import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Сітка, кількість колонок якої залежить від доступної ширини.
///
/// На відміну від `GridView`, елементи не мають фіксованої висоти, тому
/// вміст картки ніколи не «вилазить» за її межі.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    required this.children,
    this.minItemWidth = 160,
    this.maxColumns = 4,
    super.key,
  });

  final List<Widget> children;

  /// Мінімальна ширина елемента, при якій ще додається нова колонка.
  final double minItemWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.m;
        final width = constraints.maxWidth;
        final fit = ((width + gap) / (minItemWidth + gap)).floor();
        final columns = fit.clamp(1, maxColumns);
        final itemWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
