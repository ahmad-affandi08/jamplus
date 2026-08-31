import 'package:timezone/timezone.dart' as tz;

import 'minute_range.dart';

class OvertimeRateReason {
  const OvertimeRateReason._();

  static const String weekdayMorning = 'Tarif pagi Senin–Jumat';
  static const String weekdayEvening = 'Tarif lembur sore Senin–Jumat';
  static const String weekdayNight = 'Tarif malam lanjutan Senin–Jumat';
  static const String saturdayEvening = 'Tarif lembur Sabtu';
  static const String saturdayNight = 'Tarif malam lanjutan Sabtu';
  static const String sunday = 'Tarif lembur Minggu';
  static const String unpaid = 'Di luar jam lembur yang dibayar';
}

class RateWindow {
  RateWindow({
    required this.range,
    required this.hourlyRate,
    required this.reason,
    required tz.TZDateTime referenceDay,
  }) : absoluteStart = range.absoluteStart(referenceDay),
       absoluteEnd = range.absoluteEnd(referenceDay);

  final MinuteRange range;
  final int hourlyRate;
  final String reason;
  final tz.TZDateTime absoluteStart;
  final tz.TZDateTime? absoluteEnd;

  bool covers(tz.TZDateTime segmentStart, tz.TZDateTime segmentEnd) {
    final bool startsAfterOrAtWindow = !segmentStart.isBefore(absoluteStart);
    final tz.TZDateTime? end = absoluteEnd;
    final bool endsWithinWindow = end == null || !segmentEnd.isAfter(end);
    return startsAfterOrAtWindow && endsWithinWindow;
  }
}
