import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Просте сховище: дані в пам'яті + збереження в JSON-файл після змін.
///
/// Для лабораторного сервера цього достатньо; заміна на PostgreSQL чи
/// SQLite не змінить API, бо обробники працюють лише через цей клас.
class Store {
  Store._(this._file, this._users, this._devices);

  final File? _file;
  final Map<String, Map<String, dynamic>> _users;
  final List<Map<String, dynamic>> _devices;
  static final _random = Random.secure();

  /// [path] == null — лише в пам'яті (для тестів).
  static Future<Store> open([String? path]) async {
    final file = path == null ? null : File(path);
    if (file == null || !file.existsSync()) {
      return Store._(file, {}, []);
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return Store._(
      file,
      (json['users'] as Map<String, dynamic>).cast(),
      (json['devices'] as List).cast(),
    );
  }

  Map<String, dynamic>? user(String email) => _users[email.toLowerCase()];

  Future<void> putUser(Map<String, dynamic> user) {
    _users[(user['email'] as String).toLowerCase()] = user;
    return _save();
  }

  List<Map<String, dynamic>> devicesOf(String owner) =>
      _devices.where((d) => d['ownerEmail'] == owner).toList();

  Map<String, dynamic>? device(String id, String owner) {
    for (final d in _devices) {
      if (d['id'] == id && d['ownerEmail'] == owner) return d;
    }
    return null;
  }

  Future<Map<String, dynamic>> addDevice(Map<String, dynamic> data) async {
    final device = {
      'id': List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      ...data,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _devices.add(device);
    await _save();
    return device;
  }

  Future<void> saveDevice(Map<String, dynamic> device) => _save();

  Future<void> removeDevice(Map<String, dynamic> device) {
    _devices.remove(device);
    return _save();
  }

  Future<void> _save() async {
    final file = _file;
    if (file == null) return;
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent(
        '  ',
      ).convert({'users': _users, 'devices': _devices}),
    );
  }
}
