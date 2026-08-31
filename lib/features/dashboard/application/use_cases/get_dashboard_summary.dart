import 'package:timezone/timezone.dart' as tz;

import '../../../overtime/domain/entities/overtime_entry.dart';
import '../../../overtime/domain/repositories/overtime_repository.dart';
import '../../../overtime/domain/value_objects/money.dart';
import '../models/dashboard_summary.dart';

class GetDashboardSummary {
  const GetDashboardSummary(this._repository);

  final OvertimeRepository _repository;

  Future<DashboardSummary> call({
    required tz.TZDateTime monthStart,
    required tz.TZDateTime monthEndExclusive,
  }) async {
    final List<OvertimeEntry> monthEntries = await _repository
        .getEntriesInRange(
          startInclusive: monthStart,
          endExclusive: monthEndExclusive,
        );
    final List<OvertimeEntry> recentEntries = await _repository.getRecent(
      limit: 5,
    );

    Money totalAmount = Money.zero;
    int totalPaidMinutes = 0;
    for (final OvertimeEntry entry in monthEntries) {
      totalAmount += entry.summary.totalAmount;
      totalPaidMinutes += entry.summary.paidMinutes;
    }

    return DashboardSummary(
      totalAmount: totalAmount,
      totalPaidMinutes: totalPaidMinutes,
      sessionCount: monthEntries.length,
      recentEntries: recentEntries,
    );
  }
}
