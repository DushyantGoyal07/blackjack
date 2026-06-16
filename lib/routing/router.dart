import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_boilerplate/authentication/ui/otp_screen.dart';
import '../app_boilerplate/authentication/ui/register_screen.dart';
import '../app_boilerplate/authentication/ui/sign_in_screen.dart';
import '../app_boilerplate/authentication/ui/welcome_screen.dart';
import '../features/onboarding/ui/onboarding_screen.dart';
import '../features/onboarding/ui/splash_screen.dart';
import '../features/blackjack/ui/home/home_screen.dart';
import '../features/blackjack/ui/leaderboard/leaderboard_screen.dart';
import '../features/blackjack/ui/profile/bjt_profile_screen.dart';
import '../features/blackjack/ui/puzzle/puzzle_screen.dart';
import '../features/blackjack/ui/shell/bjt_shell.dart';
import '../features/blackjack/ui/strategy/strategy_screen.dart';
import '../features/blackjack/ui/upgrade/upgrade_screen.dart';
import '../app_boilerplate/premium/ui/premium_screen.dart';
import 'navigation_observer.dart';
import 'routes.dart';

enum SlideDirection {
  right,
  left,
  up,
  down,
}

extension GoRouterStateExtension on GoRouterState {
  SlideRouteTransition slidePage(
    Widget child, {
    SlideDirection direction = SlideDirection.left,
  }) {
    return SlideRouteTransition(
      key: pageKey,
      child: child,
      direction: direction,
    );
  }
}

class SlideRouteTransition extends CustomTransitionPage<void> {
  SlideRouteTransition({
    required super.key,
    required super.child,
    SlideDirection direction = SlideDirection.left,
  }) : super(
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            );

            Offset begin;
            switch (direction) {
              case SlideDirection.right:
                begin = const Offset(-1.0, 0.0);
                break;
              case SlideDirection.left:
                begin = const Offset(1.0, 0.0);
                break;
              case SlideDirection.up:
                begin = const Offset(0.0, 1.0);
                break;
              case SlideDirection.down:
                begin = const Offset(0.0, -1.0);
                break;
            }
            final tween = Tween(begin: begin, end: Offset.zero);
            final offsetAnimation = tween.animate(curve);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
}


final GoRouter router = GoRouter(
  initialLocation: Routes.splash,
  observers: [AppNavigationObserver()],
  routes: [
    GoRoute(
      path: Routes.splash,
      pageBuilder: (context, state) => state.slidePage(const SplashScreen()),
    ),
    GoRoute(
      path: Routes.welcome,
      pageBuilder: (context, state) => state.slidePage(const WelcomeScreen()),
    ),
    GoRoute(
      path: Routes.register,
      pageBuilder: (context, state) => state.slidePage(const RegisterScreen()),
    ),
    GoRoute(
      path: Routes.login,
      pageBuilder: (context, state) => state.slidePage(const SignInScreen()),
    ),
    GoRoute(
        path: Routes.otp,
        pageBuilder: (context, state) {
          final map = state.extra as Map?;
          return state.slidePage(
            OtpScreen(
              email: map?['email'] ?? '',
              isRegister: map?['isRegister'] ?? false,
            ),
          );
        }),
    GoRoute(
      path: Routes.onboarding,
      pageBuilder: (context, state) =>
          state.slidePage(const OnboardingScreen()),
    ),
    GoRoute(
      path: Routes.premium,
      pageBuilder: (context, state) => state.slidePage(const PremiumScreen()),
    ),

    // ── BLACKJACK TEACHER ROUTES ───────────────────────────────────

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BjtShell(navigationShell: navigationShell);
      },
      branches: [
        // Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: BjtRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        // Strategy
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: BjtRoutes.strategy,
              builder: (context, state) => const StrategyScreen(),
            ),
          ],
        ),
        // Ranks
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: BjtRoutes.ranks,
              builder: (context, state) => const LeaderboardScreen(),
            ),
          ],
        ),
        // Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: BjtRoutes.profile,
              builder: (context, state) => const BjtProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Full-screen pages
    GoRoute(
      path: BjtRoutes.puzzle,
      builder: (context, state) => const PuzzleScreen(),
    ),
    GoRoute(
      path: BjtRoutes.upgrade,
      builder: (context, state) => const UpgradeScreen(),
    ),
  ],
);
