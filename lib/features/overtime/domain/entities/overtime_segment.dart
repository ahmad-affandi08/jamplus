import 'package:timezone/timezone.dart' as tz;

class OvertimeSegment {
  const OvertimeSegment({
    required this.startAt,
    required this.endAt,
    required this.minutes,
    required this.hourlyRate,
    required this.amountNumerator,
    required this.reason,
  });

  final tz.TZDateTime startAt;
  final tz.TZDateTime endAt;
  final int minutes;
  final int hourlyRate;
  final int amountNumerator;
  final String reason;

  bool get isPaid => hourlyRate > 0;
}
