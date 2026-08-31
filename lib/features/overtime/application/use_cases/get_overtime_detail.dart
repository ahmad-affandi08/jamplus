import '../../domain/entities/overtime_entry.dart';
import '../../domain/repositories/overtime_repository.dart';

class GetOvertimeDetail {
  const GetOvertimeDetail(this._repository);

  final OvertimeRepository _repository;

  Future<OvertimeEntry?> call(int id) {
    return _repository.getById(id);
  }
}
