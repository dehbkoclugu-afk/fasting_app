import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/glp/screens/glp_onboarding_screen.dart';
import '../../features/glp/screens/glp_profile_screen.dart';
import '../../features/glp/screens/glp_progress_screen.dart';
import '../../features/glp/screens/glp_shots_screen.dart';
import '../../features/glp/screens/glp_today_screen.dart';
import '../../features/meals/screens/food_scan_screen.dart';
import '../../features/meals/screens/meals_screen.dart';
import '../../features/paywall/screens/paywall_screen.dart';
import '../../features/profile/screens/body_metrics_screen.dart';
import '../../features/water/screens/water_tracker_screen.dart';
import '../../features/weight/screens/weight_tracker_screen.dart';
import '../shell/main_shell.dart';

class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router({
    required bool showOnboarding,
    Uint8List? recoveredFoodImage,
    String? recoveredFoodImageMimeType,
  }) {
    var pendingImage = recoveredFoodImage;
    var pendingMimeType = recoveredFoodImageMimeType;
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: recoveredFoodImage != null
          ? '/food-scan'
          : (showOnboarding ? '/onboarding' : '/today'),
      routes: [
        // GLP-1 Onboarding
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const GlpOnboardingScreen(),
        ),

        // Legacy /timer route redirects cleanly to /today
        GoRoute(
          path: '/timer',
          redirect: (_, __) => '/today',
        ),

        // Main Shell (5 pure GLP-1 tabs)
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/today',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: GlpTodayScreen()),
            ),
            GoRoute(
              path: '/shots',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: GlpShotsScreen()),
            ),
            GoRoute(
              path: '/meals',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: MealsScreen()),
            ),
            GoRoute(
              path: '/progress',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: GlpProgressScreen()),
            ),
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: GlpProfileScreen()),
            ),
          ],
        ),

        // Paywall (Full screen modal)
        GoRoute(
          path: '/paywall',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const PaywallScreen(),
        ),

        // Body Metrics
        GoRoute(
          path: '/body-metrics',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const BodyMetricsScreen(),
        ),

        // AI food photo analysis (protein & fiber)
        GoRoute(
          path: '/food-scan',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final bytes = pendingImage;
            final mimeType = pendingMimeType;
            return FoodScanScreen(
              initialImageBytes: bytes,
              initialImageMimeType: mimeType,
              onInitialImageConsumed: () {
                pendingImage = null;
                pendingMimeType = null;
              },
            );
          },
        ),

        // Water Tracker
        GoRoute(
          path: '/water-tracker',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const WaterTrackerScreen(),
        ),

        // Weight Tracker
        GoRoute(
          path: '/weight-tracker',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const WeightTrackerScreen(),
        ),
      ],
    );
  }
}
