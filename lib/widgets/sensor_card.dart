import 'package:greenhub/models/sensor_reading.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:greenhub/widgets/icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Картка з поточним показником одного датчика.
class SensorCard extends StatelessWidget {
  const SensorCard({required this.reading, super.key});

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: reading.icon, color: reading.color),
            AppSpacing.gapM,
            Text(
              reading.title,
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
            if (reading.hint.isNotEmpty)
              Text(
                reading.hint,
                style: text.bodySmall?.copyWith(color: reading.color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}
