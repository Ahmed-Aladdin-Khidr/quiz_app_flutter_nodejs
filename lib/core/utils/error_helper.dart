import '../network/api_client.dart';

String extractErrorMessage(dynamic error) {
  if (error is ApiException) {
    return error.message;
  }
  
  String errorMessage = error.toString();
  // Clean up error message by removing common prefixes
  errorMessage = errorMessage
      .replaceAll('Exception: ', '')
      .replaceAll('ApiException: ', '');
  
  return errorMessage;
}
