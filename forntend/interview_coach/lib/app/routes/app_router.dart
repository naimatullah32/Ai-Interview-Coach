import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/Splash/splash_screen.dart';
import '../di/injection.dart';
import 'app_routes.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/interview/presentation/bloc/interview_bloc.dart';
import '../../features/interview/presentation/screens/setup_screen.dart';
import '../../features/interview/presentation/screens/session_screen.dart';
import '../../features/interview/presentation/screens/feedback_screen.dart';
import '../../features/interview/domain/entities/feedback_entity.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

class SessionArgs {
  final String userId;
  final String role;
  final String experienceLevel;
  final int totalQuestions;

  const SessionArgs({
    required this.userId,
    required this.role,
    required this.experienceLevel,
    required this.totalQuestions,
  });

  @override
  String toString() =>
      'SessionArgs(role: $role, level: $experienceLevel, total: $totalQuestions)';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen());

      case AppRoutes.login:
        return _page(const LoginScreen());

      case AppRoutes.home:
        return _page(
          BlocProvider(
            create: (_) => sl<HomeBloc>(),
            child: const HomeScreen(),
          ),
        );

      case AppRoutes.setup:
        return _page(const SetupScreen());

      case AppRoutes.session:
        final args = settings.arguments as SessionArgs;
        debugPrint('🧭 Router received -> $args');
        return _page(
          BlocProvider(
            create: (_) => sl<InterviewBloc>(),
            child: SessionScreen(args: args),
          ),
        );

      case AppRoutes.feedback:
        final feedback = settings.arguments as FeedbackEntity;
        return _page(FeedbackScreen(feedback: feedback));

      case AppRoutes.profile:
        return _page(const ProfileScreen());

      default:
        return _page(
          const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }

  static MaterialPageRoute _page(Widget child) =>
      MaterialPageRoute(builder: (_) => child);
}