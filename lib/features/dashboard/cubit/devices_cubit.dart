import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/dashboard/cubit/device_form_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/devices_state.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/notice.dart';

/// Завантаження і CRUD пристроїв. Віджети викликають лише методи кубіта.
class DevicesCubit extends Cubit<DevicesState> {
  DevicesCubit(this._repo, this._network, this._session)
    : super(const DevicesState());

  final IDeviceRepository _repo;
  final INetworkMonitor _network;
  final SessionCubit _session;

  String get _owner => _session.state.user!.email;

  Future<void> load() async {
    emit(state.copyWith(status: DevicesStatus.loading));
    final online = await _network.isOnline();
    try {
      final devices = await _repo.fetchAll(_owner);
      emit(
        state.copyWith(
          status: DevicesStatus.success,
          devices: devices,
          offline: !online,
        ),
      );
    } on AppException catch (e) {
      if (await _sessionExpired(e)) return;
      emit(state.copyWith(status: DevicesStatus.failure, error: e.message));
    }
  }

  Future<void> add(DeviceDraft d) => _run(() async {
    final device = await _repo.create(
      ownerEmail: _owner,
      name: d.name,
      type: d.type,
      zone: d.zone,
    );
    return ([...state.devices, device], 'Пристрій «${device.name}» додано');
  });

  Future<void> edit(Device device, DeviceDraft d) => _save(
    device.copyWith(name: d.name, type: d.type, zone: d.zone),
    'Зміни збережено',
  );

  Future<void> toggle(Device device, bool on) =>
      _save(device.copyWith(isOn: on), null);

  Future<void> delete(Device device) => _run(() async {
    await _repo.delete(device.id);
    return (
      state.devices.where((d) => d.id != device.id).toList(),
      'Пристрій видалено',
    );
  });

  Future<void> _save(Device updated, String? message) => _run(() async {
    final saved = await _repo.update(updated);
    return (
      [
        for (final d in state.devices)
          if (d.id == saved.id) saved else d,
      ],
      message,
    );
  });

  /// Виконує зміну; при помилці список лишається як був + повідомлення.
  Future<void> _run(Future<(List<Device>, String?)> Function() action) async {
    try {
      final (devices, message) = await action();
      emit(
        state.copyWith(
          devices: devices,
          notice: message == null ? null : Notice(message),
        ),
      );
    } on AppException catch (e) {
      if (await _sessionExpired(e)) return;
      emit(state.copyWith(notice: Notice.error(e.message)));
    }
  }

  Future<bool> _sessionExpired(AppException e) async {
    if (e is! ServerException || !e.isUnauthorized) return false;
    await _session.expired();
    return true;
  }
}
