import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late SqfliteDeviceRepository repo;

  setUp(() async {
    sqfliteFfiInit();
    final db = await DeviceDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      name: inMemoryDatabasePath,
    );
    repo = SqfliteDeviceRepository(db);
  });

  test('CRUD: створення, читання, оновлення, видалення', () async {
    final fan = await repo.create(
      ownerEmail: 'a@b.com',
      name: 'Вентилятор',
      type: DeviceType.fan,
      zone: 'Зона А',
    );
    await repo.create(
      ownerEmail: 'other@b.com',
      name: 'Чужий насос',
      type: DeviceType.pump,
      zone: 'Б',
    );
    expect(await repo.fetchAll('a@b.com'), hasLength(1));

    await repo.update(fan.copyWith(isOn: true, name: 'Вентилятор №2'));
    final updated = (await repo.fetchAll('a@b.com')).single;
    expect(updated.isOn, isTrue);
    expect(updated.name, 'Вентилятор №2');

    await repo.delete(fan.id);
    expect(await repo.fetchAll('a@b.com'), isEmpty);
  });
}
