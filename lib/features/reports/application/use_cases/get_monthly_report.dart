import 'package:timezone/timezone.dart' as tz;

import '../../../overtime/domain/entities/overtime_entry.dart';
import '../../../overtime/domain/repositories/overtime_repository.dart';
import '../../../overtime/domain/value_objects/money.dart';
import '../models/monthly_report.dart';

class GetMonthlyReport {
  const GetMonthlyReport(this._repository);

  final OvertimeRepository _repository;

  Future<MonthlyReport> call({
    required tz.TZDateTime monthStart,
    required tz.TZDateTime monthEndExclusive,
  }) async {
    final List<OvertimeEntry> entries = await _repository.getEntriesInRange(
      startInclusive: monthStart,
      endExclusive: monthEndExclusive,
    );
    final Map<int, int> paidMinutesByRate = await _repository
        .getPaidMinutesByRate(
          startInclusive: monthStart,
          endExclusive: monthEndExclusive,
        );

    Money totalAmount = Money.zero;
    int totalActualMinutes = 0;
    int totalPaidMinutes = 0;
    int totalUnpaidMinutes = 0;
    final Map<DateTime, List<OvertimeEntry>> entriesByDate = {};

    for (final OvertimeEntry entry in entries) {
      totalAmount += entry.summary.totalAmount;
      totalActualMinutes += entry.summary.actualMinutes;
      totalPaidMinutes += entry.summary.paidMinutes;
      totalUnpaidMinutes += entry.summary.unpaidMinutes;
      final DateTime dateKey = DateTime(
        entry.startAt.year,
        entry.startAt.month,
        entry.startAt.day,
      );
      entriesByDate.putIfAbsent(dateKey, () => []).add(entry);
    }

    final List<DailyOvertimeBreakdown> dailyBreakdown =
        entriesByDate.entries.map((MapEntry<DateTime, List<OvertimeEntry>> e) {
          return DailyOvertimeBreakdown(date: e.key, entries: e.value);
        }).toList()..sort(
          (DailyOvertimeBreakdown a, DailyOvertimeBreakdown b) =>
              b.date.compareTo(a.date),
        );

    return MonthlyReport(
      monthStart: monthStart,
      sessionCount: entries.length,
      totalActualMinutes: totalActualMinutes,
      totalPaidMinutes: totalPaidMinutes,
      totalUnpaidMinutes: totalUnpaidMinutes,
      totalAmount: totalAmount,
      paidMinutesByRate: paidMinutesByRate,
      dailyBreakdown: dailyBreakdown,
    );
  }
}
