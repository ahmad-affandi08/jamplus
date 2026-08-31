class DatabaseConstants {
  const DatabaseConstants._();

  static const String databaseFileName = 'jamplus.db';
  static const int databaseVersion = 1;

  static const String tableOvertimeEntries = 'overtime_entries';
  static const String tableOvertimeSegments = 'overtime_segments';
  static const String tableRatePolicies = 'rate_policies';

  static const String columnId = 'id';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String columnStartAt = 'start_at';
  static const String columnEndAt = 'end_at';
  static const String columnTimezoneId = 'timezone_id';
  static const String columnDescription = 'description';
  static const String columnNotes = 'notes';
  static const String columnActualMinutes = 'actual_minutes';
  static const String columnPaidMinutes = 'paid_minutes';
  static const String columnUnpaidMinutes = 'unpaid_minutes';
  static const String columnTotalAmount = 'total_amount';
  static const String columnPolicyId = 'policy_id';

  static const String columnEntryId = 'entry_id';
  static const String columnSegmentStartAt = 'segment_start_at';
  static const String columnSegmentEndAt = 'segment_end_at';
  static const String columnMinutes = 'minutes';
  static const String columnHourlyRate = 'hourly_rate';
  static const String columnAmountNumerator = 'amount_numerator';
  static const String columnReason = 'reason';

  static const String columnName = 'name';
  static const String columnNormalRate = 'normal_rate';
  static const String columnHighRate = 'high_rate';
  static const String columnWeekdayMorningStart = 'weekday_morning_start';
  static const String columnWeekdayMorningEnd = 'weekday_morning_end';
  static const String columnWeekdayEveningStart = 'weekday_evening_start';
  static const String columnSaturdayStart = 'saturday_start';
  static const String columnHighRateStart = 'high_rate_start';
  static const String columnRoundingMode = 'rounding_mode';
  static const String columnEffectiveFrom = 'effective_from';
  static const String columnIsActive = 'is_active';
}
