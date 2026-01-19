import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService authService;

  AuthRepository(this.authService);

  Future<LoginResponse> signIn(String userName, String userPassword) async {
    try {
      final request = LoginRequest(
        userName: userName,
        userPassword: userPassword,
      );
      return await authService.login(request);
    } catch (e) {
      rethrow;
    }
  }

  Future<SignupResponse> signUp(String userName, String userPassword) async {
    try {
      final request = SignupRequest(
        userName: userName,
        userPassword: userPassword,
      );
      return await authService.signup(request);
    } catch (e) {
      rethrow;
    }
  }
}
