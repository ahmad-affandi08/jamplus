import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_constants.dart';

class RatePolicyLocalDataSource {
  const RatePolicyLocalDataSource(this._database);

  final Database _database;

  Future<Map<String, Object?>?> queryActivePolicy() async {
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableRatePolicies,
      where: '${DatabaseConstants.columnIsActive} = ?',
      whereArgs: [1],
      orderBy: '${DatabaseConstants.columnEffectiveFrom} DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> queryById(int id) async {
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableRatePolicies,
      where: '${DatabaseConstants.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> insertAsActiveVersion(Map<String, Object?> values) async {
    return _database.transaction<int>((Transaction txn) async {
      await txn.update(
        DatabaseConstants.tableRatePolicies,
        {DatabaseConstants.columnIsActive: 0},
        where: '${DatabaseConstants.columnIsActive} = ?',
        whereArgs: [1],
      );
      return txn.insert(DatabaseConstants.tableRatePolicies, values);
    });
  }
}
