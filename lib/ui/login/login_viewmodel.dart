import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import 'login_state.dart';

class LoginViewModel extends StateNotifier<LoginState> {
  final AuthRepository authRepository;
  final Ref ref;

  LoginViewModel(this.authRepository, this.ref) : super(LoginState());

  Future<void> signIn(String userName, String userPassword) async {
    if (userName.isEmpty || userPassword.isEmpty) {
      state = state.copyWith(
        error: 'Username and password are required',
        isLoggingIn: false,
      );
      return;
    }

    state = state.copyWith(isLoggingIn: true, error: null);

    try {
      final response = await authRepository.signIn(userName, userPassword);
      // Set userId in provider
      ref.read(userIdProvider.notifier).state = response.userId;
      state = state.copyWith(
        isLoggingIn: false,
        userId: response.userId,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoggingIn: false,
        error: extractErrorMessage(e),
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = LoginState();
  }
}

final loginViewModelProvider = StateNotifierProvider<LoginViewModel, LoginState>((ref) {
  return LoginViewModel(ref.read(authRepositoryProvider), ref);
});
