import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/data/local/local_auth_repository.dart';
import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/data/mock/mock_sensor_repository.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Точка збирання залежностей (composition root).
///
/// Лише тут відомо, які саме реалізації стоять за інтерфейсами. Щоб
/// перейти з локального сховища на REST API, достатньо змінити цей файл.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.devices,
    required this.sensors,
  });

  final IAuthRepository auth;
  final IDeviceRepository devices;
  final ISensorRepository sensors;

  static Future<AppDependencies> create() async {
    final db = await DeviceDatabase.open();
    return AppDependencies(
      auth: LocalAuthRepository(SharedPreferencesAsync()),
      devices: SqfliteDeviceRepository(db),
      sensors: const MockSensorRepository(),
    );
  }
}
