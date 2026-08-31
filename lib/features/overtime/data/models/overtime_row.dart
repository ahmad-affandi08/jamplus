import '../../../../core/database/database_constants.dart';

class OvertimeEntryRow {
  const OvertimeEntryRow({
    this.id,
    required this.startAt,
    required this.endAt,
    required this.timezoneId,
    required this.description,
    this.notes,
    required this.actualMinutes,
    required this.paidMinutes,
    required this.unpaidMinutes,
    required this.totalAmount,
    required this.policyId,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int startAt;
  final int endAt;
  final String timezoneId;
  final String description;
  final String? notes;
  final int actualMinutes;
  final int paidMinutes;
  final int unpaidMinutes;
  final int totalAmount;
  final int policyId;
  final int createdAt;
  final int updatedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) DatabaseConstants.columnId: id,
      DatabaseConstants.columnStartAt: startAt,
      DatabaseConstants.columnEndAt: endAt,
      DatabaseConstants.columnTimezoneId: timezoneId,
      DatabaseConstants.columnDescription: description,
      DatabaseConstants.columnNotes: notes,
      DatabaseConstants.columnActualMinutes: actualMinutes,
      DatabaseConstants.columnPaidMinutes: paidMinutes,
      DatabaseConstants.columnUnpaidMinutes: unpaidMinutes,
      DatabaseConstants.columnTotalAmount: totalAmount,
      DatabaseConstants.columnPolicyId: policyId,
      DatabaseConstants.columnCreatedAt: createdAt,
      DatabaseConstants.columnUpdatedAt: updatedAt,
    };
  }

  factory OvertimeEntryRow.fromMap(Map<String, Object?> map) {
    return OvertimeEntryRow(
      id: map[DatabaseConstants.columnId] as int?,
      startAt: map[DatabaseConstants.columnStartAt]! as int,
      endAt: map[DatabaseConstants.columnEndAt]! as int,
      timezoneId: map[DatabaseConstants.columnTimezoneId]! as String,
      description: map[DatabaseConstants.columnDescription]! as String,
      notes: map[DatabaseConstants.columnNotes] as String?,
      actualMinutes: map[DatabaseConstants.columnActualMinutes]! as int,
      paidMinutes: map[DatabaseConstants.columnPaidMinutes]! as int,
      unpaidMinutes: map[DatabaseConstants.columnUnpaidMinutes]! as int,
      totalAmount: map[DatabaseConstants.columnTotalAmount]! as int,
      policyId: map[DatabaseConstants.columnPolicyId]! as int,
      createdAt: map[DatabaseConstants.columnCreatedAt]! as int,
      updatedAt: map[DatabaseConstants.columnUpdatedAt]! as int,
    );
  }
}

class OvertimeSegmentRow {
  const OvertimeSegmentRow({
    this.id,
    this.entryId,
    required this.segmentStartAt,
    required this.segmentEndAt,
    required this.minutes,
    required this.hourlyRate,
    required this.amountNumerator,
    required this.reason,
  });

  final int? id;
  final int? entryId;
  final int segmentStartAt;
  final int segmentEndAt;
  final int minutes;
  final int hourlyRate;
  final int amountNumerator;
  final String reason;

  Map<String, Object?> toMap({required int entryId}) {
    return {
      DatabaseConstants.columnEntryId: entryId,
      DatabaseConstants.columnSegmentStartAt: segmentStartAt,
      DatabaseConstants.columnSegmentEndAt: segmentEndAt,
      DatabaseConstants.columnMinutes: minutes,
      DatabaseConstants.columnHourlyRate: hourlyRate,
      DatabaseConstants.columnAmountNumerator: amountNumerator,
      DatabaseConstants.columnReason: reason,
    };
  }

  factory OvertimeSegmentRow.fromMap(Map<String, Object?> map) {
    return OvertimeSegmentRow(
      id: map[DatabaseConstants.columnId] as int?,
      entryId: map[DatabaseConstants.columnEntryId] as int?,
      segmentStartAt: map[DatabaseConstants.columnSegmentStartAt]! as int,
      segmentEndAt: map[DatabaseConstants.columnSegmentEndAt]! as int,
      minutes: map[DatabaseConstants.columnMinutes]! as int,
      hourlyRate: map[DatabaseConstants.columnHourlyRate]! as int,
      amountNumerator: map[DatabaseConstants.columnAmountNumerator]! as int,
      reason: map[DatabaseConstants.columnReason]! as String,
    );
  }
}
