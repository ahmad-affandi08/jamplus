import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/core/time/app_clock.dart';
import 'package:jamplus/features/overtime/application/use_cases/start_overtime_session.dart';
import 'package:jamplus/features/overtime/domain/entities/active_overtime_session.dart';
import 'package:jamplus/features/overtime/domain/repositories/active_session_repository.dart';

import '../../../helpers/jakarta_test_time.dart';

class _FakeActiveSessionRepository implements ActiveSessionRepository {
  ActiveOvertimeSession? stored;

  @override
  Future<ActiveOvertimeSession?> getActiveSession() async => stored;

  @override
  Future<void> startSession(ActiveOvertimeSession session) async {
    stored = session;
  }

  @override
  Future<void> clearSession() async {
    stored = null;
  }
}

void main() {
  late _FakeActiveSessionRepository repository;
  late StartOvertimeSession useCase;

  setUp(() {
    repository = _FakeActiveSessionRepository();
    useCase = StartOvertimeSession(
      repository: repository,
      clock: FixedAppClock(jkt(2026, 8, 10, 9, 0)),
    );
  });

  test('menolak keterangan kosong', () async {
    expect(
      () => useCase('   '),
      throwsA(
        isA<StateError>().having(
          (StateError e) => e.message,
          'message',
          'Tulis kebutuhan lemburnya dulu.',
        ),
      ),
    );
  });

  test('memulai sesi baru dengan waktu dari clock', () async {
    final ActiveOvertimeSession session = await useCase(
      '  Antar Ibu Erica ke kantor  ',
    );

    expect(session.description, 'Antar Ibu Erica ke kantor');
    expect(session.startAt, jkt(2026, 8, 10, 9, 0));
    expect(repository.stored, isNotNull);
    expect(repository.stored!.description, 'Antar Ibu Erica ke kantor');
  });

  test('menolak memulai sesi baru jika sudah ada yang berjalan', () async {
    await useCase('Sesi pertama');

    expect(
      () => useCase('Sesi kedua'),
      throwsA(
        isA<StateError>().having(
          (StateError e) => e.message,
          'message',
          'Sudah ada lembur yang sedang berjalan.',
        ),
      ),
    );
  });
}
