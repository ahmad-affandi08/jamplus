import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../application/models/monthly_report.dart';

final StateProvider<DateTime> selectedReportMonthProvider =
    StateProvider<DateTime>((Ref ref) {
      final now = ref.watch(appClockProvider).now();
      return DateTime(now.year, now.month);
    });

final FutureProvider<MonthlyReport> monthlyReportProvider =
    FutureProvider<MonthlyReport>((Ref ref) async {
      ref.watch(overtimeDataVersionProvider);
      final DateTime month = ref.watch(selectedReportMonthProvider);
      final getReport = ref.watch(getMonthlyReportProvider);
      return getReport(
        monthStart: JakartaTime.startOfMonth(month.year, month.month),
        monthEndExclusive: JakartaTime.startOfNextMonth(
          month.year,
          month.month,
        ),
      );
    });
