import 'package:timezone/timezone.dart' as tz;

import 'jakarta_time.dart';

abstract class AppClock {
  tz.TZDateTime now();
}

class SystemAppClock implements AppClock {
  const SystemAppClock();

  @override
  tz.TZDateTime now() {
    return JakartaTime.nowSystem();
  }
}

class FixedAppClock implements AppClock {
  const FixedAppClock(this.fixedNow);

  final tz.TZDateTime fixedNow;

  @override
  tz.TZDateTime now() {
    return fixedNow;
  }
}
