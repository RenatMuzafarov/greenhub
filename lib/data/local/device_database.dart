import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Відкриття та міграції локальної бази SQLite.
abstract final class DeviceDatabase {
  static const table = 'devices';
  static const _version = 1;

  static Future<Database> open({
    DatabaseFactory? factory,
    String name = 'greenhub.db',
  }) async {
    final db = factory ?? databaseFactory;
    final path = name == inMemoryDatabasePath
        ? name
        : p.join(await db.getDatabasesPath(), name);
    return db.openDatabase(
      path,
      options: OpenDatabaseOptions(version: _version, onCreate: _create),
    );
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id TEXT PRIMARY KEY,
        owner_email TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        zone TEXT NOT NULL,
        is_on INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_devices_owner ON $table (owner_email)');
  }
}
