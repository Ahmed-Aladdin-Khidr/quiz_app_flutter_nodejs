import '../../data/models/quiz_model.dart';

class HomeState {
  final bool isLoading;
  final String? error;
  final List<QuizSummaryModel> quizzes;

  HomeState({
    this.isLoading = false,
    this.error,
    this.quizzes = const [],
  });

  HomeState copyWith({
    bool? isLoading,
    String? error,
    List<QuizSummaryModel>? quizzes,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      quizzes: quizzes ?? this.quizzes,
    );
  }
}
