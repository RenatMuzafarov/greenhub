import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/data/mock_data.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:greenhub/widgets/adaptive_grid.dart';
import 'package:greenhub/widgets/device_tile.dart';
import 'package:greenhub/widgets/greenhouse_summary.dart';
import 'package:greenhub/widgets/responsive_center.dart';
import 'package:greenhub/widgets/section_header.dart';
import 'package:greenhub/widgets/sensor_card.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан теплиці, показники датчиків і пристрої.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;
    const devices = MockData.devices;
    final active = devices.where((d) => d.isOn).length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Привіт, ${user.name.split(' ').first}!'),
        actions: [
          IconButton(
            tooltip: 'Профіль',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
            icon: CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Text(
                user.initials,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GreenhouseSummary(
                name: user.greenhouse,
                status: 'Усі показники в нормі · оновлено щойно',
                activeDevices: active,
                totalDevices: devices.length,
              ),
              const SectionHeader(title: 'Датчики', trailing: '4 активні'),
              AdaptiveGrid(
                children: [
                  for (final s in MockData.sensors) SensorCard(reading: s),
                ],
              ),
              SectionHeader(
                title: 'Пристрої',
                trailing: '$active з ${devices.length} увімкнено',
              ),
              AdaptiveGrid(
                minItemWidth: 320,
                maxColumns: 2,
                children: [for (final d in devices) DeviceTile(device: d)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
