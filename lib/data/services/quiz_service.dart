import '../../config/api_config.dart';
import '../models/quiz_model.dart';
import '../../core/network/api_client.dart';

class QuizService {
  final ApiClient apiClient;

  QuizService(this.apiClient);

  Future<List<QuizSummaryModel>> getQuizzes(String userId) async {
    try {
      final response = await apiClient.getList(
        ApiConfig.quizzesEndpoint,
        queryParameters: {'user_id': userId},
      );
      
      return response
          .map((e) => QuizSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<QuizModel> getQuizQuestions(String quizId) async {
    try {
      final response = await apiClient.get(
        ApiConfig.quizQuestionsEndpoint(quizId),
      );
      return QuizModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
}
