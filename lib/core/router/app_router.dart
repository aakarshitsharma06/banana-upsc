import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/home/screens/home_shell.dart';
import '../../features/onboarding/screens/basic_info_screen.dart';
import '../../features/onboarding/screens/diagnostic_screen.dart';
import '../../features/roadmap/screens/roadmap_screen.dart';
import '../../features/daily_mission/screens/daily_mission_screen.dart';
import '../../features/ai_chat/screens/chat_screen.dart';
import '../../features/analytics/screens/analytics_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../providers/auth_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final session = authState.value?.session;
      final isLoggedIn = session != null;
      final path = state.matchedLocation;

      final authPaths = ['/login', '/signup'];
      final onboardingPaths = ['/onboarding/basic-info', '/onboarding/diagnostic'];

      if (!isLoggedIn && !authPaths.contains(path)) return '/login';
      if (isLoggedIn && authPaths.contains(path)) return '/home';
      return null;
    },
    routes: [
      // Auth
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (c, s) => const SignupScreen()),

      // Onboarding
      GoRoute(path: '/onboarding/basic-info', builder: (c, s) => const BasicInfoScreen()),
      GoRoute(path: '/onboarding/diagnostic', builder: (c, s) => const DiagnosticScreen()),

      // Main Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (c, s) => const DailyMissionScreen()),
          GoRoute(path: '/roadmap', builder: (c, s) => const RoadmapScreen()),
          GoRoute(path: '/chat', builder: (c, s) => const ChatScreen()),
          GoRoute(path: '/analytics', builder: (c, s) => const AnalyticsScreen()),
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
        ],
      ),
    ],
  );
});
