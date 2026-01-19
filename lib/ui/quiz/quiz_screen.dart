import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_routes.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/error_snackbar.dart';
import 'quiz_viewmodel.dart';
import 'quiz_state.dart';
import 'widgets/progress_bar.dart';
import 'widgets/answer_option.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizViewModelProvider(widget.quizId));

    // Show error snackbar
    ref.listen<QuizState>(quizViewModelProvider(widget.quizId), (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        showErrorSnackBar(context, next.error!);
      }
    });

    if (quizState.isLoading && quizState.quiz == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.question),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const LoadingWidget(message: AppStrings.loading),
      );
    }

    if (quizState.error != null && quizState.quiz == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.question),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                quizState.error!,
                style: const TextStyle(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Reset selected answers and reload quiz
                  ref.read(quizViewModelProvider(widget.quizId).notifier).resetQuiz();
                  ref.read(quizViewModelProvider(widget.quizId).notifier).loadQuiz(widget.quizId);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final quiz = quizState.quiz!;
    final currentQuestion = quiz.questions[quizState.currentQuestionIndex];
    final selectedAnswerId = quizState.selectedAnswers[currentQuestion.questionId];

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz.title),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          ProgressBar(
            progress: quizState.progress,
            current: quizState.currentQuestionIndex + 1,
            total: quiz.questions.length,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        currentQuestion.question,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...currentQuestion.testAnswers.map((answer) {
                      return AnswerOption(
                        answer: answer,
                        isSelected: selectedAnswerId == answer.answerId,
                        onTap: () {
                          ref.read(quizViewModelProvider(widget.quizId).notifier)
                              .selectAnswer(currentQuestion.questionId, answer.answerId);
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: quizState.canProceed && !quizState.isLoading
                    ? () async {
                        if (quizState.isLastQuestion) {
                          try {
                            await ref.read(quizViewModelProvider(widget.quizId).notifier)
                                .submitAnswers();
                            if (mounted) {
                              // Add a small delay to ensure backend has processed the data
                              await Future.delayed(const Duration(milliseconds: 500));
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.result,
                                arguments: widget.quizId,
                              );
                            }
                          } catch (e) {
                            // Error handled by listener
                          }
                        } else {
                          ref.read(quizViewModelProvider(widget.quizId).notifier)
                              .nextQuestion();
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: quizState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        quizState.isLastQuestion
                            ? AppStrings.submit
                            : AppStrings.next,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
