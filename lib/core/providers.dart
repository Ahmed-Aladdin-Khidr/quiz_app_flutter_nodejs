import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'network/api_client.dart';
import '../data/services/auth_service.dart';
import '../data/services/quiz_service.dart';
import '../data/services/result_service.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/quiz_repository.dart';
import '../data/repositories/result_repository.dart';

// User ID provider (set after login)
final userIdProvider = StateProvider<String?>((ref) => null);

// Core providers
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

// Service providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(apiClientProvider));
});

final quizServiceProvider = Provider<QuizService>((ref) {
  return QuizService(ref.read(apiClientProvider));
});

final resultServiceProvider = Provider<ResultService>((ref) {
  return ResultService(ref.read(apiClientProvider));
});

// Repository providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(authServiceProvider));
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository(ref.read(quizServiceProvider));
});

final resultRepositoryProvider = Provider<ResultRepository>((ref) {
  return ResultRepository(ref.read(resultServiceProvider));
});
