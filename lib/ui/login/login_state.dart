class LoginState {
  final bool isLoggingIn;
  final String? error;
  final String? userId;

  LoginState({
    this.isLoggingIn = false,
    this.error,
    this.userId,
  });

  LoginState copyWith({
    bool? isLoggingIn,
    String? error,
    String? userId,
    bool clearError = false,
    bool clearUserId = false,
  }) {
    return LoginState(
      isLoggingIn: isLoggingIn ?? this.isLoggingIn,
      error: clearError ? null : (error ?? this.error),
      userId: clearUserId ? null : (userId ?? this.userId),
    );
  }
}
