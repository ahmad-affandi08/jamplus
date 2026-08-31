import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../core/time/app_clock.dart';
import '../../application/models/settings_form_state.dart';
import '../../application/use_cases/get_active_rate_policy.dart';
import '../../application/use_cases/reset_rate_policy.dart';
import '../../application/use_cases/save_rate_policy.dart';
import '../../domain/entities/rate_policy.dart';

final StateNotifierProvider<SettingsController, SettingsFormState>
settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsFormState>((Ref ref) {
      return SettingsController(
        clock: ref.watch(appClockProvider),
        getActivePolicy: ref.watch(getActiveRatePolicyProvider),
        saveRatePolicy: ref.watch(saveRatePolicyProvider),
        resetRatePolicy: ref.watch(resetRatePolicyProvider),
      );
    });

class SettingsController extends StateNotifier<SettingsFormState> {
  SettingsController({
    required AppClock clock,
    required GetActiveRatePolicy getActivePolicy,
    required SaveRatePolicy saveRatePolicy,
    required ResetRatePolicy resetRatePolicy,
  }) : _clock = clock,
       _getActivePolicy = getActivePolicy,
       _saveRatePolicy = saveRatePolicy,
       _resetRatePolicy = resetRatePolicy,
       super(const SettingsFormState()) {
    unawaited(_load());
  }

  final AppClock _clock;
  final GetActiveRatePolicy _getActivePolicy;
  final SaveRatePolicy _saveRatePolicy;
  final ResetRatePolicy _resetRatePolicy;

  Future<void> _load() async {
    try {
      final RatePolicy policy = await _getActivePolicy();
      if (!mounted) {
        return;
      }
      state = state.copyWith(isLoading: false, policy: policy);
    } catch (_) {
      if (!mounted) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Kebijakan tarif belum dapat dimuat.',
      );
    }
  }

  void _updateDraft(RatePolicy Function(RatePolicy current) transform) {
    final RatePolicy? current = state.policy;
    if (current == null) {
      return;
    }
    state = state.copyWith(policy: transform(current), clearErrorMessage: true);
  }

  void updateNormalRate(int value) {
    _updateDraft((RatePolicy p) => p.copyWith(normalRate: value));
  }

  void updateHighRate(int value) {
    _updateDraft((RatePolicy p) => p.copyWith(highRate: value));
  }

  void updateWeekdayMorningStart(int minuteOfDay) {
    _updateDraft(
      (RatePolicy p) => p.copyWith(weekdayMorningStart: minuteOfDay),
    );
  }

  void updateWeekdayMorningEnd(int minuteOfDay) {
    _updateDraft((RatePolicy p) => p.copyWith(weekdayMorningEnd: minuteOfDay));
  }

  void updateWeekdayEveningStart(int minuteOfDay) {
    _updateDraft(
      (RatePolicy p) => p.copyWith(weekdayEveningStart: minuteOfDay),
    );
  }

  void updateSaturdayStart(int minuteOfDay) {
    _updateDraft((RatePolicy p) => p.copyWith(saturdayStart: minuteOfDay));
  }

  void updateHighRateStart(int minuteOfDay) {
    _updateDraft((RatePolicy p) => p.copyWith(highRateStart: minuteOfDay));
  }

  Future<bool> save() async {
    final RatePolicy? draft = state.policy;
    if (draft == null) {
      return false;
    }
    state = state.copyWith(isSaving: true, clearErrorMessage: true);
    try {
      final RatePolicy saved = await _saveRatePolicy(
        draft.copyWith(effectiveFrom: _clock.now()),
      );
      if (!mounted) {
        return false;
      }
      state = state.copyWith(
        isSaving: false,
        policy: saved,
        saveVersion: state.saveVersion + 1,
      );
      return true;
    } catch (error) {
      if (!mounted) {
        return false;
      }
      state = state.copyWith(
        isSaving: false,
        errorMessage: error is StateError
            ? error.message
            : 'Aturan tarif belum berhasil disimpan.',
      );
      return false;
    }
  }

  Future<void> resetToDefault() async {
    state = state.copyWith(isSaving: true, clearErrorMessage: true);
    try {
      final RatePolicy defaults = await _resetRatePolicy();
      if (!mounted) {
        return;
      }
      state = state.copyWith(
        isSaving: false,
        policy: defaults,
        saveVersion: state.saveVersion + 1,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Aturan tarif belum berhasil dikembalikan.',
      );
    }
  }
}
