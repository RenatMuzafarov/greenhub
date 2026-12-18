/// Вид датчика теплиці з одиницею виміру та нормою.
enum SensorKind {
  temperature('°C', 18, 28),
  airHumidity('%', 55, 80),
  soilMoisture('%', 45, 75),
  light('клк', 5, 40);

  const SensorKind(this.unit, this.min, this.max);

  final String unit;
  final double min;
  final double max;
}

/// Один вимір датчика.
class SensorReading {
  const SensorReading({
    required this.kind,
    required this.value,
    required this.timestamp,
  });

  final SensorKind kind;
  final double value;
  final DateTime timestamp;

  bool get isNormal => value >= kind.min && value <= kind.max;

  String get formatted => '${value.toStringAsFixed(1)} ${kind.unit}';
}
