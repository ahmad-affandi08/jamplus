import 'package:intl/intl.dart';

class DateTimeFormatter {
  const DateTimeFormatter._();

  static final DateFormat _fullDate = DateFormat('EEEE, d MMMM y', 'id_ID');
  static final DateFormat _shortDate = DateFormat('d MMM y', 'id_ID');
  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _month = DateFormat('MMMM y', 'id_ID');

  static String fullDate(DateTime date) {
    return _fullDate.format(date);
  }

  static String shortDate(DateTime date) {
    return _shortDate.format(date);
  }

  static String time(DateTime date) {
    return _time.format(date);
  }

  static String month(DateTime date) {
    return _month.format(date);
  }

  static bool isNextDay(DateTime start, DateTime end) {
    final DateTime startDay = DateTime(start.year, start.month, start.day);
    final DateTime endDay = DateTime(end.year, end.month, end.day);
    return endDay.isAfter(startDay);
  }

  static String timeRange(DateTime start, DateTime end) {
    final String startTime = time(start);
    final String endTime = time(end);
    if (isNextDay(start, end)) {
      return '$startTime–$endTime besok';
    }
    return '$startTime–$endTime';
  }

  static String endLabel(DateTime start, DateTime end) {
    if (isNextDay(start, end)) {
      return '${fullDate(end)}, ${time(end)} (besok)';
    }
    return '${fullDate(end)}, ${time(end)}';
  }
}
