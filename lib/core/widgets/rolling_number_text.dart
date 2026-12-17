import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Animated odometer-style rolling text for display board call numbers.
class RollingNumberText extends StatelessWidget {
  const RollingNumberText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      return Text(text, style: style, textAlign: textAlign);
    }

    return AnimatedSwitcher(
      duration: AppMotion.callEmphasis,
      switchInCurve: AppMotion.callEmphasisCurve,
      switchOutCurve: AppMotion.fastCurve,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: Text(
        text,
        key: ValueKey<String>(text),
        style: style,
        textAlign: textAlign,
      ),
    );
  }
}
