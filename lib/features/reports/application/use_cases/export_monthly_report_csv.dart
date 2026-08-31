import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../overtime/domain/entities/overtime_entry.dart';
import '../../../overtime/domain/entities/overtime_segment.dart';
import '../../../overtime/domain/repositories/overtime_repository.dart';
import '../../data/reports_export_data_source.dart';

class ExportMonthlyReportCsv {
  const ExportMonthlyReportCsv({
    required OvertimeRepository repository,
    required ReportsExportDataSource exportDataSource,
  }) : _repository = repository,
       _exportDataSource = exportDataSource;

  final OvertimeRepository _repository;
  final ReportsExportDataSource _exportDataSource;

  static final DateFormat _csvDateFormat = DateFormat('dd/MM/yyyy', 'id_ID');
  static final DateFormat _csvTimeFormat = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _dayNameFormat = DateFormat('EEEE', 'id_ID');
  static final DateFormat _fileNameFormat = DateFormat('yyyy-MM');

  Future<File> call({
    required tz.TZDateTime monthStart,
    required tz.TZDateTime monthEndExclusive,
  }) async {
    final List<OvertimeEntry> entries = await _repository.getEntriesInRange(
      startInclusive: monthStart,
      endExclusive: monthEndExclusive,
      includeSegments: true,
    );

    final String csvContent = _buildCsv(entries);
    final String fileName =
        'rekap-lembur-${_fileNameFormat.format(monthStart)}.csv';
    return _exportDataSource.writeCsv(
      fileName: fileName,
      csvContent: csvContent,
    );
  }

  String _buildCsv(List<OvertimeEntry> entries) {
    final List<List<Object?>> rows = [
      [
        'Tanggal Mulai',
        'Hari',
        'Jam Mulai',
        'Tanggal Selesai',
        'Jam Selesai',
        'Keterangan',
        'Durasi Aktual (menit)',
        'Durasi Dibayar (menit)',
        'Durasi Tidak Dibayar (menit)',
        'Nominal Tarif Rendah (Rp)',
        'Nominal Tarif Tinggi (Rp)',
        'Total (Rp)',
      ],
    ];

    for (final OvertimeEntry entry in entries) {
      rows.add(_entryToRow(entry));
    }

    return Csv().encode(rows);
  }

  List<Object?> _entryToRow(OvertimeEntry entry) {
    final List<int> paidRates =
        entry.segments
            .where((OvertimeSegment segment) => segment.isPaid)
            .map((OvertimeSegment segment) => segment.hourlyRate)
            .toSet()
            .toList()
          ..sort();

    final int lowRate = paidRates.isEmpty ? 0 : paidRates.first;
    final int highRate = paidRates.length > 1 ? paidRates.last : 0;

    int lowAmount = 0;
    int highAmount = 0;
    for (final OvertimeSegment segment in entry.segments) {
      if (!segment.isPaid) {
        continue;
      }
      if (segment.hourlyRate == highRate && highRate != lowRate) {
        highAmount += (segment.amountNumerator / 60).round();
      } else {
        lowAmount += (segment.amountNumerator / 60).round();
      }
    }

    return [
      _csvDateFormat.format(entry.startAt),
      _dayNameFormat.format(entry.startAt),
      _csvTimeFormat.format(entry.startAt),
      _csvDateFormat.format(entry.endAt),
      _csvTimeFormat.format(entry.endAt),
      entry.description,
      entry.summary.actualMinutes,
      entry.summary.paidMinutes,
      entry.summary.unpaidMinutes,
      lowAmount,
      highAmount,
      entry.summary.totalAmount.amountRupiah,
    ];
  }
}
