import 'package:greenhub_backend/src/http_utils.dart';
import 'package:greenhub_backend/src/store.dart';
import 'package:greenhub_backend/src/validation.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// CRUD `/devices`. Кожен користувач бачить і змінює лише свої пристрої.
class DeviceRoutes {
  DeviceRoutes(this._store);

  final Store _store;

  void mount(Router router) {
    router
      ..get('/devices', _list)
      ..post('/devices', _create)
      ..put('/devices/<id>', _update)
      ..delete('/devices/<id>', _delete);
  }

  Response _list(Request request) =>
      jsonOk(_store.devicesOf(userOf(request)).map(_public).toList());

  Future<Response> _create(Request request) async {
    final body = await readJson(request);
    if (body == null) return jsonError(400, 'Очікується JSON');
    final problem = Validation.device(body);
    if (problem != null) return jsonError(422, problem);
    final device = await _store.addDevice({
      'ownerEmail': userOf(request),
      ..._fields(body),
    });
    return jsonOk(_public(device), status: 201);
  }

  Future<Response> _update(Request request, String id) async {
    final device = _store.device(id, userOf(request));
    if (device == null) return jsonError(404, 'Пристрій не знайдено');
    final body = await readJson(request);
    if (body == null) return jsonError(400, 'Очікується JSON');
    final problem = Validation.device(body);
    if (problem != null) return jsonError(422, problem);
    device.addAll(_fields(body));
    await _store.saveDevice(device);
    return jsonOk(_public(device));
  }

  Future<Response> _delete(Request request, String id) async {
    final device = _store.device(id, userOf(request));
    if (device == null) return jsonError(404, 'Пристрій не знайдено');
    await _store.removeDevice(device);
    return Response(204);
  }

  static Map<String, dynamic> _fields(Map<String, dynamic> body) => {
    'name': (body['name'] as String).trim(),
    'type': body['type'],
    'zone': (body['zone'] as String).trim(),
    'isOn': body['isOn'] ?? false,
  };

  static Map<String, dynamic> _public(Map<String, dynamic> d) => {
    'id': d['id'],
    'ownerEmail': d['ownerEmail'],
    'name': d['name'],
    'type': d['type'],
    'zone': d['zone'],
    'isOn': d['isOn'],
  };
}
