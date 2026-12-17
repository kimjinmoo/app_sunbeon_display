import 'package:flutter/animation.dart';

/// Motion durations and curves defined in DESIGN.md.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration callEmphasis = Duration(milliseconds: 480);
  static const Duration callPulse = Duration(milliseconds: 1800);

  static const Curve fastCurve = Curves.easeOutCubic;
  static const Curve normalCurve = Curves.easeOutQuart;
  static const Curve callEmphasisCurve = Curves.easeInOutCubicEmphasized;
  static const Curve callPulseCurve = Curves.easeInOutSine;
}
