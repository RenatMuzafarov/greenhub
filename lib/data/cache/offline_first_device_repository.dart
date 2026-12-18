import 'package:greenhub/data/local/sqflite_device_repository.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';

/// Offline-first: спершу сервер, при успіху — оновлення кешу SQLite;
/// без мережі — дані з кешу.
///
/// Зміни без мережі не приймаються (кеш лише для читання), щоб не
/// створювати конфліктів між пристроєм і сервером.
class OfflineFirstDeviceRepository implements IDeviceRepository {
  const OfflineFirstDeviceRepository({
    required this._remote,
    required this._cache,
  });

  final IDeviceRepository _remote;
  final SqfliteDeviceRepository _cache;

  @override
  Future<List<Device>> fetchAll(String ownerEmail) async {
    try {
      final fresh = await _remote.fetchAll(ownerEmail);
      await _cache.replaceAll(ownerEmail, fresh);
      return fresh;
    } on NetworkException {
      return _cache.fetchAll(ownerEmail);
    }
  }

  @override
  Future<Device> create({
    required String ownerEmail,
    required String name,
    required DeviceType type,
    required String zone,
  }) async {
    final device = await _remote.create(
      ownerEmail: ownerEmail,
      name: name,
      type: type,
      zone: zone,
    );
    await _cache.upsert(device);
    return device;
  }

  @override
  Future<Device> update(Device device) async {
    final saved = await _remote.update(device);
    await _cache.upsert(saved);
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    await _remote.delete(id);
    await _cache.delete(id);
  }
}
