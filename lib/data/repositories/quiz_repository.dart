import '../models/quiz_model.dart';
import '../services/quiz_service.dart';

class QuizRepository {
  final QuizService quizService;

  QuizRepository(this.quizService);

  Future<List<QuizSummaryModel>> getQuizzes(String userId) async {
    try {
      return await quizService.getQuizzes(userId);
    } catch (e) {
      rethrow;
    }
  }

  Future<QuizModel> getQuizQuestions(String quizId) async {
    try {
      return await quizService.getQuizQuestions(quizId);
    } catch (e) {
      rethrow;
    }
  }
}
