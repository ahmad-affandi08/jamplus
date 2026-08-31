import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/features/overtime/data/repositories/shared_preferences_active_session_repository.dart';
import 'package:jamplus/features/overtime/domain/entities/active_overtime_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/jakarta_test_time.dart';

void main() {
  const SharedPreferencesActiveSessionRepository repository =
      SharedPreferencesActiveSessionRepository();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('tidak ada sesi aktif secara bawaan', () async {
    expect(await repository.getActiveSession(), isNull);
  });

  test('menyimpan dan membaca kembali sesi yang dimulai', () async {
    final ActiveOvertimeSession session = ActiveOvertimeSession(
      startAt: jkt(2026, 8, 10, 17, 30),
      description: 'Antar Ibu Erica ke kantor',
    );

    await repository.startSession(session);
    final ActiveOvertimeSession? loaded = await repository.getActiveSession();

    expect(loaded, isNotNull);
    expect(loaded!.startAt, session.startAt);
    expect(loaded.description, session.description);
  });

  test('sesi tetap terbaca setelah instance repository baru dibuat', () async {
    await repository.startSession(
      ActiveOvertimeSession(
        startAt: jkt(2026, 8, 10, 6, 0),
        description: 'Lembur pagi',
      ),
    );

    const SharedPreferencesActiveSessionRepository freshRepository =
        SharedPreferencesActiveSessionRepository();
    final ActiveOvertimeSession? loaded = await freshRepository
        .getActiveSession();

    expect(loaded, isNotNull);
    expect(loaded!.description, 'Lembur pagi');
  });

  test('clearSession menghapus sesi yang tersimpan', () async {
    await repository.startSession(
      ActiveOvertimeSession(
        startAt: jkt(2026, 8, 10, 17, 30),
        description: 'Antar Ibu Erica ke kantor',
      ),
    );
    await repository.clearSession();

    expect(await repository.getActiveSession(), isNull);
  });
}
