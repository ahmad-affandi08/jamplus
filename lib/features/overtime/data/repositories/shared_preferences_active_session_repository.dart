import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/active_overtime_session.dart';
import '../../domain/repositories/active_session_repository.dart';

class SharedPreferencesActiveSessionRepository
    implements ActiveSessionRepository {
  const SharedPreferencesActiveSessionRepository();

  static const String _startAtKey = 'active_overtime_session_start_at_ms';
  static const String _descriptionKey = 'active_overtime_session_description';

  @override
  Future<ActiveOvertimeSession?> getActiveSession() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final int? startAtMs = prefs.getInt(_startAtKey);
      final String? description = prefs.getString(_descriptionKey);
      if (startAtMs == null || description == null) {
        return null;
      }
      return ActiveOvertimeSession(
        startAt: JakartaTime.fromEpochMillisUtc(startAtMs),
        description: description,
      );
    } catch (error) {
      throw DatabaseException(
        'Sesi lembur yang sedang berjalan belum dapat dimuat.',
        cause: error,
      );
    }
  }

  @override
  Future<void> startSession(ActiveOvertimeSession session) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        _startAtKey,
        JakartaTime.toEpochMillisUtc(session.startAt),
      );
      await prefs.setString(_descriptionKey, session.description);
    } catch (error) {
      throw DatabaseException('Lembur belum berhasil dimulai.', cause: error);
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_startAtKey);
      await prefs.remove(_descriptionKey);
    } catch (error) {
      throw DatabaseException(
        'Sesi lembur belum berhasil dihentikan.',
        cause: error,
      );
    }
  }
}
