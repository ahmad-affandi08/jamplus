import '../../domain/entities/rate_policy.dart';
import '../../domain/repositories/rate_policy_repository.dart';
import '../validators/rate_policy_validator.dart';

class SaveRatePolicy {
  const SaveRatePolicy({
    required RatePolicyRepository repository,
    RatePolicyValidator validator = const RatePolicyValidator(),
  }) : _repository = repository,
       _validator = validator;

  final RatePolicyRepository _repository;
  final RatePolicyValidator _validator;

  Future<RatePolicy> call(RatePolicy policy) async {
    final RatePolicyValidationResult validation = _validator.validate(policy);
    if (!validation.isValid) {
      throw StateError(validation.errorMessage!);
    }
    return _repository.saveNewVersion(policy);
  }
}
