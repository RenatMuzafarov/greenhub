import 'dart:async';

import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/data/mock/mock_sensor_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/session.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/domain/services/session_storage.dart';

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

AppDependencies fakeDependencies({User? signedIn, bool online = true}) =>
    AppDependencies(
      auth: FakeAuthRepository(signedIn: signedIn),
      devices: FakeDeviceRepository(),
      sensors: MockSensorRepository(),
      network: FakeNetworkMonitor(online: online),
    );
