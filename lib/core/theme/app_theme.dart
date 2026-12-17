import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Dark (default for display boards) and Light Material 3 themes.
abstract final class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      brightness: Brightness.dark,
      primary: AppColors.brandPrimary,
      secondary: AppColors.brandAccent,
      surface: AppColors.bgSurfaceDark,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Pretendard',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgCanvasDark,
      cardTheme: CardThemeData(
        color: AppColors.bgSurfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderSubtleDark),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgSurfaceDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      brightness: Brightness.light,
      primary: AppColors.brandPrimary,
      secondary: AppColors.brandAccent,
      surface: AppColors.bgSurfaceLight,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Pretendard',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgCanvasLight,
      cardTheme: CardThemeData(
        color: AppColors.bgSurfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderSubtleLight),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgSurfaceLight,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
