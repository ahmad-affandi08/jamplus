import 'package:sqflite/sqflite.dart';

import '../database_constants.dart';
import 'migration.dart';

class MigrationV1 extends Migration {
  const MigrationV1();

  @override
  int get version => 1;

  @override
  Future<void> up(Database db) async {
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableRatePolicies} (
        ${DatabaseConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.columnName} TEXT NOT NULL,
        ${DatabaseConstants.columnNormalRate} INTEGER NOT NULL,
        ${DatabaseConstants.columnHighRate} INTEGER NOT NULL,
        ${DatabaseConstants.columnWeekdayMorningStart} INTEGER NOT NULL,
        ${DatabaseConstants.columnWeekdayMorningEnd} INTEGER NOT NULL,
        ${DatabaseConstants.columnWeekdayEveningStart} INTEGER NOT NULL,
        ${DatabaseConstants.columnSaturdayStart} INTEGER NOT NULL,
        ${DatabaseConstants.columnHighRateStart} INTEGER NOT NULL,
        ${DatabaseConstants.columnRoundingMode} TEXT NOT NULL,
        ${DatabaseConstants.columnEffectiveFrom} INTEGER NOT NULL,
        ${DatabaseConstants.columnIsActive} INTEGER NOT NULL,
        ${DatabaseConstants.columnCreatedAt} INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableOvertimeEntries} (
        ${DatabaseConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.columnStartAt} INTEGER NOT NULL,
        ${DatabaseConstants.columnEndAt} INTEGER NOT NULL,
        ${DatabaseConstants.columnTimezoneId} TEXT NOT NULL,
        ${DatabaseConstants.columnDescription} TEXT NOT NULL,
        ${DatabaseConstants.columnNotes} TEXT,
        ${DatabaseConstants.columnActualMinutes} INTEGER NOT NULL,
        ${DatabaseConstants.columnPaidMinutes} INTEGER NOT NULL,
        ${DatabaseConstants.columnUnpaidMinutes} INTEGER NOT NULL,
        ${DatabaseConstants.columnTotalAmount} INTEGER NOT NULL,
        ${DatabaseConstants.columnPolicyId} INTEGER NOT NULL,
        ${DatabaseConstants.columnCreatedAt} INTEGER NOT NULL,
        ${DatabaseConstants.columnUpdatedAt} INTEGER NOT NULL,
        FOREIGN KEY (${DatabaseConstants.columnPolicyId})
          REFERENCES ${DatabaseConstants.tableRatePolicies} (${DatabaseConstants.columnId})
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableOvertimeSegments} (
        ${DatabaseConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.columnEntryId} INTEGER NOT NULL,
        ${DatabaseConstants.columnSegmentStartAt} INTEGER NOT NULL,
        ${DatabaseConstants.columnSegmentEndAt} INTEGER NOT NULL,
        ${DatabaseConstants.columnMinutes} INTEGER NOT NULL,
        ${DatabaseConstants.columnHourlyRate} INTEGER NOT NULL,
        ${DatabaseConstants.columnAmountNumerator} INTEGER NOT NULL,
        ${DatabaseConstants.columnReason} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.columnEntryId})
          REFERENCES ${DatabaseConstants.tableOvertimeEntries} (${DatabaseConstants.columnId})
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_overtime_entries_start_at
        ON ${DatabaseConstants.tableOvertimeEntries} (${DatabaseConstants.columnStartAt})
    ''');

    await db.execute('''
      CREATE INDEX idx_overtime_segments_entry_id
        ON ${DatabaseConstants.tableOvertimeSegments} (${DatabaseConstants.columnEntryId})
    ''');

    final int nowMillis = DateTime.now().millisecondsSinceEpoch;
    await db.insert(DatabaseConstants.tableRatePolicies, {
      DatabaseConstants.columnName: 'Kebijakan bawaan',
      DatabaseConstants.columnNormalRate: 20000,
      DatabaseConstants.columnHighRate: 25000,
      DatabaseConstants.columnWeekdayMorningStart: 360,
      DatabaseConstants.columnWeekdayMorningEnd: 480,
      DatabaseConstants.columnWeekdayEveningStart: 1050,
      DatabaseConstants.columnSaturdayStart: 840,
      DatabaseConstants.columnHighRateStart: 1380,
      DatabaseConstants.columnRoundingMode: 'nearest_rupiah',
      DatabaseConstants.columnEffectiveFrom: 0,
      DatabaseConstants.columnIsActive: 1,
      DatabaseConstants.columnCreatedAt: nowMillis,
    });
  }
}
