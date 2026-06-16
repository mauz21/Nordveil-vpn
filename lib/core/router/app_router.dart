import 'package:go_router/go_router.dart';

import '../../presentation/screens/account/account_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/server_list/server_list_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/settings/split_tunneling_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/stats/stats_screen.dart';
import '../../presentation/screens/subscription/subscription_screen.dart';
import '../../presentation/widgets/app_shell.dart';

/// Named route paths used throughout NordVeil.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const servers = '/home/servers';
  static const stats = '/home/stats';
  static const settings = '/home/settings';
  static const splitTunneling = '/home/settings/split-tunneling';
  static const subscription = '/subscription';
  static const account = '/account';
}

/// GoRouter configuration and startup routing helpers.
abstract final class AppRouter {
  static bool _hasSeenOnboarding = false;
  static const bool _isLoggedIn = true;

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      if (state.uri.path == '/') {
        return AppRoutes.splash;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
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
              GoRoute(
                path: AppRoutes.servers,
                builder: (context, state) => const ServerListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'split-tunneling',
                    builder: (context, state) => const SplitTunnelingScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (context, state) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountScreen(),
      ),
    ],
  );

  /// Resolves the first post-splash location from onboarding/auth state.
  static String resolveStartupLocation() {
    if (!_hasSeenOnboarding) {
      return AppRoutes.onboarding;
    }

    if (!_isLoggedIn) {
      return AppRoutes.home;
    }

    return AppRoutes.home;
  }

  /// Marks onboarding as completed for this app session.
  static void markOnboardingSeen() {
    _hasSeenOnboarding = true;
  }
}
