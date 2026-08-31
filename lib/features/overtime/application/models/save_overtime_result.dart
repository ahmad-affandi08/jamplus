import '../../domain/entities/overtime_entry.dart';

sealed class SaveOvertimeResult {
  const SaveOvertimeResult();
}

class SaveOvertimeSaved extends SaveOvertimeResult {
  const SaveOvertimeSaved(this.entryId);

  final int entryId;
}

class SaveOvertimeOverlapFound extends SaveOvertimeResult {
  const SaveOvertimeOverlapFound(this.overlapping);

  final List<OvertimeEntry> overlapping;
}
