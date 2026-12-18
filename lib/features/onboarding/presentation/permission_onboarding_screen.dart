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

/// First-launch permission onboarding screen for 순번표시하기 (Sunbeon Display).
class PermissionOnboardingScreen extends ConsumerStatefulWidget {
  const PermissionOnboardingScreen({super.key});

  @override
  ConsumerState<PermissionOnboardingScreen> createState() =>
      _PermissionOnboardingScreenState();
}

class _PermissionOnboardingScreenState
    extends ConsumerState<PermissionOnboardingScreen>
    with WidgetsBindingObserver {
  DisplayPermissionStatus? _status;
  bool _requesting = false;
  bool _privacyAgreed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshStatus());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshStatus());
    }
  }

  Future<void> _refreshStatus() async {
    final next = await ref.read(displayPermissionGatewayProvider).checkStatus();
    if (!mounted) return;
    setState(() => _status = next);
  }

  Future<void> _onPrimaryPressed() async {
    if (_requesting || !_privacyAgreed) return;
    setState(() => _requesting = true);
    try {
      final gateway = ref.read(displayPermissionGatewayProvider);
      final current = _status ?? await gateway.checkStatus();

      if (current.allRequiredGranted) {
        await gateway.markOnboardingCompleted();
        if (mounted) context.go('/');
        return;
      }

      final updated = await gateway.requestAll();
      if (!mounted) return;
      setState(() => _status = updated);

      if (updated.allRequiredGranted) {
        await gateway.markOnboardingCompleted();
        if (mounted) context.go('/');
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Future<void> _openSettings() async {
    await ref.read(displayPermissionGatewayProvider).openSystemSettings();
  }

  Future<void> _openPrivacyPolicyDialog() async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (_) => const DisplayPrivacyPolicyDialog(),
    );
    if (agreed == true && mounted) {
      setState(() => _privacyAgreed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = _status;
    final allReady = status?.allRequiredGranted ?? false;
    final permanentlyDenied = status?.bluetoothPermanentlyDenied ?? false;

    final bgColor = isDark ? AppColors.bgCanvasDark : AppColors.bgCanvasLight;
    final surfaceColor = isDark
        ? AppColors.bgSurfaceDark
        : AppColors.bgSurfaceLight;
    final borderColor = isDark
        ? AppColors.borderSubtleDark
        : AppColors.borderSubtleLight;
    final primaryText = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final mutedText = isDark
        ? AppColors.textMutedDark
        : AppColors.textMutedLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.callHighlight.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.tv_rounded,
                                  size: 16,
                                  color: AppColors.callHighlight,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '전광판 시작 준비',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.callHighlight,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '순번관리하기와 연결하기 위해\n블루투스 권한이 필요합니다',
                            style: AppTypography.statusMetric.copyWith(
                              color: primaryText,
                              height: 1.3,
                            ),
                          ).animate().fadeIn(duration: AppMotion.normal),
                          const SizedBox(height: 10),
                          Text(
                            '관리자 기기에서 호출하는 순번과 창구 안내를 실시간으로 전광판에 표시하기 위해 아래 권한이 필요합니다.',
                            style: AppTypography.caption.copyWith(
                              color: secondaryText,
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _DisplayPermissionCard(
                                icon: Icons.bluetooth_searching_rounded,
                                title: '블루투스 검색 및 연결',
                                badgeLabel: '필수',
                                description:
                                    '순번관리하기 기기를 검색하고 실시간 호출 번호를 수신하기 위해 필요합니다.',
                                granted: status?.bluetoothGranted ?? false,
                                surfaceColor: surfaceColor,
                                borderColor: borderColor,
                                primaryText: primaryText,
                                secondaryText: secondaryText,
                              )
                              .animate()
                              .fadeIn(delay: 120.ms, duration: AppMotion.normal)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 12),
                          _DisplayPermissionCard(
                                icon: Icons.screen_lock_landscape_rounded,
                                title: '화면 항상 켜짐 · 전체화면',
                                badgeLabel: '자동 적용',
                                description:
                                    '전광판 운영 중 화면이 꺼지지 않도록 유지하며, 별도 권한 팝업 없이 자동 적용됩니다.',
                                granted: true,
                                surfaceColor: surfaceColor,
                                borderColor: borderColor,
                                primaryText: primaryText,
                                secondaryText: secondaryText,
                              )
                              .animate()
                              .fadeIn(delay: 220.ms, duration: AppMotion.normal)
                              .slideY(begin: 0.1, end: 0),
                          if (permanentlyDenied) ...<Widget>[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.recallPulse.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.recallPulse,
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.settings_rounded,
                                    color: AppColors.recallPulse,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '블루투스 권한이 거부되어 있습니다. 앱 설정에서 권한을 허용해 주세요.',
                                      style: AppTypography.caption.copyWith(
                                        color: primaryText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: _openSettings,
                                    child: const Text('설정 열기'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DisplayPrivacyConsentCard(
                    agreed: _privacyAgreed,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) => setState(() => _privacyAgreed = v),
                    onViewPolicy: _openPrivacyPolicyDialog,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: (_requesting || !_privacyAgreed)
                          ? null
                          : _onPrimaryPressed,
                      icon: _requesting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textPrimaryDark,
                              ),
                            )
                          : Icon(
                              allReady
                                  ? Icons.arrow_forward_rounded
                                  : Icons.verified_user_rounded,
                            ),
                      label: Text(
                        allReady ? '순번표시하기 시작하기' : '권한 허용하고 시작하기',
                        style: AppTypography.headerTitle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '요청된 권한은 순번관리하기 블루투스 연결 외의 용도로 사용되지 않습니다.',
                    style: AppTypography.caption.copyWith(color: mutedText),
                    textAlign: TextAlign.center,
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

class _DisplayPermissionCard extends StatelessWidget {
  const _DisplayPermissionCard({
    required this.icon,
    required this.title,
    required this.badgeLabel,
    required this.description,
    required this.granted,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
  });

  final IconData icon;
  final String title;
  final String badgeLabel;
  final String description;
  final bool granted;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;

  @override
  Widget build(BuildContext context) {
    final accent = granted ? AppColors.callHighlight : AppColors.brandPrimary;
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: granted ? AppColors.callHighlight : borderColor,
          width: granted ? 1.5 : 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.headerTitle.copyWith(
                          color: primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (granted
                                    ? AppColors.callHighlight
                                    : AppColors.recallPulse)
                                .withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        granted
                            ? (badgeLabel == '자동 적용' ? '자동 적용' : '허용됨')
                            : badgeLabel,
                        style: AppTypography.caption.copyWith(
                          color: granted
                              ? AppColors.callHighlight
                              : AppColors.recallPulse,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: AppTypography.caption.copyWith(
                    color: secondaryText,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisplayPrivacyConsentCard extends StatelessWidget {
  const _DisplayPrivacyConsentCard({
    required this.agreed,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
    required this.onChanged,
    required this.onViewPolicy,
  });

  final bool agreed;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;
  final ValueChanged<bool> onChanged;
  final VoidCallback onViewPolicy;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: agreed ? AppColors.callHighlight : borderColor,
          width: agreed ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onChanged(!agreed),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: <Widget>[
              Checkbox(
                value: agreed,
                onChanged: (v) => onChanged(v ?? false),
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '[필수] 개인정보처리방침 및 면책 조항 동의',
                      style: AppTypography.caption.copyWith(
                        color: primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '로컬 전광판 운영 및 블루투스 통신 면책 사항을 확인합니다.',
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewPolicy,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text('전문 보기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DisplayPrivacyPolicyDialog extends StatelessWidget {
  const DisplayPrivacyPolicyDialog({super.key, this.showAgreeButton = true});

  final bool showAgreeButton;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final borderColor = isDark
        ? AppColors.borderSubtleDark
        : AppColors.borderSubtleLight;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 12),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      '개인정보처리방침 및 면책 조항',
                      style: AppTypography.headerTitle,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '1. 개인정보 미수집 및 로컬 저장 안내',
                      style: AppTypography.caption.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '순번표시하기는 고객의 이름·연락처 등 개인 식별 정보를 수집·저장하지 않으며, 전광판 표시 설정과 마지막 수신 순번 스냅샷만 이용자 단말기 내부에 보관합니다.',
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.recallPulse.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.recallPulse.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '2. 필수 면책 조항 (로컬 전광판 운영 책임 한계)',
                            style: AppTypography.caption.copyWith(
                              fontSize: 14,
                              color: AppColors.recallPulse,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '• 본 앱은 로컬 단말기에서 블루투스로 호출 번호를 표시하는 보조 전광판 도구입니다.\n'
                            '• 전파 간섭, 기기 간 거리, OS 절전 정책, 단말기 고장·전원 차단 등으로 인한 연결 끊김, 호출 번호 미표시, 알림음 미재생, 표시 지연 및 이로 인한 영업 손실·고객 분쟁에 대해 개발자의 고의 또는 중대한 과실이 없는 한 법적 책임을 지지 않습니다.\n'
                            '• 실제 고객 응대 및 호출 확인 책임은 매장 운영자(이용자)에게 있습니다.',
                            style: AppTypography.caption.copyWith(height: 1.55),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '전체 개인정보처리방침 웹페이지',
                            style: AppTypography.caption.copyWith(
                              color: secondaryText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            AppConstants.privacyPolicyUrl,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: showAgreeButton
                  ? Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('닫기'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('동의하고 닫기'),
                          ),
                        ),
                      ],
                    )
                  : FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('확인'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
