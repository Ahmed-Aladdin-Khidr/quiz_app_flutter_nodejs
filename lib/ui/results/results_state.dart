import '../../data/models/result_model.dart';

class ResultsState {
  final bool isLoading;
  final String? error;
  final List<ResultSummaryModel> results;

  ResultsState({
    this.isLoading = false,
    this.error,
    this.results = const [],
  });

  ResultsState copyWith({
    bool? isLoading,
    String? error,
    List<ResultSummaryModel>? results,
  }) {
    return ResultsState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      results: results ?? this.results,
    );
  }
}
