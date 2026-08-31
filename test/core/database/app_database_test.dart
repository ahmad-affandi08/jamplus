import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/core/database/app_database.dart';
import 'package:jamplus/core/database/database_constants.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('migration v1 membuat tabel dan seed kebijakan bawaan', () async {
    final AppDatabase appDatabase = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    addTearDown(appDatabase.close);

    final List<Map<String, Object?>> tables = await appDatabase.database.query(
      'sqlite_master',
      where: 'type = ?',
      whereArgs: ['table'],
    );
    final Set<String> tableNames = tables
        .map((Map<String, Object?> row) => row['name'] as String)
        .toSet();

    expect(tableNames, contains(DatabaseConstants.tableOvertimeEntries));
    expect(tableNames, contains(DatabaseConstants.tableOvertimeSegments));
    expect(tableNames, contains(DatabaseConstants.tableRatePolicies));

    final List<Map<String, Object?>> policies = await appDatabase.database
        .query(DatabaseConstants.tableRatePolicies);
    expect(policies, hasLength(1));
    expect(policies.single[DatabaseConstants.columnNormalRate], 20000);
    expect(policies.single[DatabaseConstants.columnHighRate], 25000);
    expect(policies.single[DatabaseConstants.columnIsActive], 1);
  });

  test('foreign key cascade menghapus segmen saat entri dihapus', () async {
    final AppDatabase appDatabase = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    addTearDown(appDatabase.close);
    final Database db = appDatabase.database;

    final int entryId = await db.insert(
      DatabaseConstants.tableOvertimeEntries,
      {
        DatabaseConstants.columnStartAt: 0,
        DatabaseConstants.columnEndAt: 3600000,
        DatabaseConstants.columnTimezoneId: 'Asia/Jakarta',
        DatabaseConstants.columnDescription: 'Uji coba',
        DatabaseConstants.columnActualMinutes: 60,
        DatabaseConstants.columnPaidMinutes: 60,
        DatabaseConstants.columnUnpaidMinutes: 0,
        DatabaseConstants.columnTotalAmount: 20000,
        DatabaseConstants.columnPolicyId: 1,
        DatabaseConstants.columnCreatedAt: 0,
        DatabaseConstants.columnUpdatedAt: 0,
      },
    );

    await db.insert(DatabaseConstants.tableOvertimeSegments, {
      DatabaseConstants.columnEntryId: entryId,
      DatabaseConstants.columnSegmentStartAt: 0,
      DatabaseConstants.columnSegmentEndAt: 3600000,
      DatabaseConstants.columnMinutes: 60,
      DatabaseConstants.columnHourlyRate: 20000,
      DatabaseConstants.columnAmountNumerator: 1200000,
      DatabaseConstants.columnReason: 'Uji coba',
    });

    await db.delete(
      DatabaseConstants.tableOvertimeEntries,
      where: '${DatabaseConstants.columnId} = ?',
      whereArgs: [entryId],
    );

    final List<Map<String, Object?>> remainingSegments = await db.query(
      DatabaseConstants.tableOvertimeSegments,
      where: '${DatabaseConstants.columnEntryId} = ?',
      whereArgs: [entryId],
    );
    expect(remainingSegments, isEmpty);
  });
}
