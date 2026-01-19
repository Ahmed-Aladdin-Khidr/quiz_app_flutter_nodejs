import '../../config/api_config.dart';
import '../models/result_model.dart';
import '../../core/network/api_client.dart';

class ResultService {
  final ApiClient apiClient;

  ResultService(this.apiClient);

  Future<Map<String, dynamic>> submitAnswers(SubmitAnswerRequest request) async {
    try {
      final response = await apiClient.post(
        ApiConfig.answersEndpoint,
        body: request.toJson(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ResultSummaryModel>> getAllResults(String userId) async {
    try {
      final response = await apiClient.getList(
        ApiConfig.resultsEndpoint,
        queryParameters: {'user_id': userId},
      );
      
      return response
          .map((e) => ResultSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<DetailedResultModel> getQuizResult(String quizId, String userId) async {
    try {
      final response = await apiClient.get(
        ApiConfig.quizResultEndpoint(quizId),
        queryParameters: {'user_id': userId},
      );
      return DetailedResultModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
}
