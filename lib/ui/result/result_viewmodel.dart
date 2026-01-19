import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/result_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import 'result_state.dart';

class ResultViewModel extends StateNotifier<ResultState> {
  final ResultRepository resultRepository;
  final Ref ref;

  ResultViewModel(this.resultRepository, this.ref) : super(ResultState());

  void reset() {
    state = ResultState();
  }

  Future<void> loadResult(String quizId, {int retryCount = 3, bool forceReload = false}) async {
    final userId = ref.read(userIdProvider);
    if (userId == null) {
      state = state.copyWith(
        error: 'User not logged in',
        isLoading: false,
      );
      return;
    }

    // Reset state before loading if force reload is requested
    if (forceReload) {
      state = ResultState();
    }

    state = state.copyWith(isLoading: true, clearError: true, clearResult: true);

    for (int attempt = 0; attempt < retryCount; attempt++) {
      try {
        // Add delay for retries (not on first attempt)
        if (attempt > 0) {
          await Future.delayed(Duration(milliseconds: 500 * attempt));
        }
        
        final result = await resultRepository.getQuizResult(quizId, userId);
        state = state.copyWith(
          isLoading: false,
          result: result,
          error: null,
        );
        return; // Success, exit retry loop
      } catch (e) {
        final errorMessage = extractErrorMessage(e);
        final isRetryableError = errorMessage.contains('502') || 
                                 errorMessage.contains('Gateway') ||
                                 errorMessage.contains('HTML');
        
        // If it's the last attempt or not a retryable error, show error
        if (attempt == retryCount - 1 || !isRetryableError) {
          state = state.copyWith(
            isLoading: false,
            error: errorMessage,
            clearResult: true,
          );
          return;
        }
        // Otherwise, continue to next retry attempt
      }
    }
  }
}

final resultViewModelProvider = StateNotifierProvider.family<ResultViewModel, ResultState, String>((ref, quizId) {
  return ResultViewModel(
    ref.read(resultRepositoryProvider),
    ref,
  )..loadResult(quizId);
});
