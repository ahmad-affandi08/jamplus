import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../application/models/dashboard_summary.dart';

class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total lembur bulan ini',
              style: AppTypography.bodySmall(colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              CurrencyFormatter.rupiah(summary.totalAmount.amountRupiah),
              style: AppTypography.displayAmount(colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: DurationFormatter.short(summary.totalPaidMinutes),
                    caption: 'Durasi dibayar',
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: '${summary.sessionCount} sesi',
                    caption: 'Jumlah lembur',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.caption});

  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.title(colors.textPrimary)),
        Text(caption, style: AppTypography.caption(colors.textSecondary)),
      ],
    );
  }
}
