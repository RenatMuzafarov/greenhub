import 'package:greenhub/models/device.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:greenhub/widgets/icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Рядок пристрою з перемикачем стану.
///
/// У цій лабораторній перемикач лише відображає mock-стан; керування
/// з'явиться разом із бізнес-логікою.
class DeviceTile extends StatelessWidget {
  const DeviceTile({required this.device, this.onToggle, super.key});

  final Device device;
  final ValueChanged<bool>? onToggle;

  @override
  Widget build(BuildContext context) {
    final color = device.isOn ? AppColors.primary : AppColors.textSecondary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          children: [
            IconBadge(icon: device.type.icon, color: color),
            AppSpacing.gapM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${device.type.label} · ${device.zone}',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Switch(value: device.isOn, onChanged: onToggle ?? (_) {}),
          ],
        ),
      ),
    );
  }
}
