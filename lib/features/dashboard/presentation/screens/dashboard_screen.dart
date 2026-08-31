import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/time/app_clock.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/month_picker.dart';
import '../../../../shared/presentation/app_shell.dart';
import '../../../overtime/domain/entities/active_overtime_session.dart';
import '../../../overtime/presentation/controllers/active_session_controller.dart';
import '../../../overtime/presentation/widgets/active_session_banner.dart';
import '../../../overtime/presentation/widgets/overtime_card.dart';
import '../../application/models/dashboard_summary.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/monthly_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DashboardSummary> summaryAsync = ref.watch(
      dashboardSummaryProvider,
    );
    final DateTime selectedMonth = ref.watch(selectedDashboardMonthProvider);
    final AppClock clock = ref.watch(appClockProvider);
    final ActiveOvertimeSession? activeSession = ref
        .watch(activeSessionControllerProvider)
        .valueOrNull;

    return AppShellScaffold(
      title: 'JamPlus',
      showLogo: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (activeSession != null) ...[
            ActiveSessionBanner(session: activeSession),
            const SizedBox(height: AppSpacing.lg),
          ],
          MonthPicker(
            selectedMonth: selectedMonth,
            clock: clock,
            onChanged: (DateTime month) {
              ref.read(selectedDashboardMonthProvider.notifier).state = month;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          summaryAsync.when(
            loading: () => const _DashboardLoading(),
            error: (Object error, StackTrace stackTrace) => AppErrorState(
              message: 'Ringkasan belum dapat dimuat. Coba muat ulang.',
              onRetry: () => ref.invalidate(dashboardSummaryProvider),
            ),
            data: (DashboardSummary summary) =>
                _DashboardContent(summary: summary),
          ),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppSkeletonBlock(height: 148),
        SizedBox(height: AppSpacing.xl),
        AppSkeletonList(),
      ],
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthlySummaryCard(summary: summary),
        const SizedBox(height: AppSpacing.xl),
        if (summary.recentEntries.isEmpty)
          const AppEmptyState(
            title: 'Belum ada catatan di bulan ini',
            message: 'Tambahkan waktu lembur pertama untuk melihat totalnya di sini.',
          )
        else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Catatan terbaru',
                style: AppTypography.title(colors.textPrimary),
              ),
              Consumer(
                builder: (BuildContext context, WidgetRef ref, _) {
                  return TextButton(
                    onPressed: () {
                      ref.read(appShellTabIndexProvider.notifier).state = 1;
                    },
                    child: const Text('Lihat semua'),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final entry in summary.recentEntries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: OvertimeCard(entry: entry),
            ),
        ],
      ],
    );
  }
}
