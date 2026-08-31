import '../../../overtime/domain/entities/overtime_entry.dart';
import '../../../overtime/domain/value_objects/money.dart';

class DailyOvertimeBreakdown {
  const DailyOvertimeBreakdown({required this.date, required this.entries});

  final DateTime date;
  final List<OvertimeEntry> entries;
}

class MonthlyReport {
  const MonthlyReport({
    required this.monthStart,
    required this.sessionCount,
    required this.totalActualMinutes,
    required this.totalPaidMinutes,
    required this.totalUnpaidMinutes,
    required this.totalAmount,
    required this.paidMinutesByRate,
    required this.dailyBreakdown,
  });

  final DateTime monthStart;
  final int sessionCount;
  final int totalActualMinutes;
  final int totalPaidMinutes;
  final int totalUnpaidMinutes;
  final Money totalAmount;
  final Map<int, int> paidMinutesByRate;
  final List<DailyOvertimeBreakdown> dailyBreakdown;

  bool get isEmpty => sessionCount == 0;

  static MonthlyReport empty(DateTime monthStart) {
    return MonthlyReport(
      monthStart: monthStart,
      sessionCount: 0,
      totalActualMinutes: 0,
      totalPaidMinutes: 0,
      totalUnpaidMinutes: 0,
      totalAmount: Money.zero,
      paidMinutesByRate: const {},
      dailyBreakdown: const [],
    );
  }
}
