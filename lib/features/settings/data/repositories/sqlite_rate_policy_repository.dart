import '../../../../core/errors/app_exception.dart';
import '../../../../core/time/app_clock.dart';
import '../../../../core/time/jakarta_time.dart';
import '../../domain/entities/rate_policy.dart';
import '../../domain/repositories/rate_policy_repository.dart';
import '../data_sources/rate_policy_local_data_source.dart';
import '../mappers/rate_policy_mapper.dart';

class SqliteRatePolicyRepository implements RatePolicyRepository {
  const SqliteRatePolicyRepository({
    required RatePolicyLocalDataSource dataSource,
    required AppClock clock,
    RatePolicyMapper mapper = const RatePolicyMapper(),
  }) : _dataSource = dataSource,
       _clock = clock,
       _mapper = mapper;

  final RatePolicyLocalDataSource _dataSource;
  final AppClock _clock;
  final RatePolicyMapper _mapper;

  @override
  Future<RatePolicy> getActivePolicy() async {
    try {
      final Map<String, Object?>? row = await _dataSource.queryActivePolicy();
      if (row == null) {
        return await saveNewVersion(
          RatePolicy.builtIn(effectiveFrom: _clock.now()),
        );
      }
      return _mapper.fromMap(row);
    } catch (error) {
      throw DatabaseException(
        'Kebijakan tarif belum dapat dimuat.',
        cause: error,
      );
    }
  }

  @override
  Future<RatePolicy?> getPolicyById(int id) async {
    try {
      final Map<String, Object?>? row = await _dataSource.queryById(id);
      return row == null ? null : _mapper.fromMap(row);
    } catch (error) {
      throw DatabaseException(
        'Kebijakan tarif belum dapat dimuat.',
        cause: error,
      );
    }
  }

  @override
  Future<RatePolicy> saveNewVersion(RatePolicy policy) async {
    try {
      final int nowMillis = JakartaTime.toEpochMillisUtc(_clock.now());
      final Map<String, Object?> values = _mapper.toMap(
        policy.copyWith(isActive: true),
        createdAtMillis: nowMillis,
      );
      final int id = await _dataSource.insertAsActiveVersion(values);
      return policy.copyWith(id: id, isActive: true);
    } catch (error) {
      throw DatabaseException(
        'Aturan tarif belum berhasil disimpan.',
        cause: error,
      );
    }
  }

  @override
  Future<RatePolicy> resetToDefault() async {
    final RatePolicy defaults = RatePolicy.builtIn(effectiveFrom: _clock.now())
        .copyWith(name: 'Kebijakan bawaan (dikembalikan)');
    return saveNewVersion(defaults);
  }
}
