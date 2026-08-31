import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';
import 'migrations/migration.dart';
import 'migrations/migration_v1.dart';

const List<Migration> appMigrations = [MigrationV1()];

class AppDatabase {
  const AppDatabase(this.database);

  final Database database;

  static Future<AppDatabase> open({
    required String path,
    DatabaseFactory? factory,
  }) async {
    final DatabaseFactory resolvedFactory = factory ?? databaseFactory;
    final Database db = await resolvedFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseConstants.databaseVersion,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          for (final Migration migration in appMigrations) {
            if (migration.version <= version) {
              await migration.up(db);
            }
          }
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          for (final Migration migration in appMigrations) {
            if (migration.version > oldVersion &&
                migration.version <= newVersion) {
              await migration.up(db);
            }
          }
        },
      ),
    );
    return AppDatabase(db);
  }

  Future<void> close() {
    return database.close();
  }
}
