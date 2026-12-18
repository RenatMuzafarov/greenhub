import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/cache/offline_first_device_repository.dart';
import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/data/remote/api_client.dart';
import 'package:greenhub/data/remote/remote_device_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_http.dart';
import '../fakes/fake_repositories.dart';

void main() {
  late FakeHttpAdapter server;
  late SqfliteDeviceRepository cache;
  late OfflineFirstDeviceRepository repo;
  const owner = 'ira@mail.com';
  final fan = {
    'id': 'd1',
    'ownerEmail': owner,
    'name': 'Вентилятор',
    'type': 'fan',
    'zone': 'А',
    'isOn': true,
  };

  setUp(() async {
    sqfliteFfiInit();
    cache = SqfliteDeviceRepository(
      await DeviceDatabase.open(
        factory: databaseFactoryFfiNoIsolate,
        name: inMemoryDatabasePath,
      ),
    );
    server = FakeHttpAdapter((r) => (200, [fan]));
    final api = ApiClient(
      baseUrl: 'http://test/api',
      session: InMemorySessionStorage(),
      adapter: server,
    );
    repo = OfflineFirstDeviceRepository(
      remote: RemoteDeviceRepository(api),
      cache: cache,
    );
  });

  test('онлайн: дані з сервера потрапляють у кеш', () async {
    final list = await repo.fetchAll(owner);
    expect(list.single.name, 'Вентилятор');
    expect(list.single.type, DeviceType.fan);
    expect((await cache.fetchAll(owner)).single.isOn, isTrue);
  });

  test('офлайн: читання з кешу, зміни заборонені', () async {
    await repo.fetchAll(owner);
    server.handler = (_) => null;
    expect((await repo.fetchAll(owner)).single.id, 'd1');
    expect(
      () => repo.create(
        ownerEmail: owner,
        name: 'Насос',
        type: DeviceType.pump,
        zone: 'Б',
      ),
      throwsA(isA<NetworkException>()),
    );
  });

  test('помилка сервера 500 не маскується кешем', () async {
    server.handler = (_) => (500, {'error': 'Внутрішня помилка сервера'});
    expect(
      () => repo.fetchAll(owner),
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 500)),
    );
  });
}
