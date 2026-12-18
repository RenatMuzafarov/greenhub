import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/data/mock/mock_sensor_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/services/flashlight.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/domain/services/session_storage.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/network/network_cubit.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// In-memory реалізації контрактів — завдяки абстракціям UI можна тестувати
/// без SQLite та SharedPreferences.
class FakeAuthRepository implements IAuthRepository {
  FakeAuthRepository({this.signedIn});

  final Map<String, (User, String)> _users = {};
  User? signedIn;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_users.containsKey(email)) {
      throw const AuthException('Користувач з таким email уже існує');
    }
    final user = User(name: name, email: email, createdAt: DateTime(2026));
    _users[email] = (user, password);
    return signedIn = user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final record = _users[email];
    if (record == null || record.$2 != password) {
      throw const AuthException('Невірний email або пароль');
    }
    return signedIn = record.$1;
  }

  @override
  Future<User?> currentUser() async => signedIn;

  @override
  Future<User> updateProfile(User user) async => signedIn = user;

  @override
  Future<void> logout() async => signedIn = null;
}

class FakeDeviceRepository implements IDeviceRepository {
  final List<Device> items = [];
  int _id = 0;

  @override
  Future<List<Device>> fetchAll(String ownerEmail) async =>
      items.where((d) => d.ownerEmail == ownerEmail).toList();

  @override
  Future<Device> create({
    required String ownerEmail,
    required String name,
    required DeviceType type,
    required String zone,
  }) async {
    final device = Device(
      id: '${_id++}',
      ownerEmail: ownerEmail,
      name: name,
      type: type,
      zone: zone,
    );
    items.add(device);
    return device;
  }

  @override
  Future<Device> update(Device device) async {
    items[items.indexWhere((d) => d.id == device.id)] = device;
    return device;
  }

  @override
  Future<void> delete(String id) async => items.removeWhere((d) => d.id == id);
}

final demoUser = User(
  name: 'Олександр Коваль',
  email: 'demo@greenhub.dev',
  createdAt: DateTime(2026, 9),
);

class FakeNetworkMonitor implements INetworkMonitor {
  FakeNetworkMonitor({this.online = true});

  bool online;
  final _changes = StreamController<bool>.broadcast();

  void set(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChange => _changes.stream;
}

class InMemorySessionStorage implements ISessionStorage {
  Session? session;

  @override
  Future<Session?> read() async => session;

  @override
  Future<void> write(Session value) async => session = value;

  @override
  Future<void> clear() async => session = null;
}

/// Ліхтарик без заліза: або перемикається, або «недоступний».
class FakeFlashlight implements IFlashlight {
  FakeFlashlight({this.supported = true});

  bool supported;
  bool on = false;

  @override
  Future<bool> toggle() async {
    if (!supported) {
      throw const UnsupportedFeatureException('Немає спалаху');
    }
    return on = !on;
  }
}

/// Фейки, зареєстровані в get_it замість справжніх сервісів.
class Fakes {
  Fakes({User? signedIn, bool online = true, IDeviceRepository? devices})
    : auth = FakeAuthRepository(signedIn: signedIn),
      devices = devices ?? FakeDeviceRepository(),
      sensors = MockSensorRepository(),
      network = FakeNetworkMonitor(online: online),
      flashlight = FakeFlashlight();

  final FakeAuthRepository auth;
  final IDeviceRepository devices;
  final MockSensorRepository sensors;
  final FakeNetworkMonitor network;
  final FakeFlashlight flashlight;
}

/// Скидає get_it, реєструє фейки й кубіти, відновлює сесію.
Future<Fakes> setUpFakes({
  User? signedIn,
  bool online = true,
  IDeviceRepository? devices,
}) async {
  // Без dispose: кубіти попереднього тесту жили в іншій FakeAsync-зоні,
  // і очікування їх закриття тут ніколи б не завершилось.
  await getIt.reset(dispose: false);
  final fakes = Fakes(signedIn: signedIn, online: online, devices: devices);
  registerServices(
    network: fakes.network,
    auth: fakes.auth,
    devices: fakes.devices,
    sensors: fakes.sensors,
    flashlight: fakes.flashlight,
  );
  await getIt<SessionCubit>().restore();
  return fakes;
}

/// Окремий екран з глобальними кубітами (як у GreenHubApp).
Widget withAppBlocs(Widget screen) => MultiBlocProvider(
  providers: [
    BlocProvider.value(value: getIt<SessionCubit>()),
    BlocProvider.value(value: getIt<NetworkCubit>()),
  ],
  child: MaterialApp(theme: AppTheme.light, home: screen),
);
