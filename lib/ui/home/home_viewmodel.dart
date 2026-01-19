import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import 'home_state.dart';

class HomeViewModel extends StateNotifier<HomeState> {
  final QuizRepository quizRepository;
  final Ref ref;

  HomeViewModel(this.quizRepository, this.ref) : super(HomeState());

  Future<void> loadQuizzes() async {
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
      final quizzes = await quizRepository.getQuizzes(userId);
      state = state.copyWith(
        isLoading: false,
        quizzes: quizzes,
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

final homeViewModelProvider = StateNotifierProvider<HomeViewModel, HomeState>((ref) {
  return HomeViewModel(ref.read(quizRepositoryProvider), ref);
});
