import '../../../overtime/domain/entities/overtime_entry.dart';
import '../../../overtime/domain/value_objects/money.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.totalAmount,
    required this.totalPaidMinutes,
    required this.sessionCount,
    required this.recentEntries,
  });

  final Money totalAmount;
  final int totalPaidMinutes;
  final int sessionCount;
  final List<OvertimeEntry> recentEntries;

  static const DashboardSummary empty = DashboardSummary(
    totalAmount: Money.zero,
    totalPaidMinutes: 0,
    sessionCount: 0,
    recentEntries: [],
  );
}
