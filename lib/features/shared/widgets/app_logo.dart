import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Логотип GreenHub: іконка-листок у заокругленому квадраті + назва.
class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 64, this.showTitle = true, super.key});

  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(Icons.eco, color: Colors.white, size: size * 0.6),
      ),
    );
    if (!showTitle) return badge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        AppSpacing.gapS,
        Text(
          'GreenHub',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ],
    );
  }
}
