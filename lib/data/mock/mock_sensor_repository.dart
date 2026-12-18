import 'dart:async';

import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';

/// Керований вручну репозиторій для тестів і демо без брокера.
class MockSensorRepository implements ISensorRepository {
  final _readings = StreamController<SensorReading>.broadcast();
  final _state = StreamController<SensorConnection>.broadcast();
  final Map<SensorKind, SensorReading> _latest = {};
  SensorConnection _current = SensorConnection.disconnected;

  /// Імітує надходження повідомлення від брокера.
  void emit(SensorKind kind, double value) {
    final reading = SensorReading(
      kind: kind,
      value: value,
      timestamp: DateTime.now(),
    );
    _latest[kind] = reading;
    _readings.add(reading);
  }

  @override
  Stream<SensorReading> watch() => _readings.stream;

  @override
  Stream<SensorConnection> get connection => _state.stream;

  @override
  SensorConnection get currentConnection => _current;

  @override
  Map<SensorKind, SensorReading> get latest => Map.unmodifiable(_latest);

  @override
  Future<void> connect() async {
    _current = SensorConnection.connected;
    _state.add(_current);
  }

  @override
  Future<void> disconnect() async {
    _current = SensorConnection.disconnected;
    _state.add(_current);
  }
}
