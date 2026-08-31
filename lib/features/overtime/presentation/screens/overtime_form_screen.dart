import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../application/models/overtime_form_args.dart';
import '../../application/models/overtime_form_data.dart';
import '../../domain/entities/overtime_entry.dart';
import '../controllers/overtime_form_controller.dart';
import '../widgets/overtime_result_card.dart';
import '../widgets/time_range_fields.dart';

class OvertimeFormScreen extends ConsumerStatefulWidget {
  const OvertimeFormScreen({
    super.key,
    this.entryId,
    this.fromActiveSession = false,
  });

  final int? entryId;
  final bool fromActiveSession;

  @override
  ConsumerState<OvertimeFormScreen> createState() => _OvertimeFormScreenState();
}

class _OvertimeFormScreenState extends ConsumerState<OvertimeFormScreen> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;
  late final OvertimeFormArgs _args;
  bool _controllersSynced = false;

  @override
  void initState() {
    super.initState();
    _args = OvertimeFormArgs(
      entryId: widget.entryId,
      fromActiveSession: widget.fromActiveSession,
    );
    _descriptionController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final bool? shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            widget.fromActiveSession
                ? 'Belum diselesaikan?'
                : 'Buang perubahan?',
          ),
          content: Text(
            widget.fromActiveSession
                ? 'Lembur masih dihitung berjalan. Kamu bisa selesaikan nanti dari Beranda.'
                : 'Catatan yang belum disimpan akan hilang jika kamu keluar sekarang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(widget.fromActiveSession ? 'Keluar' : 'Buang'),
            ),
          ],
        );
      },
    );
    return shouldDiscard ?? false;
  }

  Future<void> _pickDate(
    OvertimeFormController controller,
    DateTime current,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 5),
      lastDate: DateTime(current.year + 5),
    );
    if (picked != null) {
      controller.updateDate(picked);
    }
  }

  Widget _force24HourFormat(BuildContext context, Widget? child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    );
  }

  Future<void> _pickStartTime(
    OvertimeFormController controller,
    TimeOfDay current,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: _force24HourFormat,
    );
    if (picked != null) {
      controller.updateStartTime(picked);
    }
  }

  Future<void> _pickEndTime(
    OvertimeFormController controller,
    TimeOfDay current,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: _force24HourFormat,
    );
    if (picked != null) {
      controller.updateEndTime(picked);
    }
  }

  Future<void> _handleSubmit(
    OvertimeFormController controller,
    OvertimeFormState state,
  ) async {
    final validation = controller.validate();
    if (!validation.isValid) {
      await controller.submit();
      return;
    }

    if (state.previewResult != null &&
        state.previewResult!.summary.totalAmount.isZero) {
      final bool? proceed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Waktu ini tidak masuk jam lembur'),
            content: const Text(
              'Catatan tetap dapat disimpan, tetapi perkiraan upahnya Rp0.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Ubah waktu'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Tetap simpan'),
              ),
            ],
          );
        },
      );
      if (proceed != true) {
        return;
      }
    }

    final bool saved = await controller.submit();
    if (!saved) {
      final List<OvertimeEntry>? overlapping = ref
          .read(overtimeFormControllerProvider(_args))
          .overlapWarning;
      if (overlapping != null && overlapping.isNotEmpty && mounted) {
        final OvertimeEntry conflict = overlapping.first;
        final bool? keepSaving = await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('Ada catatan lain di waktu yang sama'),
              content: Text(
                'Catatan ini bertumpang tindih dengan "${conflict.description}", '
                '${DateTimeFormatter.timeRange(conflict.startAt, conflict.endAt)}.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Periksa lagi'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Tetap simpan'),
                ),
              ],
            );
          },
        );
        if (keepSaving == true) {
          await controller.submit(allowOverlap: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final OvertimeFormState state = ref.watch(
      overtimeFormControllerProvider(_args),
    );
    final OvertimeFormController controller = ref.read(
      overtimeFormControllerProvider(_args).notifier,
    );

    if (!_controllersSynced && !state.isLoadingInitial) {
      _descriptionController.text = state.description;
      _notesController.text = state.notes;
      _controllersSynced = true;
    }

    ref.listen(overtimeFormControllerProvider(_args), (
      OvertimeFormState? previous,
      OvertimeFormState next,
    ) {
      if (next.didSave && (previous == null || !previous.didSave)) {
        Navigator.of(context).pop(true);
      }
      if (next.saveError != null &&
          (previous == null || previous.saveError != next.saveError)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(next.saveError!)));
      }
    });

    final bool isEditing = widget.entryId != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }
        final bool hasContent = state.description.trim().isNotEmpty;
        final bool shouldPop = !hasContent || await _confirmDiscard(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.fromActiveSession
                ? 'Selesaikan lembur'
                : isEditing
                ? 'Ubah lembur'
                : 'Tambah lembur',
          ),
        ),
        body: state.isLoadingInitial
            ? const Center(child: AppLoadingIndicator(size: 32))
            : state.loadError != null
            ? AppErrorState(message: state.loadError!)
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
                      'Kebutuhan lembur',
                      style: AppTypography.label(colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _descriptionController,
                      onChanged: controller.updateDescription,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'Misalnya, antar Ibu Erica ke kantor',
                        errorText: state.hasAttemptedSave
                            ? controller.validate().descriptionError
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PickerField(
                      label: 'Tanggal',
                      value: DateTimeFormatter.fullDate(state.selectedDate),
                      icon: Icons.calendar_month_rounded,
                      onTap: () => _pickDate(controller, state.selectedDate),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TimeRangeFields(
                      startTime: _formatTimeOfDay(state.startTime),
                      endTime: _formatTimeOfDay(state.endTime),
                      onStartTap: () =>
                          _pickStartTime(controller, state.startTime),
                      onEndTap: () => _pickEndTime(controller, state.endTime),
                    ),
                    if (state.endsNextDay)
                      NextDayBanner(
                        label:
                            'Selesai ${DateTimeFormatter.endLabel(state.startAt, state.endAt)}',
                      ),
                    if (state.hasAttemptedSave &&
                        controller.validate().timeError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          controller.validate().timeError!,
                          style: AppTypography.bodySmall(colors.error),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Catatan tambahan',
                      style: AppTypography.label(colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _notesController,
                      onChanged: controller.updateNotes,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(hintText: 'Opsional'),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (state.previewResult != null)
                      OvertimeResultCard(result: state.previewResult!),
                    if (isEditing) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Dihitung dengan aturan yang berlaku saat catatan ini dibuat',
                        style: AppTypography.caption(colors.textSecondary),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: state.isSaving
                          ? null
                          : () => _handleSubmit(controller, state),
                      child: state.isSaving
                          ? const AppLoadingIndicator(size: 20)
                          : Text(
                              widget.fromActiveSession
                                  ? 'Selesai & simpan'
                                  : isEditing
                                  ? 'Simpan perubahan'
                                  : 'Simpan',
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

String _formatTimeOfDay(TimeOfDay time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
