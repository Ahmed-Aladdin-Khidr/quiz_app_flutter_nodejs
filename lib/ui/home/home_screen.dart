import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_routes.dart';
import '../../core/providers.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/error_snackbar.dart';
import '../login/login_viewmodel.dart';
import '../results/results_screen.dart';
import 'home_viewmodel.dart';
import 'home_state.dart';
import 'widgets/quiz_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Reload quizzes when screen is initialized/recreated
    // This will be called when navigating to home via pushReplacementNamed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homeViewModelProvider.notifier).loadQuizzes();
    });
  }

  void _handleLogout() {
    // Reset userId provider
    ref.read(userIdProvider.notifier).state = null;
    // Reset login state
    ref.read(loginViewModelProvider.notifier).reset();
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  void _handleQuizTap(String quizId) {
    Navigator.pushNamed(
      context,
      AppRoutes.quiz,
      arguments: quizId,
    );
  }

  void _refreshQuizzes() {
    ref.read(homeViewModelProvider.notifier).loadQuizzes();
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeViewModelProvider);

    // Show error snackbar
    ref.listen<HomeState>(homeViewModelProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        showErrorSnackBar(context, next.error!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? AppStrings.home : AppStrings.results),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: AppStrings.logout,
          ),
        ],
      ),
      body: _currentIndex == 0 ? _buildHomeTab(homeState) : const ResultsScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) {
            _refreshQuizzes();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: AppStrings.results,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(HomeState state) {
    if (state.isLoading) {
      return const LoadingWidget(message: AppStrings.loading);
    }

    if (state.quizzes.isEmpty && state.error == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.quiz_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No quizzes available',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _refreshQuizzes();
      },
      child: ListView.builder(
        itemCount: state.quizzes.length,
        itemBuilder: (context, index) {
          final quiz = state.quizzes[index];
          return QuizCard(
            quiz: quiz,
            onTap: () => _handleQuizTap(quiz.quizId),
          );
        },
      ),
    );
  }
}
