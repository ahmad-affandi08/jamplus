import '../../domain/entities/active_overtime_session.dart';
import '../../domain/repositories/active_session_repository.dart';
import '../../../../core/time/app_clock.dart';

class StartOvertimeSession {
  const StartOvertimeSession({
    required ActiveSessionRepository repository,
    required AppClock clock,
  }) : _repository = repository,
       _clock = clock;

  final ActiveSessionRepository _repository;
  final AppClock _clock;

  Future<ActiveOvertimeSession> call(String description) async {
    final String trimmed = description.trim();
    if (trimmed.isEmpty) {
      throw StateError('Tulis kebutuhan lemburnya dulu.');
    }
    final ActiveOvertimeSession? existing = await _repository
        .getActiveSession();
    if (existing != null) {
      throw StateError('Sudah ada lembur yang sedang berjalan.');
    }
    final ActiveOvertimeSession session = ActiveOvertimeSession(
      startAt: _clock.now(),
      description: trimmed,
    );
    await _repository.startSession(session);
    return session;
  }
}
