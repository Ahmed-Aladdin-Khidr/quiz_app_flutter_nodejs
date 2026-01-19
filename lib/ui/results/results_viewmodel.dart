import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/result_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import 'results_state.dart';

class ResultsViewModel extends StateNotifier<ResultsState> {
  final ResultRepository resultRepository;
  final Ref ref;

  ResultsViewModel(this.resultRepository, this.ref) : super(ResultsState());

  Future<void> loadResults() async {
    final userId = ref.read(userIdProvider);
    if (userId == null) {
      state = state.copyWith(
        error: 'User not logged in',
        isLoading: false,
      );
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await resultRepository.getAllResults(userId);
      state = state.copyWith(
        isLoading: false,
        results: results,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: extractErrorMessage(e),
      );
    }
  }
}

final resultsViewModelProvider = StateNotifierProvider<ResultsViewModel, ResultsState>((ref) {
  return ResultsViewModel(
    ref.read(resultRepositoryProvider),
    ref,
  )..loadResults();
});
