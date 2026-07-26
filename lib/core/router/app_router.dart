import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/dashboard/screens/home_dashboard_screen.dart';
import '../../features/ai_analysis/screens/ai_analysis_screen.dart';
import '../../features/live_market/screens/live_market_screen.dart';
import '../../features/camera_ai/screens/camera_ai_screen.dart';
import '../../features/news/screens/news_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../shell/main_shell.dart';

part 'app_router.g.dart';

/// Route name constants
class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const aiAnalysis = '/ai-analysis';
  static const liveMarket = '/live-market';
  static const cameraAi = '/camera-ai';
  static const news = '/news';
  static const settings = '/settings';
}

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            builder: (context, state) => const HomeDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.aiAnalysis,
            name: 'aiAnalysis',
            builder: (context, state) => const AiAnalysisScreen(),
          ),
          GoRoute(
            path: AppRoutes.liveMarket,
            name: 'liveMarket',
            builder: (context, state) => const LiveMarketScreen(),
          ),
          GoRoute(
            path: AppRoutes.cameraAi,
            name: 'cameraAi',
            builder: (context, state) => const CameraAiScreen(),
          ),
          GoRoute(
            path: AppRoutes.news,
            name: 'news',
            builder: (context, state) => const NewsScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
}
