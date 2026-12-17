import 'package:material_ui/material_ui.dart';

/// Typography scale defined in DESIGN.md with tabular figures.
abstract final class AppTypography {
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle heroCallNumber = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.w800,
    height: 1.0,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle heroCounterGuide = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle recentCallNumber = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.1,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle statusMetric = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.15,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle nextWaitingChip = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.15,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle headerTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.25,
    fontFeatures: tabularFeatures,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
    fontFeatures: tabularFeatures,
  );
}
