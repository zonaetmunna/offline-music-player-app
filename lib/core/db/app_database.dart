import 'package:ondule/core/db/migrations.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the local SQLite database and applies [schemaMigrations] in order.
///
/// The factory is injected so tests can pass an in-memory FFI factory.
class AppDatabase {
  const new _();

  static Future<Database> open({
    required DatabaseFactory factory,
    required String path,
    int? version,
  }) {
    final target = version ?? latestSchemaVersion;
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: target,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, newVersion) => _migrate(db, 0, newVersion),
        onUpgrade: _migrate,
      ),
    );
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    final batch = db.batch();
    for (var version = from + 1; version <= to; version++) {
      schemaMigrations[version]?.forEach(batch.execute);
    }
    await batch.commit(noResult: true);
  }
}
