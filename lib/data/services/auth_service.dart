import '../../config/api_config.dart';
import '../models/user_model.dart';
import '../../core/network/api_client.dart';

class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await apiClient.post(
        ApiConfig.loginEndpoint,
        body: request.toJson(),
      );
      return LoginResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<SignupResponse> signup(SignupRequest request) async {
    try {
      final response = await apiClient.post(
        ApiConfig.signupEndpoint,
        body: request.toJson(),
      );
      return SignupResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
}
