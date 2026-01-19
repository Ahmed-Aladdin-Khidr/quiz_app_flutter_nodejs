class SignupState {
  final bool isSigningUp;
  final String? error;
  final String? successMessage;

  SignupState({
    this.isSigningUp = false,
    this.error,
    this.successMessage,
  });

  SignupState copyWith({
    bool? isSigningUp,
    String? error,
    bool clearError = false,
    String? successMessage,
    bool clearSuccessMessage = false,
  }) {
    return SignupState(
      isSigningUp: isSigningUp ?? this.isSigningUp,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccessMessage ? null : (successMessage ?? this.successMessage),
    );
  }
}
