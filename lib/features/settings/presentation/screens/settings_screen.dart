import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../shared/presentation/widgets/jamplus_mark.dart';
import '../../application/models/settings_form_state.dart';
import '../../domain/entities/rate_policy.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context,
    int currentMinuteOfDay,
    ValueChanged<int> onPicked,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMinuteOfDay ~/ 60,
        minute: currentMinuteOfDay % 60,
      ),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onPicked(picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Kembalikan aturan bawaan?'),
          content: const Text(
            'Tarif dan jam lembur akan kembali ke pengaturan awal. '
            'Catatan lama tidak berubah.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Kembalikan'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await ref.read(settingsControllerProvider.notifier).resetToDefault();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.appColors;
    final SettingsFormState state = ref.watch(settingsControllerProvider);
    final SettingsController controller = ref.read(
      settingsControllerProvider.notifier,
    );

    ref.listen(settingsControllerProvider, (
      SettingsFormState? previous,
      SettingsFormState next,
    ) {
      if (next.saveVersion > (previous?.saveVersion ?? 0)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perubahan sudah diterapkan untuk catatan baru.'),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: state.isLoading
          ? const Center(child: AppLoadingIndicator(size: 32))
          : state.policy == null
          ? AppErrorState(message: state.errorMessage ?? 'Terjadi kesalahan.')
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontalPhone,
                AppSpacing.lg,
                AppSpacing.pageHorizontalPhone,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tarif per jam',
                    style: AppTypography.title(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _CurrencyField(
                    label: 'Tarif normal',
                    value: state.policy!.normalRate,
                    onChanged: controller.updateNormalRate,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _CurrencyField(
                    label: 'Tarif tinggi',
                    value: state.policy!.highRate,
                    onChanged: controller.updateHighRate,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Hari kerja (Senin–Jumat)',
                    style: AppTypography.title(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _TimeField(
                    label: 'Jam pagi mulai',
                    minuteOfDay: state.policy!.weekdayMorningStart,
                    onTap: (int minute) => _pickTime(
                      context,
                      state.policy!.weekdayMorningStart,
                      controller.updateWeekdayMorningStart,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _TimeField(
                    label: 'Jam pagi selesai',
                    minuteOfDay: state.policy!.weekdayMorningEnd,
                    onTap: (int minute) => _pickTime(
                      context,
                      state.policy!.weekdayMorningEnd,
                      controller.updateWeekdayMorningEnd,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _TimeField(
                    label: 'Jam lembur sore mulai',
                    minuteOfDay: state.policy!.weekdayEveningStart,
                    onTap: (int minute) => _pickTime(
                      context,
                      state.policy!.weekdayEveningStart,
                      controller.updateWeekdayEveningStart,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Sabtu', style: AppTypography.title(colors.textPrimary)),
                  const SizedBox(height: AppSpacing.sm),
                  _TimeField(
                    label: 'Jam lembur mulai',
                    minuteOfDay: state.policy!.saturdayStart,
                    onTap: (int minute) => _pickTime(
                      context,
                      state.policy!.saturdayStart,
                      controller.updateSaturdayStart,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Tarif tinggi (malam)',
                    style: AppTypography.title(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Berlaku untuk Senin–Jumat dan Sabtu setelah waktu ini.',
                    style: AppTypography.bodySmall(colors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _TimeField(
                    label: 'Jam mulai tarif tinggi',
                    minuteOfDay: state.policy!.highRateStart,
                    onTap: (int minute) => _pickTime(
                      context,
                      state.policy!.highRateStart,
                      controller.updateHighRateStart,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Perhitungan',
                    style: AppTypography.title(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    state.policy!.roundingMode.label,
                    style: AppTypography.bodySmall(colors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        _buildSummary(state.policy!),
                        style: AppTypography.bodySmall(colors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Perubahan hanya berlaku untuk catatan baru.',
                    style: AppTypography.caption(colors.textSecondary),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.errorMessage!,
                      style: AppTypography.bodySmall(colors.error),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: state.isSaving ? null : () => controller.save(),
                    child: state.isSaving
                        ? const AppLoadingIndicator(size: 20)
                        : const Text('Simpan aturan'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: state.isSaving
                        ? null
                        : () => _confirmReset(context, ref),
                    child: const Text('Kembalikan aturan bawaan'),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),
                  const Center(child: _AboutSection()),
                ],
              ),
            ),
    );
  }

  String _buildSummary(RatePolicy policy) {
    String formatMinute(int minute) {
      final int hour = minute ~/ 60;
      final int min = minute % 60;
      return '${hour.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
    }

    return 'Senin–Jumat dibayar ${CurrencyFormatter.rupiahPerHour(policy.normalRate)} '
        'mulai ${formatMinute(policy.weekdayEveningStart)}. '
        'Mulai ${formatMinute(policy.highRateStart)} tarifnya '
        '${CurrencyFormatter.rupiahPerHour(policy.highRate)}. '
        'Jam pagi ${formatMinute(policy.weekdayMorningStart)}–'
        '${formatMinute(policy.weekdayMorningEnd)} dibayar '
        '${CurrencyFormatter.rupiahPerHour(policy.highRate)}. '
        'Sabtu mulai ${formatMinute(policy.saturdayStart)} dibayar '
        '${CurrencyFormatter.rupiahPerHour(policy.normalRate)} per jam.';
  }
}

class _CurrencyField extends StatefulWidget {
  const _CurrencyField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_CurrencyField> createState() => _CurrencyFieldState();
}

class _CurrencyFieldState extends State<_CurrencyField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTypography.label(colors.textSecondary)),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(prefixText: 'Rp '),
          onChanged: (String value) {
            final int? parsed = int.tryParse(value);
            if (parsed != null) {
              widget.onChanged(parsed);
            }
          },
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.minuteOfDay,
    required this.onTap,
  });

  final String label;
  final int minuteOfDay;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final String value =
        '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
        '${(minuteOfDay % 60).toString().padLeft(2, '0')}';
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
            onTap: () => onTap(minuteOfDay),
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
                  Icon(
                    Icons.schedule_rounded,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  static const String _appVersion = '1.0.0';
  static const String _developerName = 'Ahmad Affandi Sikumbang';

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Column(
      children: [
        const JamPlusLogo(size: 56),
        const SizedBox(height: AppSpacing.sm),
        Text('JamPlus', style: AppTypography.label(colors.textPrimary)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Versi $_appVersion',
          style: AppTypography.caption(colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Dikembangkan oleh $_developerName',
          textAlign: TextAlign.center,
          style: AppTypography.caption(colors.textSecondary),
        ),
      ],
    );
  }
}
