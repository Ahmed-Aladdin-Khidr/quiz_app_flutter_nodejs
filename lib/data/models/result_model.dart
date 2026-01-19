import 'answer_model.dart';

// Student answer model
class StudentAnswerModel {
  final String questionId;
  final String answerId;

  StudentAnswerModel({
    required this.questionId,
    required this.answerId,
  });

  factory StudentAnswerModel.fromJson(Map<String, dynamic> json) {
    return StudentAnswerModel(
      questionId: json['question_id'] as String,
      answerId: json['answer_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'answer_id': answerId,
    };
  }
}

// Submit answer request model
class SubmitAnswerRequest {
  final String userId;
  final String quizId;
  final List<StudentAnswerModel> answers;

  SubmitAnswerRequest({
    required this.userId,
    required this.quizId,
    required this.answers,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'quiz_id': quizId,
      'answers': answers.map((e) => e.toJson()).toList(),
    };
  }
}

// Result summary model
class ResultSummaryModel {
  final String userId;
  final String quizId;
  final int successRate;
  final int correctCount;
  final int wrongCount;
  final int totalQuestions;

  ResultSummaryModel({
    required this.userId,
    required this.quizId,
    required this.successRate,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
  });

  factory ResultSummaryModel.fromJson(Map<String, dynamic> json) {
    return ResultSummaryModel(
      userId: json['user_id'] as String,
      quizId: json['quiz_id'] as String,
      successRate: json['success_rate'] as int,
      correctCount: json['correct_count'] as int,
      wrongCount: json['wrong_count'] as int,
      totalQuestions: json['total_questions'] as int,
    );
  }
}

// Detailed result model with questions
class DetailedResultModel {
  final String quizId;
  final int successRate;
  final int correctCount;
  final int wrongCount;
  final int totalQuestions;
  final List<QuestionResultModel> questions;

  DetailedResultModel({
    required this.quizId,
    required this.successRate,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
    required this.questions,
  });

  factory DetailedResultModel.fromJson(Map<String, dynamic> json) {
    return DetailedResultModel(
      quizId: json['quiz_id'] as String,
      successRate: json['success_rate'] as int,
      correctCount: json['correct_count'] as int,
      wrongCount: json['wrong_count'] as int,
      totalQuestions: json['total_questions'] as int,
      questions: (json['questions'] as List)
          .map((e) => QuestionResultModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// Question result model (includes user answer)
class QuestionResultModel {
  final String questionId;
  final String question;
  final List<AnswerModel> answers;
  final String rightAnswer;
  final String? userAnswer;

  QuestionResultModel({
    required this.questionId,
    required this.question,
    required this.answers,
    required this.rightAnswer,
    this.userAnswer,
  });

  factory QuestionResultModel.fromJson(Map<String, dynamic> json) {
    return QuestionResultModel(
      questionId: json['question_id'] as String,
      question: json['question'] as String,
      answers: (json['answers'] as List)
          .map((e) => AnswerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      rightAnswer: json['right_answer'] as String,
      userAnswer: json['user_answer'] as String?,
    );
  }

  bool get isCorrect => userAnswer == rightAnswer;
}
