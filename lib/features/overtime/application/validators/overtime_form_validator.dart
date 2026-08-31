import 'package:timezone/timezone.dart' as tz;

import '../../domain/services/overtime_calculator.dart';

class OvertimeFormValidationResult {
  const OvertimeFormValidationResult({this.descriptionError, this.timeError});

  final String? descriptionError;
  final String? timeError;

  bool get isValid => descriptionError == null && timeError == null;
}

class OvertimeFormValidator {
  const OvertimeFormValidator();

  OvertimeFormValidationResult validate({
    required String description,
    required tz.TZDateTime startAt,
    required tz.TZDateTime endAt,
  }) {
    final String? descriptionError = description.trim().isEmpty
        ? 'Tulis kebutuhan lemburnya dulu.'
        : null;

    String? timeError;
    if (!endAt.isAfter(startAt)) {
      timeError = 'Jam selesai harus setelah jam mulai.';
    } else if (endAt.difference(startAt).inMinutes > maxOvertimeMinutes) {
      timeError = 'Satu catatan maksimal 24 jam. Pisahkan menjadi dua catatan.';
    }

    return OvertimeFormValidationResult(
      descriptionError: descriptionError,
      timeError: timeError,
    );
  }
}
