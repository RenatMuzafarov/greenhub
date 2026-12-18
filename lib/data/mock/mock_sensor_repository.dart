import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';

/// Тимчасове джерело показників (до підключення MQTT у Лаб. №4).
class MockSensorRepository implements ISensorRepository {
  const MockSensorRepository();

  @override
  Future<List<SensorReading>> latest() async {
    final now = DateTime.now();
    return [
      SensorReading(kind: SensorKind.temperature, value: 24.6, timestamp: now),
      SensorReading(kind: SensorKind.airHumidity, value: 68, timestamp: now),
      SensorReading(kind: SensorKind.soilMoisture, value: 41, timestamp: now),
      SensorReading(kind: SensorKind.light, value: 12.4, timestamp: now),
    ];
  }
}
