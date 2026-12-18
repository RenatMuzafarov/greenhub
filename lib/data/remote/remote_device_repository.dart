import 'package:greenhub/data/remote/api_client.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';

/// [IDeviceRepository] через REST `/devices`. Власника визначає сервер
/// з JWT, тому `ownerEmail` у запитах не передається.
class RemoteDeviceRepository implements IDeviceRepository {
  const RemoteDeviceRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Device>> fetchAll(String ownerEmail) async {
    final list = await _api.send((d) => d.get<List<dynamic>>('/devices'));
    return list
        .cast<Map<String, dynamic>>()
        .map(Device.fromJson)
        .toList(growable: false);
  }

  @override
  Future<Device> create({
    required String ownerEmail,
    required String name,
    required DeviceType type,
    required String zone,
  }) async {
    final json = await _api.send(
      (d) => d.post<Map<String, dynamic>>(
        '/devices',
        data: {'name': name.trim(), 'type': type.name, 'zone': zone.trim()},
      ),
    );
    return Device.fromJson(json);
  }

  @override
  Future<Device> update(Device device) async {
    final json = await _api.send(
      (d) => d.put<Map<String, dynamic>>(
        '/devices/${device.id}',
        data: device.toJson(),
      ),
    );
    return Device.fromJson(json);
  }

  @override
  Future<void> delete(String id) =>
      _api.send((d) => d.delete<void>('/devices/$id'));
}
