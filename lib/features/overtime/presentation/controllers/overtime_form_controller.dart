import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../app/dependencies.dart';
import '../../../../core/time/app_clock.dart';
import '../../application/models/overtime_form_args.dart';
import '../../application/models/overtime_form_data.dart';
import '../../application/models/save_overtime_result.dart';
import '../../application/use_cases/calculate_overtime.dart';
import '../../application/use_cases/get_active_overtime_session.dart';
import '../../application/use_cases/get_overtime_detail.dart';
import '../../application/use_cases/resolve_overtime_policy.dart';
import '../../application/use_cases/save_overtime.dart';
import '../../application/validators/overtime_form_validator.dart';
import '../../domain/entities/active_overtime_session.dart';
import '../../domain/entities/overtime_entry.dart';
import '../../domain/services/overtime_calculation_exception.dart';

final StateNotifierProviderFamily<
  OvertimeFormController,
  OvertimeFormState,
  OvertimeFormArgs
>
overtimeFormControllerProvider =
    StateNotifierProvider.family<
      OvertimeFormController,
      OvertimeFormState,
      OvertimeFormArgs
    >((Ref ref, OvertimeFormArgs args) {
      return OvertimeFormController(
        args: args,
        clock: ref.watch(appClockProvider),
        resolvePolicy: ref.watch(resolveOvertimePolicyProvider),
        calculate: ref.watch(calculateOvertimeProvider),
        saveOvertime: ref.watch(saveOvertimeProvider),
        getDetail: ref.watch(getOvertimeDetailProvider),
        getActiveSession: ref.watch(getActiveOvertimeSessionProvider),
      );
    });

class OvertimeFormController extends StateNotifier<OvertimeFormState> {
  OvertimeFormController({
    required this.args,
    required AppClock clock,
    required ResolveOvertimePolicy resolvePolicy,
    required CalculateOvertime calculate,
    required SaveOvertime saveOvertime,
    required GetOvertimeDetail getDetail,
    required GetActiveOvertimeSession getActiveSession,
  }) : _clock = clock,
       _resolvePolicy = resolvePolicy,
       _calculate = calculate,
       _saveOvertime = saveOvertime,
       _getDetail = getDetail,
       _getActiveSession = getActiveSession,
       super(_initialState(args, clock)) {
    unawaited(_bootstrap());
  }

  final OvertimeFormArgs args;
  final AppClock _clock;
  final ResolveOvertimePolicy _resolvePolicy;
  final CalculateOvertime _calculate;
  final SaveOvertime _saveOvertime;
  final GetOvertimeDetail _getDetail;
  final GetActiveOvertimeSession _getActiveSession;

  int? get entryId => args.entryId;

  static OvertimeFormState _initialState(
    OvertimeFormArgs args,
    AppClock clock,
  ) {
    final DateTime now = clock.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final TimeOfDay suggested =
        _suggestedStartTime(today.weekday) ??
        TimeOfDay(hour: now.hour, minute: now.minute);
    return OvertimeFormState(
      entryId: args.entryId,
      isFromActiveSession: args.fromActiveSession,
      selectedDate: today,
      startTime: suggested,
      endTime: suggested,
      isLoadingInitial: args.entryId != null || args.fromActiveSession,
    );
  }

