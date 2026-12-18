import 'dart:math';

import 'package:get_it/get_it.dart';
import 'package:greenhub/app/app_config.dart';
import 'package:greenhub/data/cache/offline_first_device_repository.dart';
import 'package:greenhub/data/device/plugin_flashlight.dart';
import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/data/local/local_auth_repository.dart';
import 'package:greenhub/data/local/secure_session_storage.dart';
import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/data/mqtt/mqtt_sensor_repository.dart';
import 'package:greenhub/data/network/connectivity_network_monitor.dart';
import 'package:greenhub/data/remote/api_client.dart';
import 'package:greenhub/data/remote/remote_auth_repository.dart';
import 'package:greenhub/data/remote/remote_device_repository.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/domain/services/flashlight.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/auth/cubit/auth_form_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/devices_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/flashlight_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/sensors_cubit.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/network/network_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service Locator (get_it): єдине місце, де створюються залежності.
final getIt = GetIt.instance;

/// Реальні реалізації — для застосунку та інтеграційних тестів.
Future<void> configureDependencies() async {
  await getIt.reset();
  const session = SecureSessionStorage();
  final prefs = SharedPreferencesAsync();
  final local = SqfliteDeviceRepository(await DeviceDatabase.open());
  final network = ConnectivityNetworkMonitor();
  final api = ApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    session: session,
    network: network,
  );
  const remote = AppConfig.dataSource == 'remote';
  registerServices(
    network: network,
    auth: remote
        ? RemoteAuthRepository(api, session, prefs)
        : LocalAuthRepository(prefs, session),
    devices: remote
        ? OfflineFirstDeviceRepository(
            remote: RemoteDeviceRepository(api),
            cache: local,
          )
        : local,
    sensors: MqttSensorRepository(
      host: AppConfig.mqttHost,
      port: AppConfig.mqttPort,
      topic: AppConfig.sensorTopics,
      clientId: 'greenhub-${Random().nextInt(1 << 32).toRadixString(16)}',
    ),
    flashlight: const PluginFlashlight(),
  );
}

/// Реєструє сервіси (singleton) і кубіти. Тести передають сюди фейки.
void registerServices({
  required INetworkMonitor network,
  required IAuthRepository auth,
  required IDeviceRepository devices,
  required ISensorRepository sensors,
  required IFlashlight flashlight,
}) {
  getIt
    ..registerSingleton<INetworkMonitor>(network)
    ..registerSingleton<IAuthRepository>(auth)
    ..registerSingleton<IDeviceRepository>(devices)
    ..registerSingleton<ISensorRepository>(sensors)
    ..registerSingleton<IFlashlight>(flashlight)
    // Глобальні стани — один екземпляр на весь застосунок.
    ..registerLazySingleton(() => SessionCubit(getIt()))
    ..registerLazySingleton(
      () => NetworkCubit(getIt()),
      dispose: (c) => c.close(),
    )
    // Стани екранів — новий екземпляр щоразу (закривається BlocProvider).
    ..registerFactory(() => LoginCubit(getIt(), getIt(), getIt()))
    ..registerFactory(() => RegistrationCubit(getIt(), getIt(), getIt()))
    ..registerFactory(() => DevicesCubit(getIt(), getIt(), getIt()))
    ..registerFactory(() => SensorsCubit(getIt()))
    ..registerFactory(() => FlashlightCubit(getIt()));
}
