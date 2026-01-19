class AnswerModel {
  final String answerId;
  final String answer;

  AnswerModel({
    required this.answerId,
    required this.answer,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      answerId: json['answer_id'] as String,
      answer: json['answer'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'answer_id': answerId,
      'answer': answer,
    };
  }
}
