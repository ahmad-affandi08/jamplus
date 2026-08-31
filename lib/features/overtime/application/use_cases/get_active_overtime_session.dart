import '../../domain/entities/active_overtime_session.dart';
import '../../domain/repositories/active_session_repository.dart';

class GetActiveOvertimeSession {
  const GetActiveOvertimeSession(this._repository);

  final ActiveSessionRepository _repository;

  Future<ActiveOvertimeSession?> call() {
    return _repository.getActiveSession();
  }
}
