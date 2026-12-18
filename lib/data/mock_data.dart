import 'package:greenhub/models/device.dart';
import 'package:greenhub/models/sensor_reading.dart';
import 'package:greenhub/models/user_profile.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Статичні дані-заглушки: бізнес-логіка з'явиться в наступних лабах.
abstract final class MockData {
  static const user = UserProfile(
    name: 'Олександр Коваль',
    email: 'o.koval@greenhub.dev',
    greenhouse: 'Теплиця «Південна»',
    city: 'Львів',
    memberSince: 'вересень 2026',
  );

  static const sensors = [
    SensorReading(
      title: 'Температура',
      value: 24.6,
      unit: '°C',
      icon: Icons.thermostat,
      color: AppColors.temperature,
      hint: 'Норма 20–26 °C',
    ),
    SensorReading(
      title: 'Вологість повітря',
      value: 68,
      unit: '%',
      icon: Icons.water_drop_outlined,
      color: AppColors.humidity,
      hint: 'Норма 60–75 %',
    ),
    SensorReading(
      title: 'Вологість ґрунту',
      value: 41,
      unit: '%',
      icon: Icons.grass,
      color: AppColors.soil,
      hint: 'Скоро полив',
    ),
    SensorReading(
      title: 'Освітленість',
      value: 12.4,
      unit: 'клк',
      icon: Icons.wb_sunny_outlined,
      color: AppColors.light,
      hint: 'Сонячно',
    ),
  ];

  static const devices = [
    Device(
      id: 'fan-1',
      name: 'Вентилятор №1',
      type: DeviceType.fan,
      zone: 'Зона А',
      isOn: true,
    ),
    Device(
      id: 'pump-1',
      name: 'Крапельний полив',
      type: DeviceType.pump,
      zone: 'Грядки 1–4',
      isOn: false,
    ),
    Device(
      id: 'lamp-1',
      name: 'Фітолампа LED',
      type: DeviceType.lamp,
      zone: 'Розсада',
      isOn: true,
    ),
    Device(
      id: 'heater-1',
      name: 'Інфрачервоний обігрівач',
      type: DeviceType.heater,
      zone: 'Зона Б',
      isOn: false,
    ),
  ];
}
