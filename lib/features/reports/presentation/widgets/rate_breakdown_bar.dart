import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';

class RateBreakdownBar extends StatelessWidget {
  const RateBreakdownBar({
    super.key,
    required this.paidMinutesByRate,
    required this.unpaidMinutes,
  });

  final Map<int, int> paidMinutesByRate;
  final int unpaidMinutes;

  static const List<Color> _segmentColors = [
    Color(0xFF2563EB),
    Color(0xFF0F766E),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final List<MapEntry<int, int>> rateEntries =
        paidMinutesByRate.entries.toList()..sort(
          (MapEntry<int, int> a, MapEntry<int, int> b) =>
              a.key.compareTo(b.key),
        );
    final int total =
        rateEntries.fold<int>(
          0,
          (int sum, MapEntry<int, int> e) => sum + e.value,
        ) +
        unpaidMinutes;

    if (total == 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                for (int i = 0; i < rateEntries.length; i++)
                  Expanded(
                    flex: rateEntries[i].value,
                    child: Container(
                      color: _segmentColors[i % _segmentColors.length],
                    ),
                  ),
                if (unpaidMinutes > 0)
                  Expanded(
                    flex: unpaidMinutes,
                    child: Container(color: colors.outline),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < rateEntries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                _Dot(color: _segmentColors[i % _segmentColors.length]),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${CurrencyFormatter.rupiahPerHour(rateEntries[i].key)} · '
                  '${DurationFormatter.short(rateEntries[i].value)}',
                  style: AppTypography.bodySmall(colors.textPrimary),
                ),
              ],
            ),
          ),
        if (unpaidMinutes > 0)
          Row(
            children: [
              _Dot(color: colors.outline),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Tidak dibayar · ${DurationFormatter.short(unpaidMinutes)}',
                style: AppTypography.bodySmall(colors.textSecondary),
              ),
            ],
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
