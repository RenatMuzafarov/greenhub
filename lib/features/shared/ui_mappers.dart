import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Візуальне представлення доменних типів (живе лише в UI-шарі).
extension DeviceTypeUi on DeviceType {
  String get label => switch (this) {
    DeviceType.fan => 'Вентилятор',
    DeviceType.pump => 'Насос поливу',
    DeviceType.lamp => 'Фітолампа',
    DeviceType.heater => 'Обігрівач',
  };

  IconData get icon => switch (this) {
    DeviceType.fan => Icons.air,
    DeviceType.pump => Icons.water,
    DeviceType.lamp => Icons.lightbulb_outline,
    DeviceType.heater => Icons.local_fire_department_outlined,
  };
}

extension SensorKindUi on SensorKind {
  String get title => switch (this) {
    SensorKind.temperature => 'Температура',
    SensorKind.airHumidity => 'Вологість повітря',
    SensorKind.soilMoisture => 'Вологість ґрунту',
    SensorKind.light => 'Освітленість',
  };

  IconData get icon => switch (this) {
    SensorKind.temperature => Icons.thermostat,
    SensorKind.airHumidity => Icons.water_drop_outlined,
    SensorKind.soilMoisture => Icons.grass,
    SensorKind.light => Icons.wb_sunny_outlined,
  };

  Color get color => switch (this) {
    SensorKind.temperature => AppColors.temperature,
    SensorKind.airHumidity => AppColors.humidity,
    SensorKind.soilMoisture => AppColors.soil,
    SensorKind.light => AppColors.light,
  };

  String get norm =>
      'Норма ${min.toStringAsFixed(0)}–'
      '${max.toStringAsFixed(0)} $unit';
}
