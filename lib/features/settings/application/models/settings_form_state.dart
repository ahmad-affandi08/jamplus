import '../../domain/entities/rate_policy.dart';

class SettingsFormState {
  const SettingsFormState({
    this.isLoading = true,
    this.policy,
    this.isSaving = false,
    this.errorMessage,
    this.saveVersion = 0,
  });

  final bool isLoading;
  final RatePolicy? policy;
  final bool isSaving;
  final String? errorMessage;
  final int saveVersion;

  SettingsFormState copyWith({
    bool? isLoading,
    RatePolicy? policy,
    bool? isSaving,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? saveVersion,
  }) {
    return SettingsFormState(
      isLoading: isLoading ?? this.isLoading,
      policy: policy ?? this.policy,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      saveVersion: saveVersion ?? this.saveVersion,
    );
  }
}
