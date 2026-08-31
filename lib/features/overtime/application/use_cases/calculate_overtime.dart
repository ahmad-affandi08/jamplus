import 'package:timezone/timezone.dart' as tz;

import '../../../settings/domain/entities/rate_policy.dart';
import '../../domain/services/overtime_calculation_result.dart';
import '../../domain/services/overtime_calculator.dart';

class CalculateOvertime {
  const CalculateOvertime({
    OvertimeCalculator calculator = const OvertimeCalculator(),
  }) : _calculator = calculator;

  final OvertimeCalculator _calculator;

  OvertimeCalculationResult call({
    required tz.TZDateTime startAt,
    required tz.TZDateTime endAt,
    required RatePolicy policy,
  }) {
    return _calculator.calculate(
      startAt: startAt,
      endAt: endAt,
      policy: policy,
    );
  }
}
