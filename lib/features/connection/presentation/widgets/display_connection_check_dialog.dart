import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ble/ble_central_gateway.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../display_board/presentation/display_board_view_model.dart';

enum DisplayCheckTrigger { startup, resume, disconnect }

/// Commercial-grade modal shown on app startup, foreground resume, or
/// connection drop when a Manager hub is paired, to verify connection and sync.
class DisplayConnectionCheckDialog extends ConsumerStatefulWidget {
  const DisplayConnectionCheckDialog({
    super.key,
    required this.trigger,
    this.alertMessage,
    this.onOpenSettings,
  });

  final DisplayCheckTrigger trigger;
  final String? alertMessage;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<DisplayConnectionCheckDialog> createState() =>
      _DisplayConnectionCheckDialogState();
}

class _DisplayConnectionCheckDialogState
    extends ConsumerState<DisplayConnectionCheckDialog> {
  bool _isChecking = true;
  bool _syncSucceeded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runCheckAndSync();
    });
  }

  Future<void> _runCheckAndSync() async {
    if (!mounted) return;
    setState(() => _isChecking = true);
    final ok = await ref
        .read(displayBoardViewModelProvider.notifier)
        .checkConnectionAndSync();
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _syncSucceeded = ok;
    });
  }

  String _titleForTrigger() {
    return switch (widget.trigger) {
      DisplayCheckTrigger.startup => '연동 기기 상태 점검',
      DisplayCheckTrigger.resume => '연동 기기 연결 확인',
      DisplayCheckTrigger.disconnect => '블루투스 재접속 및 동기화',
    };
  }

  String _subtitleForTrigger() {
    return switch (widget.trigger) {
      DisplayCheckTrigger.startup => '앱 시작 시 순번관리하기 연결 상태와 최신 순번을 확인합니다.',
      DisplayCheckTrigger.resume => '화면 복귀 시 순번관리하기 연결과 순번 동기화를 다시 확인합니다.',
      DisplayCheckTrigger.disconnect =>
        widget.alertMessage ?? '순번관리하기와 연결이 끊겼습니다. 재접속 후 순번 동기화를 확인해 주세요.',
    };
  }

  (String label, Color color) _statusDisplay(DisplayConnectionStatus status) {
    return switch (status) {
      DisplayConnectionStatus.connected => ('접속 완료', AppColors.callHighlight),
      DisplayConnectionStatus.scanning ||
      DisplayConnectionStatus.connecting ||
      DisplayConnectionStatus.reconnecting => ('연결 시도 중', AppColors.recallPulse),
      DisplayConnectionStatus.disconnected => (
        '연결 끊김',
        AppColors.connectionLost,
      ),
      DisplayConnectionStatus.idle => ('연결 대기 중', AppColors.recallPulse),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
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
    final isDisconnect = widget.trigger == DisplayCheckTrigger.disconnect;
    final headerBg = isDisconnect
        ? (isDark
              ? AppColors.recallPulseSoftDark
              : AppColors.recallPulseSoftLight)
        : (isDark
              ? AppColors.brandPrimarySoftDark
              : AppColors.brandPrimarySoftLight);
    final headerColor = isDisconnect
        ? AppColors.recallPulse
        : AppColors.brandPrimary;

    final (statusLabel, statusColor) = _statusDisplay(ui.connectionStatus);
    final selectedCounterCount = ui.selectedCounterIds.length;
    final filterSummary = selectedCounterCount == 0
        ? '전체 창구 표시'
        : '선택 창구 $selectedCounterCount개 표시';

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: headerBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isDisconnect
                          ? Icons.bluetooth_disabled_rounded
                          : Icons.bluetooth_connected_rounded,
                      color: headerColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _titleForTrigger(),
                          style: AppTypography.headerTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _subtitleForTrigger(),
                          style: AppTypography.caption.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.hub_rounded,
                      size: 20,
                      color: _isChecking
                          ? AppColors.brandPrimary
                          : statusColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            ui.connectedDeviceName ?? '연동된 순번관리하기 없음',
                            style: AppTypography.headerTitle.copyWith(
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isChecking
                                ? '연결 상태 점검 및 최신 순번 동기화 중...'
                                : (_syncSucceeded
                                      ? '$statusLabel · 최신 순번 동기화 완료'
                                      : statusLabel),
                            style: AppTypography.caption.copyWith(
                              color: _isChecking ? secondaryText : statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (!_isChecking && ui.lastError != null) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              ui.lastError!,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.connectionLost,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_isChecking)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(
                        _syncSucceeded
                            ? Icons.check_circle_rounded
                            : Icons.warning_amber_rounded,
                        color: _syncSucceeded
                            ? AppColors.callHighlight
                            : AppColors.recallPulse,
                        size: 22,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.tv_rounded,
                      size: 18,
                      color: AppColors.brandPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${ui.displayName} · $filterSummary',
                        style: AppTypography.caption.copyWith(
                          color: secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  if (widget.onOpenSettings != null)
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onOpenSettings!();
                      },
                      child: const Text('연결 설정'),
                    ),
                  OutlinedButton.icon(
                    onPressed: _isChecking ? null : _runCheckAndSync,
                    icon: const Icon(Icons.sync_rounded, size: 16),
                    label: const Text('재접속 · 동기화'),
                  ),
                  FilledButton(
                    onPressed: () {
                      ref
                          .read(displayBoardViewModelProvider.notifier)
                          .clearDisconnectAlert();
                      Navigator.pop(context);
                    },
                    child: const Text('확인'),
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
