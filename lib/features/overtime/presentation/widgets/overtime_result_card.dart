import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../domain/services/overtime_calculation_result.dart';
import 'overtime_segment_tile.dart';

class OvertimeResultCard extends StatefulWidget {
  const OvertimeResultCard({super.key, required this.result});

  final OvertimeCalculationResult result;

  @override
  State<OvertimeResultCard> createState() => _OvertimeResultCardState();
}

class _OvertimeResultCardState extends State<OvertimeResultCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final summary = widget.result.summary;

    return Card(
      color: colors.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perkiraan upah',
              style: AppTypography.bodySmall(colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              CurrencyFormatter.rupiah(summary.totalAmount.amountRupiah),
              style: AppTypography.headline(colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.lg),
            _StatRow(
              label: 'Waktu aktual',
              value: DurationFormatter.short(summary.actualMinutes),
            ),
            const SizedBox(height: AppSpacing.xs),
            _StatRow(
              label: 'Waktu dibayar',
              value: DurationFormatter.short(summary.paidMinutes),
            ),
            if (summary.hasUnpaidTime) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: colors.warning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      '${DurationFormatter.short(summary.unpaidMinutes)} '
                      'tidak dihitung karena berada di luar jam lembur '
                      'yang dibayar.',
                      style: AppTypography.bodySmall(colors.warning),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _expanded ? 'Sembunyikan rincian' : 'Lihat rincian',
                      style: AppTypography.label(colors.primary),
                    ),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded)
              Column(
                children: [
                  const Divider(),
                  for (final segment in widget.result.segments)
                    OvertimeSegmentTile(segment: segment),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall(colors.textSecondary)),
        Text(value, style: AppTypography.label(colors.textPrimary)),
      ],
    );
  }
}
