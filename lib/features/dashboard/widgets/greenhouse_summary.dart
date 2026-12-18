import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Банер-підсумок стану теплиці у верхній частині головного екрана.
class GreenhouseSummary extends StatelessWidget {
  const GreenhouseSummary({
    required this.name,
    required this.status,
    required this.activeDevices,
    required this.totalDevices,
    this.badge,
    super.key,
  });

  final String name;
  final String status;
  final int activeDevices;
  final int totalDevices;

  /// Значок праворуч; за замовчуванням — листок.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const onColor = Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleLarge?.copyWith(color: onColor)),
                  AppSpacing.gapS,
                  Text(
                    status,
                    style: text.bodyMedium?.copyWith(color: onColor),
                  ),
                  AppSpacing.gapS,
                  Text(
                    'Активних пристроїв: $activeDevices з $totalDevices',
                    style: text.bodyMedium?.copyWith(color: onColor),
                  ),
                ],
              ),
            ),
            badge ?? const Icon(Icons.eco, color: onColor, size: 56),
          ],
        ),
      ),
    );
  }
}
