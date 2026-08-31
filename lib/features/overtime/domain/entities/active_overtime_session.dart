import 'package:timezone/timezone.dart' as tz;

class ActiveOvertimeSession {
  const ActiveOvertimeSession({
    required this.startAt,
    required this.description,
  });

  final tz.TZDateTime startAt;
  final String description;
}
