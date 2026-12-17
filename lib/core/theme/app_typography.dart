import 'package:material_ui/material_ui.dart';

/// Typography scale defined in DESIGN.md with tabular figures.
abstract final class AppTypography {
  static const String fontFamily = 'Pretendard';

  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle heroCallNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: 96,
    fontWeight: FontWeight.w800,
    height: 1.0,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle heroCounterGuide = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle recentCallNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.1,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle statusMetric = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.15,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle nextWaitingChip = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.15,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle headerTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.25,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
    fontFeatures: tabularFeatures,
  );
}
