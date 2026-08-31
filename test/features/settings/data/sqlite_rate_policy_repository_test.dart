import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/core/database/app_database.dart';
import 'package:jamplus/core/time/app_clock.dart';
import 'package:jamplus/features/settings/data/data_sources/rate_policy_local_data_source.dart';
import 'package:jamplus/features/settings/data/repositories/sqlite_rate_policy_repository.dart';
import 'package:jamplus/features/settings/domain/entities/rate_policy.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/jakarta_test_time.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late AppDatabase appDatabase;
  late SqliteRatePolicyRepository repository;

  setUp(() async {
    appDatabase = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repository = SqliteRatePolicyRepository(
      dataSource: RatePolicyLocalDataSource(appDatabase.database),
      clock: FixedAppClock(jkt(2024, 1, 1)),
    );
  });

  tearDown(() => appDatabase.close());

  test('kebijakan aktif bawaan tersedia setelah migrasi', () async {
    final RatePolicy policy = await repository.getActivePolicy();
    expect(policy.normalRate, 20000);
    expect(policy.highRate, 25000);
    expect(policy.isActive, isTrue);
  });

  test('menyimpan versi baru menonaktifkan versi lama', () async {
    final RatePolicy initial = await repository.getActivePolicy();
    final RatePolicy updated = await repository.saveNewVersion(
      initial.copyWith(id: null, normalRate: 22000, highRate: 27000),
    );

    expect(updated.id, isNot(initial.id));
    final RatePolicy active = await repository.getActivePolicy();
    expect(active.id, updated.id);
    expect(active.normalRate, 22000);

    final RatePolicy? oldVersion = await repository.getPolicyById(initial.id!);
    expect(oldVersion!.isActive, isFalse);
    expect(oldVersion.normalRate, 20000);
  });

  test(
    'kembalikan aturan bawaan membuat versi baru dengan nilai bawaan',
    () async {
      await repository.saveNewVersion(
        (await repository.getActivePolicy()).copyWith(
          id: null,
          normalRate: 99000,
        ),
      );

      final RatePolicy reset = await repository.resetToDefault();
      expect(reset.normalRate, 20000);
      expect(reset.highRate, 25000);
      expect(reset.isActive, isTrue);
    },
  );
}
