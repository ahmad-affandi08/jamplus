import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/core/database/app_database.dart';
import 'package:jamplus/core/time/app_clock.dart';
import 'package:jamplus/features/overtime/data/data_sources/overtime_local_data_source.dart';
import 'package:jamplus/features/overtime/data/repositories/sqlite_overtime_repository.dart';
import 'package:jamplus/features/overtime/domain/entities/overtime_entry.dart';
import 'package:jamplus/features/overtime/domain/services/overtime_calculator.dart';
import 'package:jamplus/features/settings/domain/entities/rate_policy.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../fixtures/rate_policy_fixtures.dart';
import '../../../helpers/jakarta_test_time.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late AppDatabase appDatabase;
  late SqliteOvertimeRepository repository;
  const OvertimeCalculator calculator = OvertimeCalculator();
  final RatePolicy policy = defaultRatePolicy();

  setUp(() async {
    appDatabase = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repository = SqliteOvertimeRepository(
      dataSource: OvertimeLocalDataSource(appDatabase.database),
      clock: FixedAppClock(jkt(2024, 1, 1, 8, 0)),
    );
  });

  tearDown(() => appDatabase.close());

  OvertimeEntry buildEntry({
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
    int day = 1,
    int? id,
    int policyId = 1,
    String description = 'Antar Ibu Erica ke kantor',
  }) {
    final result = calculator.calculate(
      startAt: jkt(2024, 1, day, startHour, startMinute),
      endAt: jkt(2024, 1, day, endHour, endMinute),
      policy: policy,
    );
    return OvertimeEntry(
      id: id,
      startAt: jkt(2024, 1, day, startHour, startMinute),
      endAt: jkt(2024, 1, day, endHour, endMinute),
      description: description,
      summary: result.summary,
      segments: result.segments,
      policyId: policyId,
    );
  }

  test(
    'menyimpan entri baru lalu dapat dibaca kembali beserta segmen',
    () async {
      final int id = await repository.save(
        buildEntry(startHour: 17, startMinute: 30, endHour: 23, endMinute: 33),
      );

      final OvertimeEntry? saved = await repository.getById(id);
      expect(saved, isNotNull);
      expect(saved!.summary.totalAmount.amountRupiah, 123750);
      expect(saved.segments, hasLength(2));
      expect(saved.description, 'Antar Ibu Erica ke kantor');
    },
  );

  test(
    'mengubah entri memperbarui total dan mengganti seluruh segmen',
    () async {
      final int id = await repository.save(
        buildEntry(startHour: 17, startMinute: 30, endHour: 23, endMinute: 33),
      );
      final OvertimeEntry original = (await repository.getById(id))!;

      final OvertimeEntry updated = buildEntry(
        startHour: 6,
        startMinute: 0,
        endHour: 8,
        endMinute: 0,
        id: id,
      ).copyWith(createdAt: original.createdAt);
      await repository.save(updated);

      final OvertimeEntry? result = await repository.getById(id);
      expect(result!.summary.totalAmount.amountRupiah, 50000);
      expect(result.segments, hasLength(1));
    },
  );

  test('menghapus entri menghapus juga seluruh segmennya', () async {
    final int id = await repository.save(
      buildEntry(startHour: 17, startMinute: 30, endHour: 23, endMinute: 33),
    );
    await repository.delete(id);
    final OvertimeEntry? result = await repository.getById(id);
    expect(result, isNull);
  });

  test('perubahan kebijakan tidak mengubah policy_id riwayat lama', () async {
    await appDatabase.database.insert('rate_policies', {
      'name': 'Kebijakan baru',
      'normal_rate': 21000,
      'high_rate': 26000,
      'weekday_morning_start': 360,
      'weekday_morning_end': 480,
      'weekday_evening_start': 1050,
      'saturday_start': 840,
      'high_rate_start': 1380,
      'rounding_mode': 'nearest_rupiah',
      'effective_from': 0,
      'is_active': 0,
      'created_at': 0,
    });

    final int oldPolicyEntryId = await repository.save(
      buildEntry(
        startHour: 17,
        startMinute: 30,
        endHour: 20,
        endMinute: 30,
        policyId: 1,
      ),
    );
    final int newPolicyEntryId = await repository.save(
      buildEntry(
        startHour: 17,
        startMinute: 30,
        endHour: 20,
        endMinute: 30,
        day: 2,
        policyId: 2,
      ),
    );

    final OvertimeEntry oldEntry = (await repository.getById(
      oldPolicyEntryId,
    ))!;
    final OvertimeEntry newEntry = (await repository.getById(
      newPolicyEntryId,
    ))!;

    expect(oldEntry.policyId, 1);
    expect(newEntry.policyId, 2);
  });

  test('mendeteksi entri dengan waktu yang tumpang tindih', () async {
    await repository.save(
      buildEntry(startHour: 17, startMinute: 30, endHour: 22, endMinute: 0),
    );

    final List<OvertimeEntry> overlapping = await repository.findOverlapping(
      startAt: jkt(2024, 1, 1, 20, 0),
      endAt: jkt(2024, 1, 1, 23, 0),
    );

    expect(overlapping, hasLength(1));
  });

  test('tidak melaporkan tumpang tindih untuk waktu yang berurutan', () async {
    await repository.save(
      buildEntry(startHour: 6, startMinute: 0, endHour: 8, endMinute: 0),
    );

    final List<OvertimeEntry> overlapping = await repository.findOverlapping(
      startAt: jkt(2024, 1, 1, 8, 0),
      endAt: jkt(2024, 1, 1, 10, 0),
    );

    expect(overlapping, isEmpty);
  });

  test(
    'getEntriesInRange hanya mengembalikan entri pada rentang tanggal mulai',
    () async {
      await repository.save(
        buildEntry(startHour: 17, startMinute: 30, endHour: 20, endMinute: 0),
      );
      await repository.save(
        buildEntry(
          startHour: 17,
          startMinute: 30,
          endHour: 20,
          endMinute: 0,
          day: 15,
        ),
      );

      final List<OvertimeEntry> entries = await repository.getEntriesInRange(
        startInclusive: jkt(2024, 1, 1),
        endExclusive: jkt(2024, 1, 10),
      );

      expect(entries, hasLength(1));
    },
  );

  test('pencarian berdasarkan kata pada keterangan', () async {
    await repository.save(
      buildEntry(
        startHour: 17,
        startMinute: 30,
        endHour: 20,
        endMinute: 0,
        description: 'Antar Ibu Erica ke kantor',
      ),
    );
    await repository.save(
      buildEntry(
        startHour: 17,
        startMinute: 30,
        endHour: 20,
        endMinute: 0,
        day: 2,
        description: 'Lembur laporan bulanan',
      ),
    );

    final List<OvertimeEntry> entries = await repository.getEntriesInRange(
      startInclusive: jkt(2024, 1, 1),
      endExclusive: jkt(2024, 2, 1),
      searchQuery: 'Erica',
    );

    expect(entries, hasLength(1));
    expect(entries.single.description, contains('Erica'));
  });
}
