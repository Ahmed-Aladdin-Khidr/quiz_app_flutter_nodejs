import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_routes.dart';
import 'ui/login/login_screen.dart';
import 'ui/signup/signup_screen.dart';
import 'ui/home/home_screen.dart';
import 'ui/quiz/quiz_screen.dart';
import 'ui/result/result_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.home: (context) {
          // Create a new instance to ensure initState is called when navigating back
          return const HomeScreen();
        },
        AppRoutes.quiz: (context) {
          final quizId = ModalRoute.of(context)!.settings.arguments as String;
          return QuizScreen(quizId: quizId);
        },
        AppRoutes.result: (context) {
          final quizId = ModalRoute.of(context)!.settings.arguments as String;
          return ResultScreen(quizId: quizId);
        },
      },
    );
  }
}
