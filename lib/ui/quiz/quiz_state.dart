import '../../data/models/quiz_model.dart';

class QuizState {
  final bool isLoading;
  final String? error;
  final QuizModel? quiz;
  final int currentQuestionIndex;
  final Map<String, String> selectedAnswers; // questionId -> answerId

  QuizState({
    this.isLoading = false,
    this.error,
    this.quiz,
    this.currentQuestionIndex = 0,
    Map<String, String>? selectedAnswers,
  }) : selectedAnswers = selectedAnswers ?? {};

  QuizState copyWith({
    bool? isLoading,
    String? error,
    QuizModel? quiz,
    int? currentQuestionIndex,
    Map<String, String>? selectedAnswers,
  }) {
    return QuizState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      quiz: quiz ?? this.quiz,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
    );
  }

  bool get isLastQuestion {
    if (quiz == null) return false;
    return currentQuestionIndex >= quiz!.questions.length - 1;
  }

  bool get canProceed {
    if (quiz == null) return false;
    final currentQuestion = quiz!.questions[currentQuestionIndex];
    return selectedAnswers.containsKey(currentQuestion.questionId);
  }

  int get progress {
    if (quiz == null || quiz!.questions.isEmpty) return 0;
    return ((currentQuestionIndex + 1) / quiz!.questions.length * 100).round();
  }
}
