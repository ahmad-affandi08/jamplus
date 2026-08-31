import 'package:timezone/timezone.dart' as tz;

import '../entities/overtime_entry.dart';

abstract class OvertimeRepository {
  Future<List<OvertimeEntry>> getEntriesInRange({
    required tz.TZDateTime startInclusive,
    required tz.TZDateTime endExclusive,
    String? searchQuery,
    bool includeSegments = false,
  });

  Future<List<OvertimeEntry>> getRecent({int limit = 5});

  Future<OvertimeEntry?> getById(int id);

  Future<int> save(OvertimeEntry entry);

  Future<void> delete(int id);

  Future<List<OvertimeEntry>> findOverlapping({
    required tz.TZDateTime startAt,
    required tz.TZDateTime endAt,
    int? excludeId,
  });

  Future<Map<int, int>> getPaidMinutesByRate({
    required tz.TZDateTime startInclusive,
    required tz.TZDateTime endExclusive,
  });
}
