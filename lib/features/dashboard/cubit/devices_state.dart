import 'package:equatable/equatable.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/features/shared/notice.dart';

enum DevicesStatus { loading, success, failure }

/// Незмінний стан списку пристроїв (замість FutureBuilder).
class DevicesState extends Equatable {
  const DevicesState({
    this.status = DevicesStatus.loading,
    this.devices = const [],
    this.error,
    this.offline = false,
    this.notice,
  });

  final DevicesStatus status;
  final List<Device> devices;
  final String? error;

  /// Дані показано з кешу, бо пристрій офлайн.
  final bool offline;
  final Notice? notice;

  int get activeCount => devices.where((d) => d.isOn).length;

  DevicesState copyWith({
    DevicesStatus? status,
    List<Device>? devices,
    String? error,
    bool? offline,
    Notice? notice,
  }) => DevicesState(
    status: status ?? this.status,
    devices: devices == null ? this.devices : List.unmodifiable(devices),
    error: error ?? this.error,
    offline: offline ?? this.offline,
    notice: notice,
  );

  @override
  String toString() =>
      'DevicesState(${status.name}, devices: ${devices.length}, '
      'offline: $offline, notice: ${notice?.message})';

  @override
  List<Object?> get props => [status, devices, error, offline, notice];
}
