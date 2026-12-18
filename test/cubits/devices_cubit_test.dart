import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/features/dashboard/cubit/devices_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/devices_state.dart';
import 'package:greenhub/features/session/session_cubit.dart';

import '../fakes/fake_repositories.dart';

class _UnauthorizedDevices extends FakeDeviceRepository {
  @override
  Future<List<Device>> fetchAll(String ownerEmail) async =>
      throw const ServerException('Сесія недійсна', statusCode: 401);
}

void main() {
  late FakeAuthRepository auth;
  late FakeDeviceRepository repo;
  late FakeNetworkMonitor network;
  late SessionCubit session;
  const draft = (name: 'Помпа', type: DeviceType.pump, zone: 'Грядка 1');

  setUp(() async {
    auth = FakeAuthRepository(signedIn: demoUser);
    repo = FakeDeviceRepository();
    network = FakeNetworkMonitor();
    session = SessionCubit(auth);
    await session.restore();
  });

  blocTest<DevicesCubit, DevicesState>(
    'load: loading → success з даними',
    build: () => DevicesCubit(repo, network, session),
    setUp: () => repo.create(
      ownerEmail: demoUser.email,
      name: 'Вентилятор',
      type: DeviceType.fan,
      zone: 'А',
    ),
    act: (c) => c.load(),
    expect: () => [
      const DevicesState(),
      isA<DevicesState>()
          .having((s) => s.status, 'status', DevicesStatus.success)
          .having((s) => s.devices.single.name, 'name', 'Вентилятор')
          .having((s) => s.offline, 'offline', isFalse),
    ],
  );

  blocTest<DevicesCubit, DevicesState>(
    'офлайн: дані позначено як кеш',
    build: () => DevicesCubit(repo, network, session),
    setUp: () => network.online = false,
    act: (c) => c.load(),
    verify: (c) => expect(c.state.offline, isTrue),
  );

  blocTest<DevicesCubit, DevicesState>(
    'add → toggle → delete з повідомленнями',
    build: () => DevicesCubit(repo, network, session),
    act: (c) async {
      await c.load();
      await c.add(draft);
      await c.toggle(c.state.devices.single, true);
      expect(c.state.activeCount, 1);
      await c.delete(c.state.devices.single);
    },
    verify: (c) {
      expect(c.state.devices, isEmpty);
      expect(c.state.notice?.message, 'Пристрій видалено');
    },
  );

  blocTest<DevicesCubit, DevicesState>(
    'стан незмінний: список не можна змінити ззовні',
    build: () => DevicesCubit(repo, network, session),
    act: (c) async {
      await c.load();
      await c.add(draft);
    },
    verify: (c) => expect(
      () => c.state.devices.add(c.state.devices.first),
      throwsUnsupportedError,
    ),
  );

  test('401 від сервера → сесію завершено', () async {
    final cubit = DevicesCubit(_UnauthorizedDevices(), network, session);
    await cubit.load();
    expect(session.state.isAuthenticated, isFalse);
    expect(session.state.notice?.message, contains('Сесія закінчилась'));
  });
}
