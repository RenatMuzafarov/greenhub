import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/ui_mappers.dart';
import 'package:greenhub/features/shared/widgets/icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Картка з поточним показником одного датчика.
class SensorCard extends StatelessWidget {
  const SensorCard({required this.reading, super.key});

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final kind = reading.kind;
    final hintColor = reading.isNormal ? kind.color : AppColors.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: kind.icon, color: kind.color),
            AppSpacing.gapM,
            Text(
              kind.title,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                reading.formatted,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              reading.isNormal ? kind.norm : 'Поза нормою!',
              style: text.bodySmall?.copyWith(color: hintColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
