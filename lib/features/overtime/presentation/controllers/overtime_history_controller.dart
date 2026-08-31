import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/overtime_entry.dart';

final StateProvider<DateTime> selectedHistoryMonthProvider =
    StateProvider<DateTime>((Ref ref) {
      final now = ref.watch(appClockProvider).now();
      return DateTime(now.year, now.month);
    });

final StateProvider<String> historySearchQueryProvider = StateProvider<String>(
  (Ref ref) => '',
);

final FutureProvider<List<OvertimeEntry>> overtimeHistoryProvider =
    FutureProvider<List<OvertimeEntry>>((Ref ref) async {
      ref.watch(overtimeDataVersionProvider);
      final DateTime month = ref.watch(selectedHistoryMonthProvider);
      final String query = ref.watch(historySearchQueryProvider);
      final useCase = ref.watch(watchOvertimeHistoryProvider);
      return useCase(
        monthStart: JakartaTime.startOfMonth(month.year, month.month),
        monthEndExclusive: JakartaTime.startOfNextMonth(
          month.year,
          month.month,
        ),
        searchQuery: query.trim().isEmpty ? null : query.trim(),
      );
    });
