import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/time/jakarta_time.dart';
import '../../../settings/domain/entities/rate_policy.dart';
import '../../domain/entities/overtime_entry.dart';
import '../../domain/services/overtime_calculation_result.dart';

class OvertimeFormState {
  const OvertimeFormState({
    this.entryId,
    this.isFromActiveSession = false,
    this.description = '',
    this.notes = '',
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
    this.policy,
    this.previewResult,
    this.isLoadingInitial = false,
    this.isSaving = false,
    this.hasAttemptedSave = false,
    this.loadError,
    this.saveError,
    this.overlapWarning,
    this.didSave = false,
  });

  final int? entryId;
  final bool isFromActiveSession;
  final String description;
  final String notes;
  final DateTime selectedDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final RatePolicy? policy;
  final OvertimeCalculationResult? previewResult;
  final bool isLoadingInitial;
  final bool isSaving;
  final bool hasAttemptedSave;
  final String? loadError;
  final String? saveError;
  final List<OvertimeEntry>? overlapWarning;
  final bool didSave;

  bool get isEditing => entryId != null;

  tz.TZDateTime get startAt {
    return JakartaTime.wallClock(
      year: selectedDate.year,
      month: selectedDate.month,
      day: selectedDate.day,
      hour: startTime.hour,
      minute: startTime.minute,
    );
  }

  tz.TZDateTime get endAt {
    final bool crossesMidnight =
        endTime.hour < startTime.hour ||
        (endTime.hour == startTime.hour && endTime.minute <= startTime.minute);
    final DateTime endDate = crossesMidnight
        ? selectedDate.add(const Duration(days: 1))
        : selectedDate;
    return JakartaTime.wallClock(
      year: endDate.year,
      month: endDate.month,
      day: endDate.day,
      hour: endTime.hour,
      minute: endTime.minute,
    );
  }

  bool get endsNextDay {
    return endAt.year != startAt.year ||
        endAt.month != startAt.month ||
        endAt.day != startAt.day;
  }

  OvertimeFormState copyWith({
    String? description,
    String? notes,
    DateTime? selectedDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    RatePolicy? policy,
    OvertimeCalculationResult? previewResult,
    bool? isLoadingInitial,
    bool? isSaving,
    bool? hasAttemptedSave,
    String? loadError,
    bool clearLoadError = false,
    String? saveError,
    bool clearSaveError = false,
    List<OvertimeEntry>? overlapWarning,
    bool clearOverlapWarning = false,
    bool clearPreviewResult = false,
    bool? didSave,
  }) {
    return OvertimeFormState(
      entryId: entryId,
      isFromActiveSession: isFromActiveSession,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      selectedDate: selectedDate ?? this.selectedDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      policy: policy ?? this.policy,
      previewResult: clearPreviewResult
          ? null
          : previewResult ?? this.previewResult,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isSaving: isSaving ?? this.isSaving,
      hasAttemptedSave: hasAttemptedSave ?? this.hasAttemptedSave,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      saveError: clearSaveError ? null : saveError ?? this.saveError,
      overlapWarning: clearOverlapWarning
          ? null
          : overlapWarning ?? this.overlapWarning,
      didSave: didSave ?? this.didSave,
    );
  }
}
