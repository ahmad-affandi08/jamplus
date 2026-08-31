import '../../domain/entities/rate_policy.dart';

class RatePolicyValidationResult {
  const RatePolicyValidationResult({this.errorMessage});

  final String? errorMessage;

  bool get isValid => errorMessage == null;
}

class RatePolicyValidator {
  const RatePolicyValidator();

  RatePolicyValidationResult validate(RatePolicy policy) {
    if (policy.normalRate <= 0 || policy.highRate <= 0) {
      return const RatePolicyValidationResult(
        errorMessage: 'Tarif per jam harus lebih besar dari Rp0.',
      );
    }
    if (policy.weekdayMorningStart >= policy.weekdayMorningEnd) {
      return const RatePolicyValidationResult(
        errorMessage: 'Jam pagi mulai harus sebelum jam pagi selesai.',
      );
    }
    if (policy.weekdayEveningStart >= policy.highRateStart) {
      return const RatePolicyValidationResult(
        errorMessage: 'Jam lembur sore harus sebelum jam mulai tarif tinggi.',
      );
    }
    if (policy.saturdayStart >= policy.highRateStart) {
      return const RatePolicyValidationResult(
        errorMessage: 'Jam lembur Sabtu harus sebelum jam mulai tarif tinggi.',
      );
    }
    return const RatePolicyValidationResult();
  }
}
