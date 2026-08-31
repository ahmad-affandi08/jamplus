import '../../domain/entities/rate_policy.dart';
import '../../domain/repositories/rate_policy_repository.dart';

class GetActiveRatePolicy {
  const GetActiveRatePolicy(this._repository);

  final RatePolicyRepository _repository;

  Future<RatePolicy> call() {
    return _repository.getActivePolicy();
  }
}
