import 'package:greenhub/domain/models/device.dart';

/// Контракт CRUD-операцій над пристроями теплиці.
abstract interface class IDeviceRepository {
  Future<List<Device>> fetchAll(String ownerEmail);

  Future<Device> create({
    required String ownerEmail,
    required String name,
    required DeviceType type,
    required String zone,
  });

  Future<Device> update(Device device);

  Future<void> delete(String id);
}
