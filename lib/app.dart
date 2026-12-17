import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/display/screen_keep_on_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/display_board/presentation/display_board_view_model.dart';

/// Root widget for 순번표시하기 (Sunbeon Display).
class SunbeonDisplayApp extends ConsumerStatefulWidget {
  const SunbeonDisplayApp({
    super.key,
    this.initialLocation = '/splash',
    this.splashDuration = const Duration(milliseconds: 1650),
  });

  final String initialLocation;
  final Duration splashDuration;

  @override
  ConsumerState<SunbeonDisplayApp> createState() => _SunbeonDisplayAppState();
}

class _SunbeonDisplayAppState extends ConsumerState<SunbeonDisplayApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ScreenKeepOnService.restoreSavedPreference());
    _router = createAppRouter(
      initialLocation: widget.initialLocation,
      splashDuration: widget.splashDuration,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(displayBoardViewModelProvider.notifier).onAppResumed(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(
      displayBoardViewModelProvider.select((s) => s.isDarkMode),
    );

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
    );
  }
}
