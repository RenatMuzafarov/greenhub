import 'package:greenhub/data/local/device_database.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/repositories/device_repository.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

/// Реалізація [IDeviceRepository] на реляційній базі SQLite.
class SqfliteDeviceRepository implements IDeviceRepository {
  const SqfliteDeviceRepository(this._db, {this._uuid = const Uuid()});

  final Database _db;
  final Uuid _uuid;

  static const _t = DeviceDatabase.table;

  @override
  Future<List<Device>> fetchAll(String ownerEmail) async {
    final rows = await _db.query(
      _t,
      where: 'owner_email = ?',
      whereArgs: [ownerEmail],
      orderBy: 'created_at',
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<Device> create({
    required String ownerEmail,
    required String name,
    required DeviceType type,
    required String zone,
  }) async {
    final device = Device(
      id: _uuid.v4(),
      ownerEmail: ownerEmail,
      name: name.trim(),
      type: type,
      zone: zone.trim(),
    );
    await _db.insert(_t, {
      ..._toRow(device),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return device;
  }

  @override
  Future<Device> update(Device device) async {
    await _db.update(
      _t,
      _toRow(device),
      where: 'id = ?',
      whereArgs: [device.id],
    );
    return device;
  }

  @override
  Future<void> delete(String id) async {
    await _db.delete(_t, where: 'id = ?', whereArgs: [id]);
  }

  static Map<String, Object?> _toRow(Device d) => {
    'id': d.id,
    'owner_email': d.ownerEmail,
    'name': d.name,
    'type': d.type.name,
    'zone': d.zone,
    'is_on': d.isOn ? 1 : 0,
  };

  static Device _fromRow(Map<String, Object?> row) => Device(
    id: row['id']! as String,
    ownerEmail: row['owner_email']! as String,
    name: row['name']! as String,
    type: DeviceType.values.byName(row['type']! as String),
    zone: row['zone']! as String,
    isOn: row['is_on'] == 1,
  );
}
