import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/ui_mappers.dart';
import 'package:greenhub/features/shared/widgets/icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Картка датчика. Поки даних немає ([reading] == null) — показує «—».
class SensorCard extends StatelessWidget {
  const SensorCard({required this.kind, this.reading, super.key});

  final SensorKind kind;
  final SensorReading? reading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = reading;
    final normal = r?.isNormal ?? true;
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
                r?.formatted ?? '— ${kind.unit}',
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              r == null
                  ? 'Очікування даних…'
                  : (normal ? kind.norm : 'Поза нормою!'),
              style: text.bodySmall?.copyWith(
                color: normal ? kind.color : AppColors.danger,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
