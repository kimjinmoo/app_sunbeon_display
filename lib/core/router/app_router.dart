import 'package:go_router/go_router.dart';

import '../../features/connection/presentation/connection_screen.dart';
import '../../features/display_board/presentation/display_board_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

/// Application route definitions for Sunbeon Display.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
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
