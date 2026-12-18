import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';

class SensorsState extends Equatable {
  const SensorsState({required this.connection, this.readings = const {}});

  final SensorConnection connection;
  final Map<SensorKind, SensorReading> readings;

  SensorsState copyWith({
    SensorConnection? connection,
    Map<SensorKind, SensorReading>? readings,
  }) => SensorsState(
    connection: connection ?? this.connection,
    readings: readings == null ? this.readings : Map.unmodifiable(readings),
  );

  @override
  String toString() =>
      'SensorsState(${connection.name}, readings: ${readings.length})';

  @override
  List<Object?> get props => [connection, readings];
}

/// Показники MQTT у реальному часі. Обидві підписки скасовуються в
/// [close], тобто коли екран, що створив кубіт, зникає.
class SensorsCubit extends Cubit<SensorsState> {
  SensorsCubit(this._repo)
    : super(
        SensorsState(
          connection: _repo.currentConnection,
          readings: _repo.latest,
        ),
      ) {
    _readings = _repo.watch().listen(
      (r) => emit(state.copyWith(readings: {...state.readings, r.kind: r})),
    );
    _connection = _repo.connection.listen(
      (c) => emit(state.copyWith(connection: c)),
    );
    _repo.connect();
  }

  final ISensorRepository _repo;
  late final StreamSubscription<SensorReading> _readings;
  late final StreamSubscription<SensorConnection> _connection;

  @override
  Future<void> close() async {
    await _readings.cancel();
    await _connection.cancel();
    return super.close();
  }
}
