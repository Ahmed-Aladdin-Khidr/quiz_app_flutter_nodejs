import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import 'signup_state.dart';

class SignupViewModel extends StateNotifier<SignupState> {
  final AuthRepository authRepository;
  final Ref ref;

  SignupViewModel(this.authRepository, this.ref) : super(SignupState());

  Future<void> signUp(String userName, String userPassword) async {
    if (userName.isEmpty || userPassword.isEmpty) {
      state = state.copyWith(
        error: 'Username and password are required',
        isSigningUp: false,
      );
      return;
    }

    state = state.copyWith(isSigningUp: true, error: null, successMessage: null);

    try {
      final response = await authRepository.signUp(userName, userPassword);
      state = state.copyWith(
        isSigningUp: false,
        successMessage: response.message,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isSigningUp: false,
        error: extractErrorMessage(e),
        successMessage: null,
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearSuccessMessage() {
    state = state.copyWith(clearSuccessMessage: true);
  }

  void reset() {
    state = SignupState();
  }
}

final signupViewModelProvider = StateNotifierProvider<SignupViewModel, SignupState>((ref) {
  return SignupViewModel(ref.read(authRepositoryProvider), ref);
});
