import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = Icons.schedule_rounded,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label(colors.textSecondary)),
        const SizedBox(height: AppSpacing.xs),
        Material(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                border: Border.all(color: colors.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: AppTypography.body(colors.textPrimary),
                    ),
                  ),
                  Icon(icon, size: 20, color: colors.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TimeRangeFields extends StatelessWidget {
  const TimeRangeFields({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.onStartTap,
    required this.onEndTap,
  });

  final String startTime;
  final String endTime;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PickerField(
            label: 'Mulai',
            value: startTime,
            onTap: onStartTap,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: PickerField(label: 'Selesai', value: endTime, onTap: onEndTap),
        ),
      ],
    );
  }
}

class NextDayBanner extends StatelessWidget {
  const NextDayBanner({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: colors.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmall(colors.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
