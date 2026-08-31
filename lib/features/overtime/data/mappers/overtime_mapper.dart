import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/overtime_entry.dart';
import '../../domain/entities/overtime_segment.dart';
import '../../domain/entities/overtime_summary.dart';
import '../../domain/value_objects/money.dart';
import '../models/overtime_row.dart';

class OvertimeMapper {
  const OvertimeMapper();

  OvertimeEntryRow entryToRow(
    OvertimeEntry entry, {
    required int createdAtMillis,
    required int updatedAtMillis,
  }) {
    return OvertimeEntryRow(
      id: entry.id,
      startAt: JakartaTime.toEpochMillisUtc(entry.startAt),
      endAt: JakartaTime.toEpochMillisUtc(entry.endAt),
      timezoneId: JakartaTime.locationName,
      description: entry.description,
      notes: entry.notes,
      actualMinutes: entry.summary.actualMinutes,
      paidMinutes: entry.summary.paidMinutes,
      unpaidMinutes: entry.summary.unpaidMinutes,
      totalAmount: entry.summary.totalAmount.amountRupiah,
      policyId: entry.policyId,
      createdAt: createdAtMillis,
      updatedAt: updatedAtMillis,
    );
  }

  List<OvertimeSegmentRow> segmentsToRows(List<OvertimeSegment> segments) {
    return segments.map((OvertimeSegment segment) {
      return OvertimeSegmentRow(
        segmentStartAt: JakartaTime.toEpochMillisUtc(segment.startAt),
        segmentEndAt: JakartaTime.toEpochMillisUtc(segment.endAt),
        minutes: segment.minutes,
        hourlyRate: segment.hourlyRate,
        amountNumerator: segment.amountNumerator,
        reason: segment.reason,
      );
    }).toList();
  }

  OvertimeEntry rowToEntry(
    OvertimeEntryRow row,
    List<OvertimeSegmentRow> segmentRows,
  ) {
    return OvertimeEntry(
      id: row.id,
      startAt: JakartaTime.fromEpochMillisUtc(row.startAt),
      endAt: JakartaTime.fromEpochMillisUtc(row.endAt),
      description: row.description,
      notes: row.notes,
      summary: OvertimeSummary(
        actualMinutes: row.actualMinutes,
        paidMinutes: row.paidMinutes,
        unpaidMinutes: row.unpaidMinutes,
        totalAmount: Money(row.totalAmount),
      ),
      segments: segmentRows.map(segmentRowToEntity).toList(),
      policyId: row.policyId,
      createdAt: JakartaTime.fromEpochMillisUtc(row.createdAt),
      updatedAt: JakartaTime.fromEpochMillisUtc(row.updatedAt),
    );
  }

  OvertimeSegment segmentRowToEntity(OvertimeSegmentRow row) {
    return OvertimeSegment(
      startAt: JakartaTime.fromEpochMillisUtc(row.segmentStartAt),
      endAt: JakartaTime.fromEpochMillisUtc(row.segmentEndAt),
      minutes: row.minutes,
      hourlyRate: row.hourlyRate,
      amountNumerator: row.amountNumerator,
      reason: row.reason,
    );
  }
}
