import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/ui_mappers.dart';
import 'package:greenhub/features/shared/widgets/icon_badge.dart';
import 'package:material_ui/material_ui.dart';

/// Картка пристрою: тап — редагування, перемикач — увімк./вимк.,
/// кошик — видалення.
class DeviceTile extends StatelessWidget {
  const DeviceTile({
    required this.device,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final Device device;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = device.isOn ? AppColors.primary : AppColors.textSecondary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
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
              Switch(value: device.isOn, onChanged: onToggle),
              IconButton(
                tooltip: 'Видалити',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
