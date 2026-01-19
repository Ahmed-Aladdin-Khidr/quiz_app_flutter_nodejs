import '../models/result_model.dart';
import '../services/result_service.dart';

class ResultRepository {
  final ResultService resultService;

  ResultRepository(this.resultService);

  Future<Map<String, dynamic>> submitAnswers(
    String userId,
    String quizId,
    List<StudentAnswerModel> answers,
  ) async {
    try {
      final request = SubmitAnswerRequest(
        userId: userId,
        quizId: quizId,
        answers: answers,
      );
      return await resultService.submitAnswers(request);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ResultSummaryModel>> getAllResults(String userId) async {
    try {
      return await resultService.getAllResults(userId);
    } catch (e) {
      rethrow;
    }
  }

  Future<DetailedResultModel> getQuizResult(String quizId, String userId) async {
    try {
      return await resultService.getQuizResult(quizId, userId);
    } catch (e) {
      rethrow;
    }
  }
}
