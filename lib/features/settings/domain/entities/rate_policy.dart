import 'package:timezone/timezone.dart' as tz;

import 'rounding_mode.dart';

class RatePolicy {
  RatePolicy({
    this.id,
    required this.name,
    required this.normalRate,
    required this.highRate,
    required this.weekdayMorningStart,
    required this.weekdayMorningEnd,
    required this.weekdayEveningStart,
    required this.saturdayStart,
    required this.highRateStart,
    required this.roundingMode,
    required this.effectiveFrom,
    required this.isActive,
    this.createdAt,
  });

  final int? id;
  final String name;
  final int normalRate;
  final int highRate;
  final int weekdayMorningStart;
  final int weekdayMorningEnd;
  final int weekdayEveningStart;
  final int saturdayStart;
  final int highRateStart;
  final RoundingMode roundingMode;
  final tz.TZDateTime effectiveFrom;
  final bool isActive;
  final tz.TZDateTime? createdAt;

  static RatePolicy builtIn({required tz.TZDateTime effectiveFrom}) {
    return RatePolicy(
      name: 'Kebijakan bawaan',
      normalRate: 20000,
      highRate: 25000,
      weekdayMorningStart: 6 * 60,
      weekdayMorningEnd: 8 * 60,
      weekdayEveningStart: 17 * 60 + 30,
      saturdayStart: 14 * 60,
      highRateStart: 23 * 60,
      roundingMode: RoundingMode.nearestRupiah,
      effectiveFrom: effectiveFrom,
      isActive: true,
    );
  }

  RatePolicy copyWith({
    int? id,
    String? name,
    int? normalRate,
    int? highRate,
    int? weekdayMorningStart,
    int? weekdayMorningEnd,
    int? weekdayEveningStart,
    int? saturdayStart,
    int? highRateStart,
    RoundingMode? roundingMode,
    tz.TZDateTime? effectiveFrom,
    bool? isActive,
    tz.TZDateTime? createdAt,
  }) {
    return RatePolicy(
      id: id ?? this.id,
      name: name ?? this.name,
      normalRate: normalRate ?? this.normalRate,
      highRate: highRate ?? this.highRate,
      weekdayMorningStart: weekdayMorningStart ?? this.weekdayMorningStart,
      weekdayMorningEnd: weekdayMorningEnd ?? this.weekdayMorningEnd,
      weekdayEveningStart: weekdayEveningStart ?? this.weekdayEveningStart,
      saturdayStart: saturdayStart ?? this.saturdayStart,
      highRateStart: highRateStart ?? this.highRateStart,
      roundingMode: roundingMode ?? this.roundingMode,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
