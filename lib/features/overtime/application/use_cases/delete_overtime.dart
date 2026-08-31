import '../../domain/repositories/overtime_repository.dart';

class DeleteOvertime {
  const DeleteOvertime(this._repository);

  final OvertimeRepository _repository;

  Future<void> call(int id) {
    return _repository.delete(id);
  }
}
