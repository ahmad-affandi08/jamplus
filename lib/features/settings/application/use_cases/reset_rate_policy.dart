import '../../domain/entities/rate_policy.dart';
import '../../domain/repositories/rate_policy_repository.dart';

class ResetRatePolicy {
  const ResetRatePolicy(this._repository);

  final RatePolicyRepository _repository;

  Future<RatePolicy> call() {
    return _repository.resetToDefault();
  }
}
