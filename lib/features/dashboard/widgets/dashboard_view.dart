import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/features/dashboard/widgets/device_tile.dart';
import 'package:greenhub/features/dashboard/widgets/empty_devices.dart';
import 'package:greenhub/features/dashboard/widgets/flashlight_easter_egg.dart';
import 'package:greenhub/features/dashboard/widgets/greenhouse_summary.dart';
import 'package:greenhub/features/shared/widgets/adaptive_grid.dart';
import 'package:greenhub/features/shared/widgets/responsive_center.dart';
import 'package:greenhub/features/shared/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Розмітка головного екрана. Не має стану: усі дані й дії — ззовні.
class DashboardView extends StatelessWidget {
  const DashboardView({
    required this.sensorsSection,
    required this.devices,
    required this.onRefresh,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Widget sensorsSection;
  final List<Device> devices;
  final Future<void> Function() onRefresh;
  final void Function(Device device, bool isOn) onToggle;
  final ValueChanged<Device> onEdit;
  final ValueChanged<Device> onDelete;

  @override
  Widget build(BuildContext context) {
    final active = devices.where((d) => d.isOn).length;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GreenhouseSummary(
              name: 'Моя теплиця',
              status: 'Показники датчиків — у реальному часі (MQTT)',
              activeDevices: active,
              totalDevices: devices.length,
              badge: const FlashlightEasterEgg(),
            ),
            const SizedBox(height: 8),
            sensorsSection,
            SectionHeader(
              title: 'Пристрої',
              trailing: '$active з ${devices.length} увімкнено',
            ),
            if (devices.isEmpty)
              const EmptyDevices()
            else
              AdaptiveGrid(
                minItemWidth: 320,
                maxColumns: 2,
                children: [
                  for (final d in devices)
                    DeviceTile(
                      device: d,
                      onToggle: (on) => onToggle(d, on),
                      onTap: () => onEdit(d),
                      onDelete: () => onDelete(d),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
