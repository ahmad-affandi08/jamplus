import 'package:timezone/timezone.dart' as tz;

class MinuteRange {
  const MinuteRange({required this.startMinute, this.endMinute})
    : assert(
        startMinute >= 0 && startMinute < 24 * 60,
        'startMinute harus berada dalam satu hari',
      ),
      assert(
        endMinute == null || endMinute > startMinute,
        'endMinute harus setelah startMinute',
      );

  final int startMinute;
  final int? endMinute;

  tz.TZDateTime absoluteStart(tz.TZDateTime referenceDay) {
    return _atMinute(referenceDay, startMinute);
  }

  tz.TZDateTime? absoluteEnd(tz.TZDateTime referenceDay) {
    final int? end = endMinute;
    if (end == null) {
      return null;
    }
    return _atMinute(referenceDay, end);
  }

  static tz.TZDateTime _atMinute(tz.TZDateTime referenceDay, int minuteOfDay) {
    return tz.TZDateTime(
      referenceDay.location,
      referenceDay.year,
      referenceDay.month,
      referenceDay.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
  }
}
