import 'answer_model.dart';

class QuestionModel {
  final String questionId;
  final String question;
  final List<AnswerModel> testAnswers;
  final String? rightAnswer; // Optional for when fetching questions (hidden)

  QuestionModel({
    required this.questionId,
    required this.question,
    required this.testAnswers,
    this.rightAnswer,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      questionId: json['question_id'] as String,
      question: json['question'] as String,
      testAnswers: (json['test_answers'] as List)
          .map((e) => AnswerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      rightAnswer: json['right_answer'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'question': question,
      'test_answers': testAnswers.map((e) => e.toJson()).toList(),
      if (rightAnswer != null) 'right_answer': rightAnswer,
    };
  }
}
