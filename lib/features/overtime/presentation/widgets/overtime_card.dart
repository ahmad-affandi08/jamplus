import 'package:flutter/material.dart';

import '../../../../app/routing/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../domain/entities/overtime_entry.dart';

class OvertimeCard extends StatelessWidget {
  const OvertimeCard({super.key, required this.entry, this.onTap});

  final OvertimeEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.surfaceRadius),
        onTap:
            onTap ??
            () {
              Navigator.of(context)
                  .pushNamed(RouteNames.overtimeDetail, arguments: entry.id);
            },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      DateTimeFormatter.fullDate(entry.startAt),
                      style: AppTypography.bodySmall(colors.textSecondary),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.rupiah(
                      entry.summary.totalAmount.amountRupiah,
                    ),
                    style: AppTypography.title(colors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                entry.description,
                style: AppTypography.body(colors.textPrimary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      '${DateTimeFormatter.timeRange(entry.startAt, entry.endAt)} · '
                      '${DurationFormatter.short(entry.summary.paidMinutes)} dibayar',
                      style: AppTypography.bodySmall(colors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
