import 'package:material_ui/material_ui.dart';

/// Semantic color tokens defined in DESIGN.md.
abstract final class AppColors {
  // Brand & Call Signals
  static const Color brandPrimary = Color(0xFF4F46E5);
  static const Color brandAccent = Color(0xFF06B6D4);
  static const Color callHighlight = Color(0xFF10B981);
  static const Color recallPulse = Color(0xFFF59E0B);
  static const Color connectionLost = Color(0xFFEF4444);

  // Dark Mode Surfaces & Neutrals (Default for TV/Kiosk Display)
  static const Color bgCanvasDark = Color(0xFF090D16);
  static const Color bgSurfaceDark = Color(0xFF111827);
  static const Color bgElevatedDark = Color(0xFF1E293B);
  static const Color borderSubtleDark = Color(0xFF293548);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  // Light Mode Surfaces & Neutrals
  static const Color bgCanvasLight = Color(0xFFF4F6F9);
  static const Color bgSurfaceLight = Color(0xFFFFFFFF);
  static const Color bgElevatedLight = Color(0xFFF8FAFC);
  static const Color borderSubtleLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);
}