  static TimeOfDay? _suggestedStartTime(int weekday) {
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      return const TimeOfDay(hour: 17, minute: 30);
    }
    if (weekday == DateTime.saturday) {
      return const TimeOfDay(hour: 14, minute: 0);
    }
    return null;
  }

  Future<void> _bootstrap() async {
    if (args.entryId != null) {
      await _bootstrapFromExistingEntry(args.entryId!);
    } else if (args.fromActiveSession) {
      await _bootstrapFromActiveSession();
    }
    await _resolvePreviewPolicy();
  }

  Future<void> _bootstrapFromExistingEntry(int entryId) async {
    try {
      final OvertimeEntry? entry = await _getDetail(entryId);
      if (!mounted) {
        return;
      }
      if (entry == null) {
        state = state.copyWith(
          isLoadingInitial: false,
          loadError: 'Catatan tidak ditemukan.',
        );
        return;
      }
      state = state.copyWith(
        description: entry.description,
        notes: entry.notes ?? '',
        selectedDate: DateTime(
          entry.startAt.year,
          entry.startAt.month,
          entry.startAt.day,
        ),
        startTime: TimeOfDay(
          hour: entry.startAt.hour,
          minute: entry.startAt.minute,
        ),
        endTime: TimeOfDay(hour: entry.endAt.hour, minute: entry.endAt.minute),
        isLoadingInitial: false,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      state = state.copyWith(
        isLoadingInitial: false,
        loadError: 'Catatan belum dapat dibuka.',
      );
    }
  }

  Future<void> _bootstrapFromActiveSession() async {
    try {
      final ActiveOvertimeSession? session = await _getActiveSession();
      if (!mounted) {
        return;
      }
      if (session == null) {
        state = state.copyWith(
          isLoadingInitial: false,
          loadError: 'Sesi lembur yang sedang berjalan tidak ditemukan.',
        );
        return;
      }
      final tz.TZDateTime finishedAt = _clock.now();
      state = state.copyWith(
        description: session.description,
        selectedDate: DateTime(
          session.startAt.year,
          session.startAt.month,
          session.startAt.day,
        ),
        startTime: TimeOfDay(
          hour: session.startAt.hour,
          minute: session.startAt.minute,
        ),
        endTime: TimeOfDay(hour: finishedAt.hour, minute: finishedAt.minute),
        isLoadingInitial: false,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      state = state.copyWith(
        isLoadingInitial: false,
        loadError: 'Sesi lembur belum dapat dimuat.',
      );
    }
  }

  Future<void> _resolvePreviewPolicy() async {
    final policy = await _resolvePolicy(existingEntryId: args.entryId);
    if (!mounted) {
      return;
    }
    state = state.copyWith(policy: policy);
    _recomputePreview();
  }

  void _recomputePreview() {
    final policy = state.policy;
    if (policy == null) {
      return;
    }
    try {
      final result = _calculate(
        startAt: state.startAt,
        endAt: state.endAt,
        policy: policy,
      );
      state = state.copyWith(previewResult: result);
    } on InvalidOvertimeRangeException {
      state = state.copyWith(clearPreviewResult: true);
    }
  }

  void updateDescription(String value) {
    state = state.copyWith(description: value);
  }

  void updateNotes(String value) {
    state = state.copyWith(notes: value);
  }

  void updateDate(DateTime date) {
    state = state.copyWith(
      selectedDate: DateTime(date.year, date.month, date.day),
    );
    _recomputePreview();
  }

  void updateStartTime(TimeOfDay time) {
    state = state.copyWith(startTime: time);
    _recomputePreview();
  }

  void updateEndTime(TimeOfDay time) {
    state = state.copyWith(endTime: time);
    _recomputePreview();
  }

  OvertimeFormValidationResult validate() {
    return const OvertimeFormValidator().validate(
      description: state.description,
      startAt: state.startAt,
      endAt: state.endAt,
    );
  }

  void dismissOverlapWarning() {
    state = state.copyWith(clearOverlapWarning: true);
  }

  Future<bool> submit({bool allowOverlap = false}) async {
    state = state.copyWith(
      hasAttemptedSave: true,
      clearSaveError: true,
      clearOverlapWarning: true,
    );
    if (!validate().isValid) {
      return false;
    }

    state = state.copyWith(isSaving: true);
    try {
      final SaveOvertimeResult result = await _saveOvertime(
        SaveOvertimeParams(
          id: args.entryId,
          description: state.description,
          notes: state.notes,
          startAt: state.startAt,
          endAt: state.endAt,
          allowOverlap: allowOverlap,
        ),
      );
      if (!mounted) {
        return false;
      }
      if (result is SaveOvertimeOverlapFound) {
        state = state.copyWith(
          isSaving: false,
          overlapWarning: result.overlapping,
        );
        return false;
      }
      state = state.copyWith(isSaving: false, didSave: true);
      return true;
    } catch (_) {
      if (!mounted) {
        return false;
      }
      state = state.copyWith(
        isSaving: false,
        saveError:
            'Catatan belum berhasil disimpan. Data yang kamu isi masih ada, '
            'silakan coba lagi.',
      );
      return false;
    }
  }
}
