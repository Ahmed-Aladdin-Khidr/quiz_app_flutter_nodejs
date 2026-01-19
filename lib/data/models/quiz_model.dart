import 'question_model.dart';

class QuizModel {
  final String quizId;
  final String title;
  final List<QuestionModel> questions;

  QuizModel({
    required this.quizId,
    required this.title,
    required this.questions,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      quizId: json['quiz_id'] as String,
      title: json['title'] as String? ?? '',
      questions: (json['questions'] as List)
          .map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quiz_id': quizId,
      'title': title,
      'questions': questions.map((e) => e.toJson()).toList(),
    };
  }
}

// Quiz summary model for home screen
class QuizSummaryModel {
  final String quizId;
  final String title;
  final int totalQuestions;
  final int? successRate;
  final int? correctCount;
  final int? wrongCount;
  final bool completed;

  QuizSummaryModel({
    required this.quizId,
    required this.title,
    required this.totalQuestions,
    this.successRate,
    this.correctCount,
    this.wrongCount,
    required this.completed,
  });

  factory QuizSummaryModel.fromJson(Map<String, dynamic> json) {
    return QuizSummaryModel(
      quizId: json['quiz_id'] as String,
      title: json['title'] as String? ?? '',
      totalQuestions: json['total_questions'] as int,
      successRate: json['success_rate'] as int?,
      correctCount: json['correct_count'] as int?,
      wrongCount: json['wrong_count'] as int?,
      completed: json['completed'] as bool? ?? false,
    );
  }
}
