import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_version_service.dart';

/// Checks for a newer app version on startup and displays an update prompt
/// modal ONLY when a newer version is available.
///
/// Designed to be awaited before any secondary startup checkpoint modal.
Future<void> showStartupUpdateDialogIfNeeded(
  BuildContext context, {
  Future<String> Function()? getCurrentVersion,
  Future<String?> Function()? checkLatestVersion,
}) async {
  final currentVersion =
      await (getCurrentVersion ?? AppVersionService.getCurrentVersion)();
  final latestVersion =
      await (checkLatestVersion ?? AppVersionService.checkLatestVersion)();
  if (!context.mounted) return;
  if (!AppVersionService.isUpdateAvailable(latestVersion, currentVersion)) {
    return;
  }

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => AppUpdatePromptDialog(
      currentVersion: currentVersion,
      latestVersion: latestVersion!,
    ),
  );
}

/// Commercial-grade update notice modal shown on app launch when a newer
/// version is published on the store.
class AppUpdatePromptDialog extends StatelessWidget {
  const AppUpdatePromptDialog({
    super.key,
    required this.currentVersion,
    required this.latestVersion,
  });

  final String currentVersion;
  final String latestVersion;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceElevated = isDark
        ? AppColors.bgElevatedDark
        : AppColors.bgElevatedLight;
    final borderColor = isDark
        ? AppColors.borderSubtleDark
        : AppColors.borderSubtleLight;
    final secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final badgeBg = isDark
        ? AppColors.recallPulseSoftDark
        : AppColors.recallPulseSoftLight;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.system_update_rounded,
                    color: AppColors.recallPulse,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '새 버전이 출시되었습니다',
                style: AppTypography.headerTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                '안정적인 전광판 운영을 위해 최신 버전으로 업데이트해 주세요.',
                style: AppTypography.caption.copyWith(color: secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text('현재 버전', style: AppTypography.caption),
                        Text(
                          'v$currentVersion',
                          style: AppTypography.headerTitle.copyWith(
                            fontSize: 14,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text('최신 버전', style: AppTypography.caption),
                        Text(
                          'v$latestVersion',
                          style: AppTypography.headerTitle.copyWith(
                            fontSize: 14,
                            color: AppColors.brandPrimary,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('나중에'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () async {
                        await AppVersionService.openPlayStore();
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('업데이트 하기'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
