/// Тип виконавчого пристрою теплиці.
enum DeviceType { fan, pump, lamp, heater }

/// Пристрій теплиці, яким керує користувач (незмінний об'єкт).
class Device {
  const Device({
    required this.id,
    required this.ownerEmail,
    required this.name,
    required this.type,
    required this.zone,
    this.isOn = false,
  });

  final String id;
  final String ownerEmail;
  final String name;
  final DeviceType type;
  final String zone;
  final bool isOn;

  Device copyWith({String? name, DeviceType? type, String? zone, bool? isOn}) {
    return Device(
      id: id,
      ownerEmail: ownerEmail,
      name: name ?? this.name,
      type: type ?? this.type,
      zone: zone ?? this.zone,
      isOn: isOn ?? this.isOn,
    );
  }
}
