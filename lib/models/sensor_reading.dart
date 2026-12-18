import 'package:material_ui/material_ui.dart';

/// Показник одного датчика теплиці (незмінний об'єкт).
class SensorReading {
  const SensorReading({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    this.hint = '',
  });

  final String title;
  final double value;
  final String unit;
  final IconData icon;
  final Color color;

  /// Короткий коментар під значенням (норма / увага).
  final String hint;

  String get formatted => '${value.toStringAsFixed(1)} $unit';
}
