import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../domain/entities/overtime_segment.dart';

class OvertimeSegmentTile extends StatelessWidget {
  const OvertimeSegmentTile({super.key, required this.segment});

  final OvertimeSegment segment;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final String timeRange = DateTimeFormatter.timeRange(
      segment.startAt,
      segment.endAt,
    );
    final String durationLabel = DurationFormatter.short(segment.minutes);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(timeRange, style: AppTypography.body(colors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  segment.isPaid
                      ? '$durationLabel × ${CurrencyFormatter.rupiahPerHour(segment.hourlyRate)}'
                      : '$durationLabel · Tidak dibayar',
                  style: AppTypography.bodySmall(colors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            segment.isPaid
                ? CurrencyFormatter.rupiah(
                    (segment.amountNumerator / 60).round(),
                  )
                : 'Rp0',
            style: AppTypography.label(
              segment.isPaid ? colors.textPrimary : colors.warning,
            ),
          ),
        ],
      ),
    );
  }
}
