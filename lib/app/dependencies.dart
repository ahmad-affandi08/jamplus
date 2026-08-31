import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/time/app_clock.dart';
import '../features/dashboard/application/use_cases/get_dashboard_summary.dart';
import '../features/overtime/application/use_cases/calculate_overtime.dart';
import '../features/overtime/application/use_cases/cancel_overtime_session.dart';
import '../features/overtime/application/use_cases/delete_overtime.dart';
import '../features/overtime/application/use_cases/get_active_overtime_session.dart';
import '../features/overtime/application/use_cases/get_overtime_detail.dart';
import '../features/overtime/application/use_cases/resolve_overtime_policy.dart';
import '../features/overtime/application/use_cases/save_overtime.dart';
import '../features/overtime/application/use_cases/start_overtime_session.dart';
import '../features/overtime/application/use_cases/watch_overtime_history.dart';
import '../features/overtime/data/data_sources/overtime_local_data_source.dart';
import '../features/overtime/data/repositories/shared_preferences_active_session_repository.dart';
import '../features/overtime/data/repositories/sqlite_overtime_repository.dart';
import '../features/overtime/domain/repositories/active_session_repository.dart';
import '../features/overtime/domain/repositories/overtime_repository.dart';
import '../features/reports/application/use_cases/export_monthly_report_csv.dart';
import '../features/reports/application/use_cases/get_monthly_report.dart';
import '../features/reports/data/reports_export_data_source.dart';
import '../features/settings/application/use_cases/get_active_rate_policy.dart';
import '../features/settings/application/use_cases/reset_rate_policy.dart';
import '../features/settings/application/use_cases/save_rate_policy.dart';
import '../features/settings/data/data_sources/rate_policy_local_data_source.dart';
import '../features/settings/data/repositories/sqlite_rate_policy_repository.dart';
import '../features/settings/domain/repositories/rate_policy_repository.dart';

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((
  Ref ref,
) {
  throw UnimplementedError(
    'appDatabaseProvider harus di-override saat bootstrap aplikasi.',
  );
});

final Provider<AppClock> appClockProvider = Provider<AppClock>((Ref ref) {
  return const SystemAppClock();
});

final StateProvider<int> overtimeDataVersionProvider = StateProvider<int>(
  (Ref ref) => 0,
);

void notifyOvertimeDataChanged(WidgetRef ref) {
  ref.read(overtimeDataVersionProvider.notifier).state++;
}

final Provider<OvertimeLocalDataSource> overtimeLocalDataSourceProvider =
    Provider<OvertimeLocalDataSource>((Ref ref) {
      final AppDatabase db = ref.watch(appDatabaseProvider);
      return OvertimeLocalDataSource(db.database);
    });

final Provider<OvertimeRepository> overtimeRepositoryProvider =
    Provider<OvertimeRepository>((Ref ref) {
      return SqliteOvertimeRepository(
        dataSource: ref.watch(overtimeLocalDataSourceProvider),
        clock: ref.watch(appClockProvider),
      );
    });

final Provider<RatePolicyLocalDataSource> ratePolicyLocalDataSourceProvider =
    Provider<RatePolicyLocalDataSource>((Ref ref) {
      final AppDatabase db = ref.watch(appDatabaseProvider);
      return RatePolicyLocalDataSource(db.database);
    });

final Provider<RatePolicyRepository> ratePolicyRepositoryProvider =
    Provider<RatePolicyRepository>((Ref ref) {
      return SqliteRatePolicyRepository(
        dataSource: ref.watch(ratePolicyLocalDataSourceProvider),
        clock: ref.watch(appClockProvider),
      );
    });

final Provider<ResolveOvertimePolicy> resolveOvertimePolicyProvider =
    Provider<ResolveOvertimePolicy>((Ref ref) {
      return ResolveOvertimePolicy(
        policyRepository: ref.watch(ratePolicyRepositoryProvider),
        overtimeRepository: ref.watch(overtimeRepositoryProvider),
      );
    });

