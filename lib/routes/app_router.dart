import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';import '../features/settings/screens/settings_screen.dart';

import '../features/splash/splash_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/verification_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/workout/screens/workout_logger_screen.dart';
import '../features/workout/screens/active_workout_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/workout/screens/history_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/notifications/screens/notification_screen.dart';
import '../features/diet/screens/add_food_screen.dart';
import '../features/diet/screens/barcode_scanner_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
    GoRoute(path: '/verification', builder: (context, state) => const VerificationScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/workout-logger', builder: (context, state) => const WorkoutLoggerScreen()),
    GoRoute(path: '/active-workout', builder: (context, state) => const ActiveWorkoutScreen()),
    GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/edit-profile', builder: (context, state) => const EditProfileScreen()),
    GoRoute(path: '/notifications', builder: (context, state) => const NotificationScreen()),
    GoRoute(path: '/barcode-scanner', builder: (context, state) => const BarcodeScannerScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
    GoRoute(
      path: '/add-food/:mealType',
      builder: (context, state) {
        final mealType = state.pathParameters['mealType']!;
        return AddFoodScreen(mealType: mealType);
      },
    ),
  ],
);