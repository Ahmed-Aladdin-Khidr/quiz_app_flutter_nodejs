import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/repositories/result_repository.dart';
import '../../core/providers.dart';
import '../../core/utils/error_helper.dart';
import '../../data/models/result_model.dart';
import 'quiz_state.dart';

class QuizViewModel extends StateNotifier<QuizState> {
  final QuizRepository quizRepository;
  final ResultRepository resultRepository;
  final Ref ref;

  QuizViewModel(
    this.quizRepository,
    this.resultRepository,
    this.ref,
  ) : super(QuizState());

  Future<void> loadQuiz(String quizId) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      selectedAnswers: {},
      currentQuestionIndex: 0,
    );

    try {
      final quiz = await quizRepository.getQuizQuestions(quizId);
      state = state.copyWith(
        isLoading: false,
        quiz: quiz,
        error: null,
        selectedAnswers: {},
        currentQuestionIndex: 0,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: extractErrorMessage(e),
        selectedAnswers: {},
        currentQuestionIndex: 0,
      );
    }
  }

  void selectAnswer(String questionId, String answerId) {
    final updatedAnswers = Map<String, String>.from(state.selectedAnswers);
    updatedAnswers[questionId] = answerId;
    state = state.copyWith(selectedAnswers: updatedAnswers);
  }

  void nextQuestion() {
    if (!state.isLastQuestion) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    }
  }

  Future<void> submitAnswers() async {
    final userId = ref.read(userIdProvider);
    final quiz = state.quiz;
    
    if (userId == null || quiz == null) {
      state = state.copyWith(error: 'Invalid state for submission');
      return;
    }

    // Build answers list
    final answers = state.selectedAnswers.entries.map((entry) {
      return StudentAnswerModel(
        questionId: entry.key,
        answerId: entry.value,
      );
    }).toList();

    state = state.copyWith(isLoading: true, error: null);

    try {
      await resultRepository.submitAnswers(userId, quiz.quizId, answers);
      // Reset selected answers after successful submission
      state = state.copyWith(
        isLoading: false,
        selectedAnswers: {},
        currentQuestionIndex: 0,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: extractErrorMessage(e),
      );
      rethrow;
    }
  }

  void resetQuiz() {
    state = state.copyWith(
      selectedAnswers: {},
      currentQuestionIndex: 0,
    );
  }
}

final quizViewModelProvider = StateNotifierProvider.family<QuizViewModel, QuizState, String>((ref, quizId) {
  return QuizViewModel(
    ref.read(quizRepositoryProvider),
    ref.read(resultRepositoryProvider),
    ref,
  )..loadQuiz(quizId);
});
