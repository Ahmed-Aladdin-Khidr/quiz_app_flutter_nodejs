import '../../data/models/result_model.dart';

class ResultState {
  final bool isLoading;
  final String? error;
  final DetailedResultModel? result;

  ResultState({
    this.isLoading = false,
    this.error,
    this.result,
  });

  ResultState copyWith({
    bool? isLoading,
    String? error,
    DetailedResultModel? result,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return ResultState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      result: clearResult ? null : (result ?? this.result),
    );
  }
}
