import 'package:jamplus/features/settings/domain/entities/rate_policy.dart';

import '../helpers/jakarta_test_time.dart';

RatePolicy defaultRatePolicy() {
  return RatePolicy.builtIn(effectiveFrom: jkt(2020, 1, 1));
}
