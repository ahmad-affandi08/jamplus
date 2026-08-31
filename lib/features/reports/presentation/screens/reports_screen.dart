import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/routing/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/month_picker.dart';
import '../../../../shared/presentation/app_shell.dart';
import '../../../overtime/presentation/widgets/overtime_card.dart';
import '../../application/models/monthly_report.dart';
import '../controllers/reports_controller.dart';
import '../widgets/rate_breakdown_bar.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _isExporting = false;

  Future<void> _export(DateTime month) async {
    setState(() => _isExporting = true);
    try {
      final export = ref.read(exportMonthlyReportCsvProvider);
      final File file = await export(
        monthStart: JakartaTime.startOfMonth(month.year, month.month),
        monthEndExclusive: JakartaTime.startOfNextMonth(
          month.year,
          month.month,
        ),
      );
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'Rekap lembur JamPlus'),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File rekap siap dibagikan.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rekap belum berhasil dibuat. Coba lagi.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final AsyncValue<MonthlyReport> reportAsync = ref.watch(
      monthlyReportProvider,
    );
    final DateTime selectedMonth = ref.watch(selectedReportMonthProvider);

    return AppShellScaffold(
      title: 'Rekap',
      actions: [
        IconButton(
          tooltip: 'Pengaturan',
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Navigator.of(context).pushNamed(RouteNames.settings),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonthPicker(
            selectedMonth: selectedMonth,
            clock: ref.watch(appClockProvider),
            onChanged: (DateTime month) {
              ref.read(selectedReportMonthProvider.notifier).state = month;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          reportAsync.when(
            loading: () => const Column(
              children: [
                AppSkeletonBlock(height: 120),
                SizedBox(height: AppSpacing.lg),
                AppSkeletonList(),
              ],
            ),
            error: (Object error, StackTrace stackTrace) => AppErrorState(
              message: 'Rekap belum dapat dibuka. Coba muat ulang.',
              onRetry: () => ref.invalidate(monthlyReportProvider),
            ),
            data: (MonthlyReport report) {
              if (report.isEmpty) {
                return const AppEmptyState(
                  title: 'Belum ada catatan di bulan ini',
                  message: 'Tambahkan waktu lembur pertama untuk melihat rekapnya di sini.',
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total lembur',
                            style: AppTypography.bodySmall(
                              colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            CurrencyFormatter.rupiah(
                              report.totalAmount.amountRupiah,
                            ),
                            style: AppTypography.displayAmount(
                              colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '${DurationFormatter.short(report.totalPaidMinutes)} '
                            'dibayar · ${report.sessionCount} sesi',
                            style: AppTypography.bodySmall(
                              colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          RateBreakdownBar(
                            paidMinutesByRate: report.paidMinutesByRate,
                            unpaidMinutes: report.totalUnpaidMinutes,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Rincian per tanggal',
                    style: AppTypography.title(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final daily in report.dailyBreakdown) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.sm,
                        bottom: AppSpacing.sm,
                      ),
                      child: Text(
                        DateTimeFormatter.fullDate(daily.date),
                        style: AppTypography.label(colors.textSecondary),
                      ),
                    ),
                    for (final entry in daily.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: OvertimeCard(entry: entry),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    onPressed: _isExporting
                        ? null
                        : () => _export(selectedMonth),
                    icon: _isExporting
                        ? const AppLoadingIndicator(size: 18)
                        : const Icon(Icons.ios_share_rounded),
                    label: const Text('Ekspor rekap CSV'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
