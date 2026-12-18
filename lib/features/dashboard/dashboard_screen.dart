import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/dashboard/widgets/dashboard_view.dart';
import 'package:greenhub/features/dashboard/widgets/device_form_sheet.dart';
import 'package:greenhub/features/dashboard/widgets/live_sensors_section.dart';
import 'package:greenhub/features/dashboard/widgets/offline_dialog.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/user_avatar_button.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан теплиці, датчики та CRUD пристроїв.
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

class _DashboardScreenState extends State<DashboardScreen> {
  User? _user;
  List<Device> _devices = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load().then((_) => _warnIfOffline());
  }

  Future<void> _load() async {
    final user = await widget.auth.currentUser();
    if (!mounted) return;
    if (user == null) {
      await Navigator.pushReplacementNamed(context, AppRoutes.login);
      return;
    }
    final devices = await widget.devices.fetchAll(user.email);
    if (!mounted) return;
    setState(() {
      _user = user;
      _devices = devices;
      _loading = false;
    });
  }

  Future<void> _warnIfOffline() async {
    if (await widget.network.isOnline() || !mounted) return;
    await OfflineDialog.show(context);
  }

  Future<void> _add() async {
    final draft = await DeviceFormSheet.show(context);
    if (draft == null) return;
    final device = await widget.devices.create(
      ownerEmail: _user!.email,
      name: draft.name,
      type: draft.type,
      zone: draft.zone,
    );
    setState(() => _devices = [..._devices, device]);
    if (mounted) context.showSuccess('Пристрій «${device.name}» додано');
  }

  Future<void> _edit(Device device) async {
    final draft = await DeviceFormSheet.show(context, initial: device);
    if (draft == null) return;
    await _replace(
      device.copyWith(name: draft.name, type: draft.type, zone: draft.zone),
    );
    if (mounted) context.showSuccess('Зміни збережено');
  }

  Future<void> _replace(Device updated) async {
    final saved = await widget.devices.update(updated);
    setState(() {
      _devices = [
        for (final d in _devices)
          if (d.id == saved.id) saved else d,
      ];
    });
  }

  Future<void> _delete(Device device) async {
    final ok = await context.confirm(
      title: 'Видалити пристрій?',
      message: '«${device.name}» буде видалено без можливості відновлення.',
      action: 'Видалити',
    );
    if (!ok) return;
    await widget.devices.delete(device.id);
    setState(() => _devices = _devices.where((d) => d != device).toList());
    if (mounted) context.showSuccess('Пристрій видалено');
  }

  Future<void> _openProfile() async {
    await Navigator.pushNamed(context, AppRoutes.profile);
    final user = await widget.auth.currentUser();
    if (mounted && user != null) setState(() => _user = user);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(
        title: Text(user == null ? 'GreenHub' : 'Привіт, ${user.firstName}!'),
        actions: [
          if (user != null)
            UserAvatarButton(initials: user.initials, onPressed: _openProfile),
        ],
      ),
      floatingActionButton: _loading
          ? null
          : FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: const Text('Пристрій'),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : DashboardView(
              sensorsSection: LiveSensorsSection(repository: widget.sensors),
              devices: _devices,
              onRefresh: _load,
              onToggle: (d, on) => _replace(d.copyWith(isOn: on)),
              onEdit: _edit,
              onDelete: _delete,
            ),
    );
  }
}
