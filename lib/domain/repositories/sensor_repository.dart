import 'package:greenhub/domain/models/sensor_reading.dart';

/// Стан підключення до джерела показників (MQTT-брокера).
enum SensorConnection { connecting, connected, disconnected }

/// Джерело показників датчиків теплиці в реальному часі.
abstract interface class ISensorRepository {
  /// Нові виміри по мірі надходження.
  Stream<SensorReading> watch();

  /// Зміни стану підключення.
  Stream<SensorConnection> get connection;

  SensorConnection get currentConnection;

  /// Останні відомі значення для кожного виду датчика.
  Map<SensorKind, SensorReading> get latest;

  Future<void> connect();

  Future<void> disconnect();
}