final Provider<CalculateOvertime> calculateOvertimeProvider =
    Provider<CalculateOvertime>((Ref ref) => const CalculateOvertime());

final Provider<SaveOvertime> saveOvertimeProvider = Provider<SaveOvertime>((
  Ref ref,
) {
  return SaveOvertime(
    repository: ref.watch(overtimeRepositoryProvider),
    resolvePolicy: ref.watch(resolveOvertimePolicyProvider),
    calculate: ref.watch(calculateOvertimeProvider),
  );
});

final Provider<DeleteOvertime> deleteOvertimeProvider =
    Provider<DeleteOvertime>((Ref ref) {
      return DeleteOvertime(ref.watch(overtimeRepositoryProvider));
    });

final Provider<GetOvertimeDetail> getOvertimeDetailProvider =
    Provider<GetOvertimeDetail>((Ref ref) {
      return GetOvertimeDetail(ref.watch(overtimeRepositoryProvider));
    });

final Provider<WatchOvertimeHistory> watchOvertimeHistoryProvider =
    Provider<WatchOvertimeHistory>((Ref ref) {
      return WatchOvertimeHistory(ref.watch(overtimeRepositoryProvider));
    });

final Provider<GetDashboardSummary> getDashboardSummaryProvider =
    Provider<GetDashboardSummary>((Ref ref) {
      return GetDashboardSummary(ref.watch(overtimeRepositoryProvider));
    });

final Provider<GetMonthlyReport> getMonthlyReportProvider =
    Provider<GetMonthlyReport>((Ref ref) {
      return GetMonthlyReport(ref.watch(overtimeRepositoryProvider));
    });

final Provider<ReportsExportDataSource> reportsExportDataSourceProvider =
    Provider<ReportsExportDataSource>(
      (Ref ref) => const ReportsExportDataSource(),
    );

final Provider<ExportMonthlyReportCsv> exportMonthlyReportCsvProvider =
    Provider<ExportMonthlyReportCsv>((Ref ref) {
      return ExportMonthlyReportCsv(
        repository: ref.watch(overtimeRepositoryProvider),
        exportDataSource: ref.watch(reportsExportDataSourceProvider),
      );
    });

final Provider<GetActiveRatePolicy> getActiveRatePolicyProvider =
    Provider<GetActiveRatePolicy>((Ref ref) {
      return GetActiveRatePolicy(ref.watch(ratePolicyRepositoryProvider));
    });

final Provider<SaveRatePolicy> saveRatePolicyProvider =
    Provider<SaveRatePolicy>((Ref ref) {
      return SaveRatePolicy(
        repository: ref.watch(ratePolicyRepositoryProvider),
      );
    });

final Provider<ResetRatePolicy> resetRatePolicyProvider =
    Provider<ResetRatePolicy>((Ref ref) {
      return ResetRatePolicy(ref.watch(ratePolicyRepositoryProvider));
    });

final Provider<ActiveSessionRepository> activeSessionRepositoryProvider =
    Provider<ActiveSessionRepository>(
      (Ref ref) => const SharedPreferencesActiveSessionRepository(),
    );

final Provider<StartOvertimeSession> startOvertimeSessionProvider =
    Provider<StartOvertimeSession>((Ref ref) {
      return StartOvertimeSession(
        repository: ref.watch(activeSessionRepositoryProvider),
        clock: ref.watch(appClockProvider),
      );
    });

final Provider<GetActiveOvertimeSession> getActiveOvertimeSessionProvider =
    Provider<GetActiveOvertimeSession>((Ref ref) {
      return GetActiveOvertimeSession(
        ref.watch(activeSessionRepositoryProvider),
      );
    });

final Provider<CancelOvertimeSession> cancelOvertimeSessionProvider =
    Provider<CancelOvertimeSession>((Ref ref) {
      return CancelOvertimeSession(ref.watch(activeSessionRepositoryProvider));
    });
