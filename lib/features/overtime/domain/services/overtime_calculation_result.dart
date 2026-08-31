import '../entities/overtime_segment.dart';
import '../entities/overtime_summary.dart';

class OvertimeCalculationResult {
  const OvertimeCalculationResult({
    required this.summary,
    required this.segments,
  });

  final OvertimeSummary summary;
  final List<OvertimeSegment> segments;
}
