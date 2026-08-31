import 'package:timezone/timezone.dart' as tz;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/time/app_clock.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/overtime_entry.dart';
import '../../domain/repositories/overtime_repository.dart';
import '../data_sources/overtime_local_data_source.dart';
import '../mappers/overtime_mapper.dart';
import '../models/overtime_row.dart';

class SqliteOvertimeRepository implements OvertimeRepository {
  const SqliteOvertimeRepository({
    required OvertimeLocalDataSource dataSource,
    required AppClock clock,
    OvertimeMapper mapper = const OvertimeMapper(),
  }) : _dataSource = dataSource,
       _clock = clock,
       _mapper = mapper;

  final OvertimeLocalDataSource _dataSource;
  final AppClock _clock;
  final OvertimeMapper _mapper;

  @override
  Future<List<OvertimeEntry>> getEntriesInRange({
    required tz.TZDateTime startInclusive,
    required tz.TZDateTime endExclusive,
    String? searchQuery,
    bool includeSegments = false,
  }) async {
    try {
      final List<OvertimeEntryRow> rows = await _dataSource.queryEntriesInRange(
        startInclusive: JakartaTime.toEpochMillisUtc(startInclusive),
        endExclusive: JakartaTime.toEpochMillisUtc(endExclusive),
        searchQuery: searchQuery,
      );
      if (!includeSegments) {
        return rows.map((OvertimeEntryRow row) {
          return _mapper.rowToEntry(row, const []);
        }).toList();
      }
      final List<OvertimeEntry> entries = [];
      for (final OvertimeEntryRow row in rows) {
        final List<OvertimeSegmentRow> segmentRows = await _dataSource
            .querySegmentsForEntry(row.id!);
        entries.add(_mapper.rowToEntry(row, segmentRows));
      }
      return entries;
    } catch (error) {
      throw DatabaseException('Riwayat belum dapat dibuka.', cause: error);
    }
  }

  @override
  Future<List<OvertimeEntry>> getRecent({int limit = 5}) async {
    try {
      final List<OvertimeEntryRow> rows = await _dataSource.queryRecent(
        limit: limit,
      );
      return rows.map((OvertimeEntryRow row) {
        return _mapper.rowToEntry(row, const []);
      }).toList();
    } catch (error) {
      throw DatabaseException(
        'Catatan terbaru belum dapat dimuat.',
        cause: error,
      );
    }
  }

  @override
  Future<OvertimeEntry?> getById(int id) async {
    try {
      final OvertimeEntryRow? row = await _dataSource.queryById(id);
      if (row == null) {
        return null;
      }
      final List<OvertimeSegmentRow> segmentRows = await _dataSource
          .querySegmentsForEntry(id);
      return _mapper.rowToEntry(row, segmentRows);
    } catch (error) {
      throw DatabaseException(
        'Detail lembur belum dapat dibuka.',
        cause: error,
      );
    }
  }

  @override
  Future<int> save(OvertimeEntry entry) async {
    try {
      final int nowMillis = JakartaTime.toEpochMillisUtc(_clock.now());
      final bool isNew = entry.id == null;
      final int createdAtMillis = isNew || entry.createdAt == null
          ? nowMillis
          : JakartaTime.toEpochMillisUtc(entry.createdAt!);

      final OvertimeEntryRow entryRow = _mapper.entryToRow(
        entry,
        createdAtMillis: createdAtMillis,
        updatedAtMillis: nowMillis,
      );
      final List<OvertimeSegmentRow> segmentRows = _mapper.segmentsToRows(
        entry.segments,
      );

      if (isNew) {
        return await _dataSource.insertEntryWithSegments(entryRow, segmentRows);
      }
      await _dataSource.updateEntryWithSegments(entryRow, segmentRows);
      return entry.id!;
    } catch (error) {
      throw DatabaseException(
        'Catatan belum berhasil disimpan. Data yang kamu isi masih ada, '
        'silakan coba lagi.',
        cause: error,
      );
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _dataSource.deleteEntry(id);
    } catch (error) {
      throw DatabaseException('Catatan belum berhasil dihapus.', cause: error);
    }
  }

  @override
  Future<List<OvertimeEntry>> findOverlapping({
    required tz.TZDateTime startAt,
    required tz.TZDateTime endAt,
    int? excludeId,
  }) async {
    try {
      final List<OvertimeEntryRow> rows = await _dataSource.queryOverlapping(
        startAt: JakartaTime.toEpochMillisUtc(startAt),
        endAt: JakartaTime.toEpochMillisUtc(endAt),
        excludeId: excludeId,
      );
      return rows.map((OvertimeEntryRow row) {
        return _mapper.rowToEntry(row, const []);
      }).toList();
    } catch (error) {
      throw DatabaseException(
        'Pemeriksaan waktu tumpang tindih gagal.',
        cause: error,
      );
    }
  }

  @override
  Future<Map<int, int>> getPaidMinutesByRate({
    required tz.TZDateTime startInclusive,
    required tz.TZDateTime endExclusive,
  }) async {
    try {
      final List<Map<String, Object?>> rows = await _dataSource
          .queryPaidMinutesByRate(
            startInclusive: JakartaTime.toEpochMillisUtc(startInclusive),
            endExclusive: JakartaTime.toEpochMillisUtc(endExclusive),
          );
      return {
        for (final Map<String, Object?> row in rows)
          row['hourlyRate']! as int: row['totalMinutes']! as int,
      };
    } catch (error) {
      throw DatabaseException('Rekap belum berhasil dibuat.', cause: error);
    }
  }
}
