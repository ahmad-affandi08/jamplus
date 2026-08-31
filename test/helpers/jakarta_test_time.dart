import 'package:jamplus/core/time/jakarta_time.dart';
import 'package:timezone/timezone.dart' as tz;

tz.TZDateTime jkt(
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
]) {
  JakartaTime.ensureInitialized();
  return JakartaTime.wallClock(
    year: year,
    month: month,
    day: day,
    hour: hour,
    minute: minute,
  );
}
