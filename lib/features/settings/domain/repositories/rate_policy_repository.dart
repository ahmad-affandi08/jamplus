import '../entities/rate_policy.dart';

abstract class RatePolicyRepository {
  Future<RatePolicy> getActivePolicy();

  Future<RatePolicy?> getPolicyById(int id);

  Future<RatePolicy> saveNewVersion(RatePolicy policy);

  Future<RatePolicy> resetToDefault();
}
