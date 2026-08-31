import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class JakartaTime {
  const JakartaTime._();

  static const String locationName = 'Asia/Jakarta';

  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  static tz.Location get location => tz.getLocation(locationName);

  static tz.TZDateTime fromEpochMillisUtc(int epochMillisUtc) {
    return tz.TZDateTime.fromMillisecondsSinceEpoch(location, epochMillisUtc);
  }

  static int toEpochMillisUtc(tz.TZDateTime dateTime) {
    return dateTime.millisecondsSinceEpoch;
  }

  static tz.TZDateTime wallClock({
    required int year,
    required int month,
    required int day,
    int hour = 0,
    int minute = 0,
  }) {
    return tz.TZDateTime(location, year, month, day, hour, minute);
  }

  static tz.TZDateTime nowSystem() {
    return tz.TZDateTime.now(location);
  }

  static tz.TZDateTime startOfMonth(int year, int month) {
    return wallClock(year: year, month: month, day: 1);
  }

  static tz.TZDateTime startOfNextMonth(int year, int month) {
    if (month == 12) {
      return wallClock(year: year + 1, month: 1, day: 1);
    }
    return wallClock(year: year, month: month + 1, day: 1);
  }
}
