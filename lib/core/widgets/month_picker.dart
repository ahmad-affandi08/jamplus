import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../formatting/date_time_formatter.dart';
import '../time/app_clock.dart';

class MonthPicker extends StatelessWidget {
  const MonthPicker({
    super.key,
    required this.selectedMonth,
    required this.onChanged,
    required this.clock,
  });

  final DateTime selectedMonth;
  final ValueChanged<DateTime> onChanged;
  final AppClock clock;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => _openPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateTimeFormatter.month(selectedMonth),
              style: AppTypography.label(colors.textPrimary),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final DateTime now = clock.now();
    final DateTime result =
        await showModalBottomSheet<DateTime>(
          context: context,
          showDragHandle: true,
          builder: (BuildContext sheetContext) {
            return _MonthPickerSheet(
              initialMonth: selectedMonth,
              currentMonth: DateTime(now.year, now.month),
            );
          },
        ) ??
        selectedMonth;
    if (result != selectedMonth) {
      onChanged(result);
    }
  }
}

class _MonthPickerSheet extends StatefulWidget {
  const _MonthPickerSheet({
    required this.initialMonth,
    required this.currentMonth,
  });

  final DateTime initialMonth;
  final DateTime currentMonth;

  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _year = widget.initialMonth.year;

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Tahun sebelumnya',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() => _year -= 1),
                ),
                Expanded(
                  child: Text(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: AppTypography.title(colors.textPrimary),
                  ),
                ),
                IconButton(
                  tooltip: 'Tahun berikutnya',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => setState(() => _year += 1),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 2.4,
              ),
              itemBuilder: (BuildContext context, int index) {
                final int monthNumber = index + 1;
                final bool isSelected =
                    _year == widget.initialMonth.year &&
                    monthNumber == widget.initialMonth.month;
                return _MonthChip(
                  label: _monthNames[index],
                  isSelected: isSelected,
                  onTap: () {
                    Navigator.of(context).pop(DateTime(_year, monthNumber));
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(widget.currentMonth),
              child: const Text('Bulan ini'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthChip extends StatelessWidget {
  const _MonthChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Material(
      color: isSelected ? colors.primaryContainer : colors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: AppTypography.label(
              isSelected ? colors.onPrimaryContainer : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
