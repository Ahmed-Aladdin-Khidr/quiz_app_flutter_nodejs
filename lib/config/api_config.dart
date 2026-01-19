class ApiConfig {
  static const String baseUrl = "https://successively-patchier-alycia.ngrok-free.dev";
  
  // Auth endpoints
  static const String loginEndpoint = "/api/login";
  static const String signupEndpoint = "/api/signup";
  
  // Quiz endpoints
  static const String quizzesEndpoint = "/api/quizzes";
  static String quizQuestionsEndpoint(String quizId) => "/api/quizzes/$quizId/questions";
  
  // Answer endpoints
  static const String answersEndpoint = "/api/answers";
  
  // Result endpoints
  static const String resultsEndpoint = "/api/results";
  static String quizResultEndpoint(String quizId) => "/api/results/$quizId";
}
