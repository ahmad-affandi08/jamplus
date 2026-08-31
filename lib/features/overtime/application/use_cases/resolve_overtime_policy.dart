import '../../../settings/domain/entities/rate_policy.dart';
import '../../../settings/domain/repositories/rate_policy_repository.dart';
import '../../domain/repositories/overtime_repository.dart';

class ResolveOvertimePolicy {
  const ResolveOvertimePolicy({
    required RatePolicyRepository policyRepository,
    required OvertimeRepository overtimeRepository,
  }) : _policyRepository = policyRepository,
       _overtimeRepository = overtimeRepository;

  final RatePolicyRepository _policyRepository;
  final OvertimeRepository _overtimeRepository;

  Future<RatePolicy> call({int? existingEntryId}) async {
    if (existingEntryId == null) {
      return _policyRepository.getActivePolicy();
    }
    final existing = await _overtimeRepository.getById(existingEntryId);
    if (existing == null) {
      return _policyRepository.getActivePolicy();
    }
    final RatePolicy? original = await _policyRepository.getPolicyById(
      existing.policyId,
    );
    return original ?? _policyRepository.getActivePolicy();
  }
}
