import 'package:timezone/timezone.dart' as tz;

import 'overtime_segment.dart';
import 'overtime_summary.dart';

class OvertimeEntry {
  const OvertimeEntry({
    this.id,
    required this.startAt,
    required this.endAt,
    required this.description,
    this.notes,
    required this.summary,
    required this.segments,
    required this.policyId,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final tz.TZDateTime startAt;
  final tz.TZDateTime endAt;
  final String description;
  final String? notes;
  final OvertimeSummary summary;
  final List<OvertimeSegment> segments;
  final int policyId;
  final tz.TZDateTime? createdAt;
  final tz.TZDateTime? updatedAt;

  bool get spansMidnight {
    return endAt.year != startAt.year ||
        endAt.month != startAt.month ||
        endAt.day != startAt.day;
  }

  OvertimeEntry copyWith({
    int? id,
    tz.TZDateTime? startAt,
    tz.TZDateTime? endAt,
    String? description,
    String? notes,
    OvertimeSummary? summary,
    List<OvertimeSegment>? segments,
    int? policyId,
    tz.TZDateTime? createdAt,
    tz.TZDateTime? updatedAt,
  }) {
    return OvertimeEntry(
      id: id ?? this.id,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      summary: summary ?? this.summary,
      segments: segments ?? this.segments,
      policyId: policyId ?? this.policyId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
