import 'package:material_ui/material_ui.dart';

/// Тип виконавчого пристрою теплиці.
enum DeviceType {
  fan('Вентилятор', Icons.air),
  pump('Насос поливу', Icons.water),
  lamp('Фітолампа', Icons.lightbulb_outline),
  heater('Обігрівач', Icons.local_fire_department_outlined);

  const DeviceType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Пристрій, яким можна керувати з застосунку.
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.type,
    required this.zone,
    required this.isOn,
  });

  final String id;
  final String name;
  final DeviceType type;
  final String zone;
  final bool isOn;
}
