import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Заглушка, коли користувач ще не додав жодного пристрою.
class EmptyDevices extends StatelessWidget {
  const EmptyDevices({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          children: [
            const Icon(Icons.devices_other, size: 48, color: AppColors.border),
            AppSpacing.gapS,
            Text(
              'Пристроїв ще немає',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'Натисніть «+ Пристрій», щоб додати перший',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
