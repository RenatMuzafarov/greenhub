import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/features/dashboard/widgets/device_form_sheet.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Дані головного екрана: власник і його пристрої.
typedef DashboardData = ({User user, List<Device> devices});

/// CRUD пристроїв для головного екрана.
///
/// Кожна дія — запит до репозиторію; помилки мережі/сервера показуються
/// повідомленням, а список не змінюється.
mixin DeviceActions<T extends StatefulWidget> on State<T> {
  IDeviceRepository get repository;

  DashboardData? get data;

  /// Підставити новий список після успішної операції.
  void applyDevices(List<Device> devices);

  Future<void> addDevice() async {
    final user = data?.user;
    final draft = await DeviceFormSheet.show(context);
    if (draft == null || user == null) return;
    await _guard(() async {
      final device = await repository.create(
        ownerEmail: user.email,
        name: draft.name,
        type: draft.type,
        zone: draft.zone,
      );
      applyDevices([...data!.devices, device]);
      return 'Пристрій «${device.name}» додано';
    });
  }

  Future<void> editDevice(Device device) async {
    final draft = await DeviceFormSheet.show(context, initial: device);
    if (draft == null) return;
    await _guard(() async {
      await _save(
        device.copyWith(name: draft.name, type: draft.type, zone: draft.zone),
      );
      return 'Зміни збережено';
    });
  }

  Future<void> toggleDevice(Device device, bool on) => _guard(() async {
    await _save(device.copyWith(isOn: on));
    return null;
  });

  Future<void> deleteDevice(Device device) async {
    final ok = await context.confirm(
      title: 'Видалити пристрій?',
      message: '«${device.name}» буде видалено без можливості відновлення.',
      action: 'Видалити',
    );
    if (!ok) return;
    await _guard(() async {
      await repository.delete(device.id);
      applyDevices(data!.devices.where((d) => d.id != device.id).toList());
      return 'Пристрій видалено';
    });
  }

  Future<void> _save(Device updated) async {
    final saved = await repository.update(updated);
    applyDevices([
      for (final d in data!.devices)
        if (d.id == saved.id) saved else d,
    ]);
  }

  /// Виконує дію; рядок-результат — текст успіху, виняток — помилка.
  Future<void> _guard(Future<String?> Function() action) async {
    try {
      final message = await action();
      if (mounted && message != null) context.showSuccess(message);
    } on AppException catch (e) {
      if (mounted) context.showError(e.message);
    }
  }
}
