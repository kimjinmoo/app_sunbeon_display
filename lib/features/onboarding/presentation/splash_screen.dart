import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/permissions/display_permission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_typography.dart';

/// Animated launch splash screen for 순번표시하기 (Sunbeon Display).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.splashDuration = const Duration(milliseconds: 1650),
  });

  final Duration splashDuration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _navTimer;
  Timer? _previewTimer;
  int _previewNumber = 1;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: AppMotion.callPulse,
    )..repeat(reverse: true);

    _previewTimer = Timer.periodic(const Duration(milliseconds: 420), (t) {
      if (!mounted) return;
      if (_previewNumber < 3) {
        setState(() => _previewNumber++);
      } else {
        t.cancel();
      }
    });

    _navTimer = Timer(widget.splashDuration, _proceedNext);
  }

  Future<void> _proceedNext() async {
    final status = await ref
        .read(displayPermissionGatewayProvider)
        .checkStatus();
    if (!mounted) return;
    if (status.needsOnboarding) {
      context.go('/permissions');
    } else {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _previewTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatted = _previewNumber.toString().padLeft(3, '0');

    return Scaffold(
      backgroundColor: AppColors.bgCanvasLight,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.15,
            colors: <Color>[
              AppColors.brandPrimarySoftLight,
              AppColors.bgCanvasLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _AnimatedDisplayBoardEmblem(
                    pulseAnimation: _pulseController,
                    formattedNumber: formatted,
                  ),
                  const SizedBox(height: 32),
                  Text(
                        AppConstants.appName,
                        style: AppTypography.heroCounterGuide.copyWith(
                          color: AppColors.textPrimaryLight,
                          letterSpacing: -0.4,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 220.ms, duration: AppMotion.callEmphasis)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        curve: AppMotion.normalCurve,
                      ),
                  const SizedBox(height: 8),
                  Text(
                        '실시간 순번 안내 전광판',
                        style: AppTypography.headerTitle.copyWith(
                          color: AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: AppMotion.callEmphasis)
                      .slideY(begin: 0.2, end: 0, curve: AppMotion.normalCurve),
                  const SizedBox(height: 44),
                  const _DisplaySplashStatusPill().animate().fadeIn(
                    delay: 620.ms,
                    duration: AppMotion.normal,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedDisplayBoardEmblem extends StatelessWidget {
  const _AnimatedDisplayBoardEmblem({
    required this.pulseAnimation,
    required this.formattedNumber,
  });

  final Animation<double> pulseAnimation;
  final String formattedNumber;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child:
          AnimatedBuilder(
                animation: pulseAnimation,
                builder: (context, child) {
                  final borderColor = Color.lerp(
                    AppColors.borderSubtleLight,
                    AppColors.callHighlight,
                    0.4 + (pulseAnimation.value * 0.6),
                  )!;
                  final shadowAlpha = 0.1 + (pulseAnimation.value * 0.14);

                  return Container(
                    width: 210,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurfaceLight,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor, width: 2.2),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.callHighlight.withValues(
                            alpha: shadowAlpha,
                          ),
                          blurRadius: 28,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: child,
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'CALLING',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMutedLight,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.callHighlight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: AppMotion.fast,
                      transitionBuilder: (child, anim) => SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.35),
                          end: Offset.zero,
                        ).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Text(
                        formattedNumber,
                        key: ValueKey<String>(formattedNumber),
                        style: AppTypography.recentCallNumber.copyWith(
                          fontSize: 52,
                          color: AppColors.callHighlight,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.callHighlightSoftLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '1번 창구',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.callHighlight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .scale(
                begin: const Offset(0.84, 0.84),
                end: const Offset(1, 1),
                duration: AppMotion.callEmphasis,
                curve: AppMotion.normalCurve,
              )
              .fadeIn(duration: AppMotion.normal),
    );
  }
}

class _DisplaySplashStatusPill extends StatelessWidget {
  const _DisplaySplashStatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtleLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.callHighlight,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '전광판 화면을 준비하고 있습니다',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
