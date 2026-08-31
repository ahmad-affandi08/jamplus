import '../../domain/repositories/active_session_repository.dart';

class CancelOvertimeSession {
  const CancelOvertimeSession(this._repository);

  final ActiveSessionRepository _repository;

  Future<void> call() {
    return _repository.clearSession();
  }
}
