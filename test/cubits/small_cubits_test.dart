import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/mock/mock_sensor_repository.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/features/dashboard/cubit/device_form_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/sensors_cubit.dart';
import 'package:greenhub/features/profile/cubit/name_form_cubit.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/network/network_cubit.dart';

import '../fakes/fake_repositories.dart';

void main() {
  test('SensorsCubit: підключення і нові показники', () async {
    final repo = MockSensorRepository();
    final cubit = SensorsCubit(repo);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.connection, SensorConnection.connected);
    repo.emit(SensorKind.light, 12.5);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.readings[SensorKind.light]?.value, 12.5);
    await cubit.close();
  });

  blocTest<NetworkCubit, bool>(
    'NetworkCubit віддзеркалює монітор мережі',
    build: () => NetworkCubit(FakeNetworkMonitor(online: false)),
    wait: Duration.zero,
    expect: () => [false],
  );

  test('NetworkCubit: офлайн → false', () async {
    final monitor = FakeNetworkMonitor();
    final cubit = NetworkCubit(monitor);
    monitor.set(false);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isFalse);
    await cubit.close();
  });

  test('SessionCubit: rename і logout', () async {
    final session = SessionCubit(FakeAuthRepository(signedIn: demoUser));
    await session.restore();
    await session.rename('Марія Іванова');
    expect(session.state.user?.firstName, 'Марія');
    expect(session.state.notice?.message, "Ім'я оновлено");
    await session.logout();
    expect(session.state.isAuthenticated, isFalse);
  });

  test('DeviceFormCubit: результат лише після валідації', () {
    final cubit = DeviceFormCubit()..submit();
    expect(cubit.state.result, isNull);
    expect(cubit.state.nameError, isNotNull);
    cubit
      ..nameChanged(' Обігрівач ')
      ..zoneChanged('Б')
      ..typeChanged(DeviceType.heater)
      ..submit();
    expect(cubit.state.result, (
      name: 'Обігрівач',
      type: DeviceType.heater,
      zone: 'Б',
    ));
  });

  test("NameFormCubit: ім'я з цифрами не приймається", () {
    final cubit = NameFormCubit('Іван')..changed('Іван3');
    expect(cubit.state.error, isNotNull);
    cubit
      ..changed('Іван Петренко')
      ..submit();
    expect(cubit.state.result, 'Іван Петренко');
  });
}
