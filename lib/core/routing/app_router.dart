import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/auth/presentation/screens/login_screen.dart';
import 'package:nutriscan/features/auth/presentation/screens/register_screen.dart';
import 'package:nutriscan/features/home/presentation/screens/home_screen.dart';
import 'package:nutriscan/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:nutriscan/features/profile/presentation/providers/health_profile_providers.dart';
import 'package:nutriscan/features/profile/presentation/screens/health_profile_form_screen.dart';
import 'package:nutriscan/features/profile/presentation/screens/profile_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/history_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/nutrition_review_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/product_detail_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/scan_camera_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/scan_preview_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/scan_processing_screen.dart';
import 'package:nutriscan/features/scan/presentation/screens/scan_result_screen.dart';
import 'package:nutriscan/features/settings/presentation/screens/settings_screen.dart';
import 'package:nutriscan/features/shell/presentation/main_shell.dart';
import 'package:nutriscan/features/splash/presentation/screens/splash_screen.dart';
import 'package:nutriscan/shared/widgets/not_found_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (previous, next) => refresh.value++);
  ref.listen(
    healthProfileControllerProvider,
    (previous, next) => refresh.value++,
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(authControllerProvider);
      final profile = ref.read(healthProfileControllerProvider);
      final location = state.matchedLocation;

      final isAuthPage =
          location == AppRoutes.login || location == AppRoutes.register;
      final isPublicPage = isAuthPage ||
          location == AppRoutes.splash ||
          location == AppRoutes.onboarding;

      if (user == null) {
        return isPublicPage ? null : AppRoutes.login;
      }
      if (location == AppRoutes.splash) return null;
      if (profile == null) {
        return location == AppRoutes.profileSetup
            ? null
            : AppRoutes.profileSetup;
      }
      if (isAuthPage ||
          location == AppRoutes.onboarding ||
          location == AppRoutes.profileSetup) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) =>
            _fadePage(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _fadePage(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) =>
            const HealthProfileFormScreen(isSetup: true),
      ),

      // ---- Scan flow: full screen, outside the bottom navigation bar ----
      GoRoute(
        path: AppRoutes.scan,
        builder: (context, state) => const ScanCameraScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanPreview,
        builder: (context, state) => const ScanPreviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanProcessing,
        builder: (context, state) => const ScanProcessingScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanReview,
        builder: (context, state) => const NutritionReviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanResult,
        builder: (context, state) => const ScanResultScreen(),
      ),

      // ---- Main tabs ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              // Never shown: the Scan tab opens AppRoutes.scan directly.
              GoRoute(
                path: AppRoutes.scanTabPlaceholder,
                builder: (context, state) => const SizedBox.shrink(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ProductDetailScreen(
                      recordId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const HealthProfileFormScreen(isSetup: false),
                  ),
                  GoRoute(
                    path: 'settings',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });

  return router;
});

CustomTransitionPage<void> _fadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}