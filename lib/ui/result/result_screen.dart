import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/error_snackbar.dart';
import '../home/home_screen.dart';
import 'result_viewmodel.dart';
import 'result_state.dart';
import 'widgets/result_summary.dart';
import 'widgets/question_result_card.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final String quizId;

  const ResultScreen({super.key, required this.quizId});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  @override
  void initState() {
    super.initState();
    // Reset and reload result when screen is shown to ensure fresh data after retry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resultViewModelProvider(widget.quizId).notifier).reset();
      ref.read(resultViewModelProvider(widget.quizId).notifier).loadResult(widget.quizId, forceReload: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultState = ref.watch(resultViewModelProvider(widget.quizId));

    // Show error snackbar
    ref.listen<ResultState>(resultViewModelProvider(widget.quizId), (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        showErrorSnackBar(context, next.error!);
      }
    });

    if (resultState.isLoading && resultState.result == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.result),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const LoadingWidget(message: AppStrings.loading),
      );
    }

    if (resultState.error != null && resultState.result == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.result),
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
                resultState.error!,
                style: const TextStyle(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(resultViewModelProvider(widget.quizId).notifier)
                      .loadResult(widget.quizId);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final result = resultState.result!;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.result),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
        ),
      body: ListView(
        children: [
          ResultSummary(result: result),
          ...result.questions.asMap().entries.map((entry) {
            return QuestionResultCard(
              questionResult: entry.value,
              questionNumber: entry.key + 1,
            );
          }).toList(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  AppStrings.backToHome,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
