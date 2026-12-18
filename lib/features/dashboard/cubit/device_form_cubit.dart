import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/validators.dart';

/// Дані, введені у форму пристрою.
typedef DeviceDraft = ({String name, DeviceType type, String zone});

class DeviceFormState extends Equatable {
  const DeviceFormState({
    this.name = '',
    this.type = DeviceType.fan,
    this.zone = '',
    this.submitted = false,
    this.result,
  });

  final String name;
  final DeviceType type;
  final String zone;
  final bool submitted;

  /// Заповнюється після успішної перевірки — форму можна закривати.
  final DeviceDraft? result;

  String? get nameError =>
      _shown(name, Validators.required(name, field: 'Назва'));
  String? get zoneError =>
      _shown(zone, Validators.required(zone, field: 'Зона'));

  String? _shown(String value, String? error) =>
      submitted || value.isNotEmpty ? error : null;

  DeviceFormState copyWith({
    String? name,
    DeviceType? type,
    String? zone,
    bool? submitted,
    DeviceDraft? result,
  }) => DeviceFormState(
    name: name ?? this.name,
    type: type ?? this.type,
    zone: zone ?? this.zone,
    submitted: submitted ?? this.submitted,
    result: result,
  );

  @override
  List<Object?> get props => [name, type, zone, submitted, result];
}

/// Стан форми створення / редагування пристрою.
class DeviceFormCubit extends Cubit<DeviceFormState> {
  DeviceFormCubit([Device? initial])
    : super(
        DeviceFormState(
          name: initial?.name ?? '',
          type: initial?.type ?? DeviceType.fan,
          zone: initial?.zone ?? '',
        ),
      );

  void nameChanged(String v) => emit(state.copyWith(name: v));
  void zoneChanged(String v) => emit(state.copyWith(zone: v));
  void typeChanged(DeviceType? t) => emit(state.copyWith(type: t));

  void submit() {
    final checked = state.copyWith(submitted: true);
    final valid = checked.nameError == null && checked.zoneError == null;
    emit(
      valid
          ? checked.copyWith(
              result: (
                name: state.name.trim(),
                type: state.type,
                zone: state.zone.trim(),
              ),
            )
          : checked,
    );
  }
}
