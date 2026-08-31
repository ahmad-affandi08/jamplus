import 'package:timezone/timezone.dart' as tz;

import '../../domain/repositories/overtime_repository.dart';
import '../../domain/entities/overtime_entry.dart';
import '../models/save_overtime_result.dart';
import '../validators/overtime_form_validator.dart';
import 'calculate_overtime.dart';
import 'resolve_overtime_policy.dart';

class SaveOvertimeParams {
  const SaveOvertimeParams({
    this.id,
    required this.description,
    this.notes,
    required this.startAt,
    required this.endAt,
    this.allowOverlap = false,
  });

  final int? id;
  final String description;
  final String? notes;
  final tz.TZDateTime startAt;
  final tz.TZDateTime endAt;
  final bool allowOverlap;
}

class SaveOvertime {
  const SaveOvertime({
    required OvertimeRepository repository,
    required ResolveOvertimePolicy resolvePolicy,
    required CalculateOvertime calculate,
    OvertimeFormValidator validator = const OvertimeFormValidator(),
  }) : _repository = repository,
       _resolvePolicy = resolvePolicy,
       _calculate = calculate,
       _validator = validator;

  final OvertimeRepository _repository;
  final ResolveOvertimePolicy _resolvePolicy;
  final CalculateOvertime _calculate;
  final OvertimeFormValidator _validator;

  Future<SaveOvertimeResult> call(SaveOvertimeParams params) async {
    final OvertimeFormValidationResult validation = _validator.validate(
      description: params.description,
      startAt: params.startAt,
      endAt: params.endAt,
    );
    if (!validation.isValid) {
      throw StateError(
        validation.descriptionError ??
            validation.timeError ??
            'Data tidak valid.',
      );
    }

    if (!params.allowOverlap) {
      final List<OvertimeEntry> overlapping = await _repository.findOverlapping(
        startAt: params.startAt,
        endAt: params.endAt,
        excludeId: params.id,
      );
      if (overlapping.isNotEmpty) {
        return SaveOvertimeOverlapFound(overlapping);
      }
    }

    final policy = await _resolvePolicy(existingEntryId: params.id);
    final result = _calculate(
      startAt: params.startAt,
      endAt: params.endAt,
      policy: policy,
    );

    final OvertimeEntry entry = OvertimeEntry(
      id: params.id,
      startAt: params.startAt,
      endAt: params.endAt,
      description: params.description.trim(),
      notes: params.notes?.trim().isEmpty ?? true ? null : params.notes!.trim(),
      summary: result.summary,
      segments: result.segments,
      policyId: policy.id!,
    );

    final int savedId = await _repository.save(entry);
    return SaveOvertimeSaved(savedId);
  }
}
