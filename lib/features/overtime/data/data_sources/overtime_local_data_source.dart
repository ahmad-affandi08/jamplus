import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_constants.dart';
import '../models/overtime_row.dart';

class OvertimeLocalDataSource {
  const OvertimeLocalDataSource(this._database);

  final Database _database;

  Future<int> insertEntryWithSegments(
    OvertimeEntryRow entryRow,
    List<OvertimeSegmentRow> segmentRows,
  ) async {
    return _database.transaction<int>((Transaction txn) async {
      final int entryId = await txn.insert(
        DatabaseConstants.tableOvertimeEntries,
        entryRow.toMap(),
      );
      for (final OvertimeSegmentRow segmentRow in segmentRows) {
        await txn.insert(
          DatabaseConstants.tableOvertimeSegments,
          segmentRow.toMap(entryId: entryId),
        );
      }
      return entryId;
    });
  }

  Future<void> updateEntryWithSegments(
    OvertimeEntryRow entryRow,
    List<OvertimeSegmentRow> segmentRows,
  ) async {
    final int entryId = entryRow.id!;
    await _database.transaction<void>((Transaction txn) async {
      await txn.update(
        DatabaseConstants.tableOvertimeEntries,
        entryRow.toMap(),
        where: '${DatabaseConstants.columnId} = ?',
        whereArgs: [entryId],
      );
      await txn.delete(
        DatabaseConstants.tableOvertimeSegments,
        where: '${DatabaseConstants.columnEntryId} = ?',
        whereArgs: [entryId],
      );
      for (final OvertimeSegmentRow segmentRow in segmentRows) {
        await txn.insert(
          DatabaseConstants.tableOvertimeSegments,
          segmentRow.toMap(entryId: entryId),
        );
      }
    });
  }

  Future<void> deleteEntry(int id) async {
    await _database.delete(
      DatabaseConstants.tableOvertimeEntries,
      where: '${DatabaseConstants.columnId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<OvertimeEntryRow>> queryEntriesInRange({
    required int startInclusive,
    required int endExclusive,
    String? searchQuery,
  }) async {
    final List<Object?> whereArgs = [startInclusive, endExclusive];
    String where =
        '${DatabaseConstants.columnStartAt} >= ? AND '
        '${DatabaseConstants.columnStartAt} < ?';
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      where += ' AND ${DatabaseConstants.columnDescription} LIKE ?';
      whereArgs.add('%${searchQuery.trim()}%');
    }
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableOvertimeEntries,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DatabaseConstants.columnStartAt} DESC',
    );
    return rows.map(OvertimeEntryRow.fromMap).toList();
  }

  Future<List<OvertimeEntryRow>> queryRecent({required int limit}) async {
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableOvertimeEntries,
      orderBy: '${DatabaseConstants.columnStartAt} DESC',
      limit: limit,
    );
    return rows.map(OvertimeEntryRow.fromMap).toList();
  }

  Future<OvertimeEntryRow?> queryById(int id) async {
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableOvertimeEntries,
      where: '${DatabaseConstants.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return OvertimeEntryRow.fromMap(rows.first);
  }

  Future<List<OvertimeSegmentRow>> querySegmentsForEntry(int entryId) async {
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableOvertimeSegments,
      where: '${DatabaseConstants.columnEntryId} = ?',
      whereArgs: [entryId],
      orderBy: '${DatabaseConstants.columnSegmentStartAt} ASC',
    );
    return rows.map(OvertimeSegmentRow.fromMap).toList();
  }

  Future<List<Map<String, Object?>>> queryPaidMinutesByRate({
    required int startInclusive,
    required int endExclusive,
  }) async {
    return _database.rawQuery(
      '''
      SELECT s.${DatabaseConstants.columnHourlyRate} AS hourlyRate,
             SUM(s.${DatabaseConstants.columnMinutes}) AS totalMinutes
      FROM ${DatabaseConstants.tableOvertimeSegments} s
      INNER JOIN ${DatabaseConstants.tableOvertimeEntries} e
        ON e.${DatabaseConstants.columnId} = s.${DatabaseConstants.columnEntryId}
      WHERE e.${DatabaseConstants.columnStartAt} >= ?
        AND e.${DatabaseConstants.columnStartAt} < ?
        AND s.${DatabaseConstants.columnHourlyRate} > 0
      GROUP BY s.${DatabaseConstants.columnHourlyRate}
      ''',
      [startInclusive, endExclusive],
    );
  }

  Future<List<OvertimeEntryRow>> queryOverlapping({
    required int startAt,
    required int endAt,
    int? excludeId,
  }) async {
    final List<Object?> whereArgs = [endAt, startAt];
    String where =
        '${DatabaseConstants.columnStartAt} < ? AND '
        '${DatabaseConstants.columnEndAt} > ?';
    if (excludeId != null) {
      where += ' AND ${DatabaseConstants.columnId} != ?';
      whereArgs.add(excludeId);
    }
    final List<Map<String, Object?>> rows = await _database.query(
      DatabaseConstants.tableOvertimeEntries,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DatabaseConstants.columnStartAt} ASC',
    );
    return rows.map(OvertimeEntryRow.fromMap).toList();
  }
}
