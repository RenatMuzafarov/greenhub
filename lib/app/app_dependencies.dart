import 'dart:math';

import 'package:greenhub/app/app_config.dart';
import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/data/local/local_auth_repository.dart';
import 'package:greenhub/data/local/secure_session_storage.dart';
import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/data/mqtt/mqtt_sensor_repository.dart';
import 'package:greenhub/data/network/connectivity_network_monitor.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Точка збирання залежностей (composition root).
///
/// Лише тут відомо, які саме реалізації стоять за інтерфейсами.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.devices,
    required this.sensors,
    required this.network,
  });

  final IAuthRepository auth;
  final IDeviceRepository devices;
  final ISensorRepository sensors;
  final INetworkMonitor network;

  static Future<AppDependencies> create() async {
    final db = await DeviceDatabase.open();
    final clientId = 'greenhub-${Random().nextInt(1 << 32).toRadixString(16)}';
    return AppDependencies(
      auth: LocalAuthRepository(
        SharedPreferencesAsync(),
        const SecureSessionStorage(),
      ),
      devices: SqfliteDeviceRepository(db),
      sensors: MqttSensorRepository(
        host: AppConfig.mqttHost,
        port: AppConfig.mqttPort,
        topic: AppConfig.sensorTopics,
        clientId: clientId,
      ),
      network: ConnectivityNetworkMonitor(),
    );
  }
}
