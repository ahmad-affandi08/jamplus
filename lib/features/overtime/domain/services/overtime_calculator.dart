import 'package:timezone/timezone.dart' as tz;

import '../../../settings/domain/entities/rate_policy.dart';
import '../entities/overtime_segment.dart';
import '../entities/overtime_summary.dart';
import '../value_objects/minute_range.dart';
import '../value_objects/money.dart';
import '../value_objects/rate_window.dart';
import 'overtime_calculation_exception.dart';
import 'overtime_calculation_result.dart';

const int maxOvertimeMinutes = 24 * 60;

class OvertimeCalculator {
  const OvertimeCalculator();

  OvertimeCalculationResult calculate({
    required tz.TZDateTime startAt,
    required tz.TZDateTime endAt,
    required RatePolicy policy,
  }) {
    if (!endAt.isAfter(startAt)) {
      throw const InvalidOvertimeRangeException(
        'Jam selesai harus setelah jam mulai.',
      );
    }

    final int actualMinutes = endAt.difference(startAt).inMinutes;
    if (actualMinutes > maxOvertimeMinutes) {
      throw const InvalidOvertimeRangeException(
        'Satu catatan maksimal 24 jam. Pisahkan menjadi dua catatan.',
      );
    }

    final List<RateWindow> windows = _buildWindows(startAt, policy);
    final List<tz.TZDateTime> boundaries = _collectBoundaries(
      startAt,
      endAt,
      windows,
    );

    final List<OvertimeSegment> segments = [];
    int paidMinutes = 0;
    int amountNumeratorSum = 0;

    for (int i = 0; i < boundaries.length - 1; i++) {
      final tz.TZDateTime segmentStart = boundaries[i];
      final tz.TZDateTime segmentEnd = boundaries[i + 1];
      final int minutes = segmentEnd.difference(segmentStart).inMinutes;
      if (minutes <= 0) {
        continue;
      }

      final RateWindow? window = _findCoveringWindow(
        windows,
        segmentStart,
        segmentEnd,
      );
      final int hourlyRate = window?.hourlyRate ?? 0;
      final String reason = window?.reason ?? OvertimeRateReason.unpaid;
      final int amountNumerator = minutes * hourlyRate;

      segments.add(
        OvertimeSegment(
          startAt: segmentStart,
          endAt: segmentEnd,
          minutes: minutes,
          hourlyRate: hourlyRate,
          amountNumerator: amountNumerator,
          reason: reason,
        ),
      );

      if (hourlyRate > 0) {
        paidMinutes += minutes;
        amountNumeratorSum += amountNumerator;
      }
    }

    final int totalAmount = _roundToNearestRupiah(amountNumeratorSum);

    return OvertimeCalculationResult(
      summary: OvertimeSummary(
        actualMinutes: actualMinutes,
        paidMinutes: paidMinutes,
        unpaidMinutes: actualMinutes - paidMinutes,
        totalAmount: Money(totalAmount),
      ),
      segments: segments,
    );
  }

  List<RateWindow> _buildWindows(tz.TZDateTime sessionDay, RatePolicy policy) {
    final int weekday = sessionDay.weekday;

    if (weekday == DateTime.sunday) {
      return [
        RateWindow(
          range: const MinuteRange(startMinute: 0),
          hourlyRate: policy.highRate,
          reason: OvertimeRateReason.sunday,
          referenceDay: sessionDay,
        ),
      ];
    }

    if (weekday == DateTime.saturday) {
      return [
        RateWindow(
          range: MinuteRange(
            startMinute: policy.saturdayStart,
            endMinute: policy.highRateStart,
          ),
          hourlyRate: policy.normalRate,
          reason: OvertimeRateReason.saturdayEvening,
          referenceDay: sessionDay,
        ),
        RateWindow(
          range: MinuteRange(startMinute: policy.highRateStart),
          hourlyRate: policy.highRate,
          reason: OvertimeRateReason.saturdayNight,
          referenceDay: sessionDay,
        ),
      ];
    }

    return [
      RateWindow(
        range: MinuteRange(
          startMinute: policy.weekdayMorningStart,
          endMinute: policy.weekdayMorningEnd,
        ),
        hourlyRate: policy.highRate,
        reason: OvertimeRateReason.weekdayMorning,
        referenceDay: sessionDay,
      ),
      RateWindow(
        range: MinuteRange(
          startMinute: policy.weekdayEveningStart,
          endMinute: policy.highRateStart,
        ),
        hourlyRate: policy.normalRate,
        reason: OvertimeRateReason.weekdayEvening,
        referenceDay: sessionDay,
      ),
      RateWindow(
        range: MinuteRange(startMinute: policy.highRateStart),
        hourlyRate: policy.highRate,
        reason: OvertimeRateReason.weekdayNight,
        referenceDay: sessionDay,
      ),
    ];
  }

  List<tz.TZDateTime> _collectBoundaries(
    tz.TZDateTime startAt,
    tz.TZDateTime endAt,
    List<RateWindow> windows,
  ) {
    final Set<tz.TZDateTime> boundaries = {startAt, endAt};
    for (final RateWindow window in windows) {
      if (window.absoluteStart.isAfter(startAt) &&
          window.absoluteStart.isBefore(endAt)) {
        boundaries.add(window.absoluteStart);
      }
      final tz.TZDateTime? windowEnd = window.absoluteEnd;
      if (windowEnd != null &&
          windowEnd.isAfter(startAt) &&
          windowEnd.isBefore(endAt)) {
        boundaries.add(windowEnd);
      }
    }
    final List<tz.TZDateTime> sorted = boundaries.toList()
      ..sort((tz.TZDateTime a, tz.TZDateTime b) => a.compareTo(b));
    return sorted;
  }

  RateWindow? _findCoveringWindow(
    List<RateWindow> windows,
    tz.TZDateTime segmentStart,
    tz.TZDateTime segmentEnd,
  ) {
    for (final RateWindow window in windows) {
      if (window.covers(segmentStart, segmentEnd)) {
        return window;
      }
    }
    return null;
  }

  int _roundToNearestRupiah(int amountNumerator) {
    return (amountNumerator / 60).round();
  }
}
