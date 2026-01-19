import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/result_model.dart';

class QuestionResultCard extends StatelessWidget {
  final QuestionResultModel questionResult;
  final int questionNumber;

  const QuestionResultCard({
    super.key,
    required this.questionResult,
    required this.questionNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = questionResult.isCorrect;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCorrect ? AppColors.correctAnswer : AppColors.wrongAnswer,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCorrect ? AppColors.correctAnswer : AppColors.wrongAnswer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCorrect ? 'Correct' : 'Wrong',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Question $questionNumber',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              questionResult.question,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...questionResult.answers.map((answer) {
              final isRightAnswer = answer.answerId == questionResult.rightAnswer;
              final isUserAnswer = answer.answerId == questionResult.userAnswer;
              
              Color borderColor = Colors.transparent;
              Color backgroundColor = AppColors.surface;
              
              if (isRightAnswer && isUserAnswer) {
                // Correct answer selected - green
                borderColor = AppColors.correctAnswer;
                backgroundColor = AppColors.correctAnswer.withOpacity(0.1);
              } else if (isRightAnswer) {
                // Right answer not selected - green outline
                borderColor = AppColors.correctAnswer;
                backgroundColor = AppColors.correctAnswer.withOpacity(0.1);
              } else if (isUserAnswer) {
                // Wrong answer selected - red
                borderColor = AppColors.wrongAnswer;
                backgroundColor = AppColors.wrongAnswer.withOpacity(0.1);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      if (isRightAnswer)
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.correctAnswer,
                          size: 20,
                        )
                      else if (isUserAnswer)
                        const Icon(
                          Icons.cancel,
                          color: AppColors.wrongAnswer,
                          size: 20,
                        )
                      else
                        const SizedBox(width: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          answer.answer,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontWeight: (isRightAnswer || isUserAnswer)
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
