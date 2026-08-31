import '../../../../core/database/database_constants.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/rate_policy.dart';
import '../../domain/entities/rounding_mode.dart';

class RatePolicyMapper {
  const RatePolicyMapper();

  Map<String, Object?> toMap(
    RatePolicy policy, {
    required int createdAtMillis,
  }) {
    return {
      DatabaseConstants.columnName: policy.name,
      DatabaseConstants.columnNormalRate: policy.normalRate,
      DatabaseConstants.columnHighRate: policy.highRate,
      DatabaseConstants.columnWeekdayMorningStart: policy.weekdayMorningStart,
      DatabaseConstants.columnWeekdayMorningEnd: policy.weekdayMorningEnd,
      DatabaseConstants.columnWeekdayEveningStart: policy.weekdayEveningStart,
      DatabaseConstants.columnSaturdayStart: policy.saturdayStart,
      DatabaseConstants.columnHighRateStart: policy.highRateStart,
      DatabaseConstants.columnRoundingMode: policy.roundingMode.storageValue,
      DatabaseConstants.columnEffectiveFrom: JakartaTime.toEpochMillisUtc(
        policy.effectiveFrom,
      ),
      DatabaseConstants.columnIsActive: policy.isActive ? 1 : 0,
      DatabaseConstants.columnCreatedAt: createdAtMillis,
    };
  }

  RatePolicy fromMap(Map<String, Object?> map) {
    return RatePolicy(
      id: map[DatabaseConstants.columnId] as int?,
      name: map[DatabaseConstants.columnName]! as String,
      normalRate: map[DatabaseConstants.columnNormalRate]! as int,
      highRate: map[DatabaseConstants.columnHighRate]! as int,
      weekdayMorningStart:
          map[DatabaseConstants.columnWeekdayMorningStart]! as int,
      weekdayMorningEnd: map[DatabaseConstants.columnWeekdayMorningEnd]! as int,
      weekdayEveningStart:
          map[DatabaseConstants.columnWeekdayEveningStart]! as int,
      saturdayStart: map[DatabaseConstants.columnSaturdayStart]! as int,
      highRateStart: map[DatabaseConstants.columnHighRateStart]! as int,
      roundingMode: RoundingMode.fromStorageValue(
        map[DatabaseConstants.columnRoundingMode]! as String,
      ),
      effectiveFrom: JakartaTime.fromEpochMillisUtc(
        map[DatabaseConstants.columnEffectiveFrom]! as int,
      ),
      isActive: (map[DatabaseConstants.columnIsActive]! as int) == 1,
      createdAt: JakartaTime.fromEpochMillisUtc(
        map[DatabaseConstants.columnCreatedAt]! as int,
      ),
    );
  }
}
