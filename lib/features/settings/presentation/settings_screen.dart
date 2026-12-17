import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info/app_version_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../display_board/presentation/display_board_view_model.dart';

/// Display board settings screen for store title, display name, counter filter,
/// chime sound, and theme.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _announcementCtrl;
  bool _initialized = false;
  String _appVersion = AppConstants.fallbackAppVersion;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _displayNameCtrl = TextEditingController();
    _announcementCtrl = TextEditingController();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final version = await AppVersionService.getCurrentVersion();
    if (!mounted) return;
    setState(() => _appVersion = version);
  }

  Future<void> _openVersionCheckDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _DisplayVersionCheckDialog(currentVersion: _appVersion),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _displayNameCtrl.dispose();
    _announcementCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    if (!_initialized) {
      _titleCtrl.text = ui.storeTitle;
      _displayNameCtrl.text = ui.displayName;
      _announcementCtrl.text = ui.announcement;
      _initialized = true;
    }

    final counters = ui.snapshot.counters;

    return Scaffold(
      appBar: AppBar(title: const Text('순번표시하기 설정')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile.adaptive(
                  title: const Text('어두운 전광판 테마 (고대비 Dark)'),
                  subtitle: const Text(
                    '기본값은 밝은 톤이며, 어두운 환경에서는 Dark 모드를 켤 수 있습니다.',
                  ),
                  value: ui.isDarkMode,
                  onChanged: (v) => ref
                      .read(displayBoardViewModelProvider.notifier)
                      .updateSettings(isDarkMode: v),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('순번 호출 알림음'),
                  subtitle: const Text('새 순번이 호출될 때 알림음을 울립니다.'),
                  value: ui.soundEnabled,
                  onChanged: (v) => ref
                      .read(displayBoardViewModelProvider.notifier)
                      .updateSettings(soundEnabled: v),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('창구 안내 표시'),
                  subtitle: const Text('끄면 창구 구분 없이 번호와 "입장해 주세요" 안내만 표시합니다.'),
                  value: ui.showCounterName,
                  onChanged: (v) => ref
                      .read(displayBoardViewModelProvider.notifier)
                      .updateSettings(showCounterName: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('표시 창구 선택', style: AppTypography.headerTitle),
                  const SizedBox(height: 6),
                  const Text(
                    '전체 창구를 동시에 표시하거나, 원하는 창구를 여러 개 선택해 동시에 표시할 수 있습니다.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilterChip(
                        label: const Text('전체 창구 (동시 표시)'),
                        selected: ui.selectedCounterIds.isEmpty,
                        onSelected: (_) => ref
                            .read(displayBoardViewModelProvider.notifier)
                            .updateSettings(clearCounterFilter: true),
                      ),
                      for (final c in counters)
                        FilterChip(
                          label: Text(c.name),
                          selected: ui.selectedCounterIds.contains(c.id),
                          onSelected: (_) => ref
                              .read(displayBoardViewModelProvider.notifier)
                              .toggleCounterSelection(c.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    controller: _displayNameCtrl,
                    decoration: const InputDecoration(
                      labelText: '이 전광판 단말 이름 (순번관리하기에 표시)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: '상단 매장/안내 타이틀',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _announcementCtrl,
                    decoration: const InputDecoration(
                      labelText: '하단 안내 문구',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(displayBoardViewModelProvider.notifier)
                          .updateSettings(
                            displayName: _displayNameCtrl.text.trim(),
                            storeTitle: _titleCtrl.text.trim(),
                            announcement: _announcementCtrl.text.trim(),
                          );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('전광판 설정을 저장했습니다.')),
                      );
                    },
                    child: const Text('저장'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.system_update_rounded),
                  title: const Text('버전 및 업데이트'),
                  subtitle: Text('현재 버전 v$_appVersion · 최신 버전 확인'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _openVersionCheckDialog,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('오픈소스 라이선스'),
                  subtitle: const Text('앱에 사용된 오픈소스 소프트웨어 라이선스 고지'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: 'v$_appVersion',
                      applicationLegalese: '© Grepiu. All rights reserved.',
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisplayVersionCheckDialog extends StatefulWidget {
  const _DisplayVersionCheckDialog({required this.currentVersion});

  final String currentVersion;

  @override
  State<_DisplayVersionCheckDialog> createState() =>
      _DisplayVersionCheckDialogState();
}

class _DisplayVersionCheckDialogState
    extends State<_DisplayVersionCheckDialog> {
  late final Future<String?> _latestVersionFuture;

  @override
  void initState() {
    super.initState();
    _latestVersionFuture = AppVersionService.checkLatestVersion();
  }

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

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: FutureBuilder<String?>(
            future: _latestVersionFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      CircularProgressIndicator(),
                      SizedBox(height: 14),
                      Text('최신 버전을 확인하고 있습니다...', style: AppTypography.caption),
                    ],
                  ),
                );
              }

              final latestVersion = snapshot.data;
              final currentVersion = widget.currentVersion;
              final updateAvailable = AppVersionService.isUpdateAvailable(
                latestVersion,
                currentVersion,
              );
              final isCurrentOrNewer =
                  latestVersion != null && !updateAvailable;

              final IconData icon;
              final String title;
              final Color iconColor;
              final String? message;

              if (isCurrentOrNewer) {
                icon = Icons.check_circle_rounded;
                title = '최신 버전입니다';
                iconColor = AppColors.callHighlight;
                message =
                    AppVersionService.compareVersions(
                          currentVersion,
                          latestVersion,
                        ) >
                        0
                    ? '현재 설치된 버전 (v$currentVersion)이 스토어 버전 (v$latestVersion)보다 최신입니다.'
                    : null;
              } else if (updateAvailable) {
                icon = Icons.system_update_rounded;
                title = '업데이트가 있습니다';
                iconColor = AppColors.recallPulse;
                message =
                    '최신 버전 (v$latestVersion)이 출시되었습니다.\n현재 버전 (v$currentVersion)에서 업데이트해 주세요.';
              } else {
                icon = Icons.error_outline_rounded;
                title = '버전 확인 실패';
                iconColor = AppColors.recallPulse;
                message = '네트워크 상태를 확인한 뒤 다시 시도해 주세요.';
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(icon, color: iconColor, size: 46),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: AppTypography.headerTitle,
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
                        if (latestVersion != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              const Text('최신 버전', style: AppTypography.caption),
                              Text(
                                'v$latestVersion',
                                style: AppTypography.headerTitle.copyWith(
                                  fontSize: 14,
                                  fontFeatures: AppTypography.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (message != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      message,
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (updateAvailable)
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text('닫기'),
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
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                            ),
                            label: const Text('업데이트 하기'),
                          ),
                        ),
                      ],
                    )
                  else
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('확인'),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
