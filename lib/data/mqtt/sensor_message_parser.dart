import 'dart:convert';

import 'package:greenhub/domain/models/sensor_reading.dart';

/// Розбір MQTT-повідомлень датчиків (чиста функція, легко тестувати).
///
/// Топік: `<prefix>/sensor/<kind>`, де kind — `temperature`,
/// `air_humidity`, `soil_moisture` або `light`.
/// Payload: число (`24.6`) або JSON (`{"value": 24.6}`).
abstract final class SensorMessageParser {
  static const _kinds = {
    'temperature': SensorKind.temperature,
    'air_humidity': SensorKind.airHumidity,
    'soil_moisture': SensorKind.soilMoisture,
    'light': SensorKind.light,
  };

  /// Повертає вимір або `null`, якщо топік/дані некоректні.
  static SensorReading? parse(String topic, String payload, [DateTime? now]) {
    final kind = _kinds[topic.split('/').last];
    if (kind == null) return null;
    final value = _value(payload.trim());
    if (value == null || value.isNaN || value.isInfinite) return null;
    return SensorReading(
      kind: kind,
      value: value,
      timestamp: now ?? DateTime.now(),
    );
  }

  static double? _value(String payload) {
    final plain = double.tryParse(payload);
    if (plain != null) return plain;
    try {
      final json = jsonDecode(payload);
      if (json is Map && json['value'] is num) {
        return (json['value'] as num).toDouble();
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
