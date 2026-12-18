import 'package:greenhub/domain/models/sensor_reading.dart';

/// Джерело показників датчиків теплиці.
abstract interface class ISensorRepository {
  Future<List<SensorReading>> latest();
}
