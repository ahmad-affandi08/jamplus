import '../entities/active_overtime_session.dart';

abstract class ActiveSessionRepository {
  Future<ActiveOvertimeSession?> getActiveSession();

  Future<void> startSession(ActiveOvertimeSession session);

  Future<void> clearSession();
}
