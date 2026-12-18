import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/dashboard/device_actions.dart';
import 'package:greenhub/features/dashboard/widgets/dashboard_view.dart';
import 'package:greenhub/features/dashboard/widgets/live_sensors_section.dart';
import 'package:greenhub/features/dashboard/widgets/offline_dialog.dart';
import 'package:greenhub/features/shared/widgets/error_state.dart';
import 'package:greenhub/features/shared/widgets/user_avatar_button.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан теплиці, датчики та CRUD пристроїв.
///
/// Завантаження — через [FutureBuilder] зі станами
/// «Завантаження / Помилка / Дані».
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.auth,
    required this.devices,
    required this.sensors,
    required this.network,
    super.key,
  });

  final IAuthRepository auth;
  final IDeviceRepository devices;
  final ISensorRepository sensors;
  final INetworkMonitor network;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with DeviceActions<DashboardScreen> {
  late Future<DashboardData?> _future;
  DashboardData? _data;

  @override
  IDeviceRepository get repository => widget.devices;

  @override
  DashboardData? get data => _data;

  @override
  void applyDevices(List<Device> devices) {
    final next = (user: _data!.user, devices: devices);
    setState(() {
      _data = next;
      _future = Future.value(next);
    });
  }

  @override
  void initState() {
    super.initState();
    _future = _fetch();
    _future.then((_) => _warnIfOffline(), onError: (_) {});
  }

  Future<DashboardData?> _fetch() async {
    final user = await widget.auth.currentUser();
    if (user == null) {
      if (mounted) {
        await Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
      return null;
    }
    final devices = await widget.devices.fetchAll(user.email);
    return _data = (user: user, devices: devices);
  }

  Future<void> _reload() {
    final next = _fetch();
    setState(() {
      _future = next;
    });
    return next.then((_) {}, onError: (_) {});
  }

  Future<void> _warnIfOffline() async {
    if (await widget.network.isOnline() || !mounted) return;
    await OfflineDialog.show(context);
  }

  Future<void> _openProfile() async {
    await Navigator.pushNamed(context, AppRoutes.profile);
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DashboardData?>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final user = data?.user;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              user == null ? 'GreenHub' : 'Привіт, ${user.firstName}!',
            ),
            actions: [
              if (user != null)
                UserAvatarButton(
                  initials: user.initials,
                  onPressed: _openProfile,
                ),
            ],
          ),
          floatingActionButton: data == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: addDevice,
                  icon: const Icon(Icons.add),
                  label: const Text('Пристрій'),
                ),
          body: switch (snapshot) {
            AsyncSnapshot(:final error?) when data == null => ErrorState(
              message: error is AppException
                  ? error.message
                  : 'Невідома помилка: $error',
              onRetry: _reload,
            ),
            _ when data == null => const Center(
              child: CircularProgressIndicator(),
            ),
            _ => DashboardView(
              sensorsSection: LiveSensorsSection(repository: widget.sensors),
              devices: data.devices,
              onRefresh: _reload,
              onToggle: toggleDevice,
              onEdit: editDevice,
              onDelete: deleteDevice,
            ),
          },
        );
      },
    );
  }
}
