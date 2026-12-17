import 'package:go_router/go_router.dart';

import '../../features/connection/presentation/connection_screen.dart';
import '../../features/display_board/presentation/display_board_screen.dart';
import '../../features/onboarding/presentation/permission_onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

/// Builds the application router for Sunbeon Display.
GoRouter createAppRouter({
  String initialLocation = '/splash',
  Duration splashDuration = const Duration(milliseconds: 1650),
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) =>
            SplashScreen(splashDuration: splashDuration),
      ),
      GoRoute(
        path: '/permissions',
        name: 'permissions',
        builder: (context, state) => const PermissionOnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'display-board',
        builder: (context, state) => const DisplayBoardScreen(),
      ),
      GoRoute(
        path: '/connection',
        name: 'connection',
        builder: (context, state) => const ConnectionScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
