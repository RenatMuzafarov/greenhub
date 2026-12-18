import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/features/dashboard/widgets/device_tile.dart';
import 'package:greenhub/features/dashboard/widgets/empty_devices.dart';
import 'package:greenhub/features/dashboard/widgets/greenhouse_summary.dart';
import 'package:greenhub/features/dashboard/widgets/sensor_card.dart';
import 'package:greenhub/features/shared/widgets/adaptive_grid.dart';
import 'package:greenhub/features/shared/widgets/responsive_center.dart';
import 'package:greenhub/features/shared/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Розмітка головного екрана. Не має стану: усі дані й дії — ззовні.
class DashboardView extends StatelessWidget {
  const DashboardView({
    required this.sensors,
    required this.devices,
    required this.onRefresh,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<SensorReading> sensors;
  final List<Device> devices;
  final Future<void> Function() onRefresh;
  final void Function(Device device, bool isOn) onToggle;
  final ValueChanged<Device> onEdit;
  final ValueChanged<Device> onDelete;

  @override
  Widget build(BuildContext context) {
    final active = devices.where((d) => d.isOn).length;
    final alerts = sensors.where((s) => !s.isNormal).length;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GreenhouseSummary(
              name: 'Моя теплиця',
              status: alerts == 0
                  ? 'Усі показники в нормі'
                  : 'Потребують уваги: $alerts',
              activeDevices: active,
              totalDevices: devices.length,
            ),
            SectionHeader(title: 'Датчики', trailing: '${sensors.length}'),
            AdaptiveGrid(
              children: [for (final s in sensors) SensorCard(reading: s)],
            ),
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
