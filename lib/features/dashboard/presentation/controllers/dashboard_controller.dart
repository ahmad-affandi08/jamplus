import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../application/models/dashboard_summary.dart';

final StateProvider<DateTime> selectedDashboardMonthProvider =
    StateProvider<DateTime>((Ref ref) {
      final now = ref.watch(appClockProvider).now();
      return DateTime(now.year, now.month);
    });

final FutureProvider<DashboardSummary> dashboardSummaryProvider =
    FutureProvider<DashboardSummary>((Ref ref) async {
      ref.watch(overtimeDataVersionProvider);
      final DateTime selectedMonth = ref.watch(selectedDashboardMonthProvider);
      final getSummary = ref.watch(getDashboardSummaryProvider);
      return getSummary(
        monthStart: JakartaTime.startOfMonth(
          selectedMonth.year,
          selectedMonth.month,
        ),
        monthEndExclusive: JakartaTime.startOfNextMonth(
          selectedMonth.year,
          selectedMonth.month,
        ),
      );
    });
