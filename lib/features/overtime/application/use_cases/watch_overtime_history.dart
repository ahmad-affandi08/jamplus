import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/overtime_entry.dart';
import '../../domain/repositories/overtime_repository.dart';

class WatchOvertimeHistory {
  const WatchOvertimeHistory(this._repository);

  final OvertimeRepository _repository;

  Future<List<OvertimeEntry>> call({
    required tz.TZDateTime monthStart,
    required tz.TZDateTime monthEndExclusive,
    String? searchQuery,
  }) {
    return _repository.getEntriesInRange(
      startInclusive: monthStart,
      endExclusive: monthEndExclusive,
      searchQuery: searchQuery,
    );
  }
}
