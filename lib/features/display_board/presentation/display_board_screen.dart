import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info/app_update_dialog.dart';
import '../../../core/ble/ble_central_gateway.dart';
import '../../../core/display/screen_keep_on_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/rolling_number_text.dart';
import '../../connection/presentation/widgets/display_connection_check_dialog.dart';
import '../domain/queue_display_snapshot.dart';
import 'display_board_view_model.dart';

/// Main bank-style display board screen for 순번표시하기 (Sunbeon Display).
class DisplayBoardScreen extends ConsumerStatefulWidget {
  const DisplayBoardScreen({super.key});

  @override
  ConsumerState<DisplayBoardScreen> createState() => _DisplayBoardScreenState();
}

class _DisplayBoardScreenState extends ConsumerState<DisplayBoardScreen>
    with WidgetsBindingObserver {
  bool _isConnectionModalOpen = false;
  bool _startupCheckDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ScreenKeepOnService.restoreSavedPreference());
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_runStartupFlow());
    });
  }

  /// Runs version check first; only after it completes (and user dismisses
  /// any update prompt) does the paired-device checkpoint modal run.
  Future<void> _runStartupFlow() async {
    if (!mounted) return;
    await showStartupUpdateDialogIfNeeded(context);
    if (!mounted) return;
    await _maybeShowConnectionCheckModal(DisplayCheckTrigger.startup);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_maybeShowConnectionCheckModal(DisplayCheckTrigger.resume));
    }
  }

  Future<void> _maybeShowConnectionCheckModal(
    DisplayCheckTrigger trigger, {
    String? alertMessage,
  }) async {
    if (!mounted || _isConnectionModalOpen) return;
    if (trigger == DisplayCheckTrigger.startup && _startupCheckDone) return;
    if (trigger == DisplayCheckTrigger.startup) {
      _startupCheckDone = true;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    await ref.read(displayBoardViewModelProvider.notifier).ensureInitialized();
    if (!mounted || _isConnectionModalOpen) return;

    final ui = ref.read(displayBoardViewModelProvider);
    final hasPairedManager =
        ui.connectedDeviceId != null && ui.connectedDeviceId!.isNotEmpty;

    if (trigger != DisplayCheckTrigger.disconnect && !hasPairedManager) {
      return;
    }

    _isConnectionModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: trigger != DisplayCheckTrigger.disconnect,
        builder: (_) => DisplayConnectionCheckDialog(
          trigger: trigger,
          alertMessage: alertMessage,
          onOpenSettings: () {
            if (mounted) context.push('/connection');
          },
        ),
      );
    } finally {
      _isConnectionModalOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    final snapshot = ui.effectiveSnapshot;

    ref.listen<int>(
      displayBoardViewModelProvider.select((s) => s.disconnectAlertTick),
      (prev, next) {
        if (prev != null && next > prev) {
          final msg = ref
              .read(displayBoardViewModelProvider)
              .disconnectAlertMessage;
          unawaited(
            _maybeShowConnectionCheckModal(
              DisplayCheckTrigger.disconnect,
              alertMessage: msg,
            ),
          );
        }
      },
    );
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width >= size.height;
    final isCompactMobile = size.shortestSide < 420;
    final outerPadding = isCompactMobile ? 12.0 : 20.0;

    final bgColor = ui.isDarkMode
        ? AppColors.bgCanvasDark
        : AppColors.bgCanvasLight;
    final cardColor = ui.isDarkMode
        ? AppColors.bgSurfaceDark
        : AppColors.bgSurfaceLight;
    final primaryText = ui.isDarkMode
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final secondaryText = ui.isDarkMode
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryText,
        title: Text(
          ui.storeTitle,
          style: AppTypography.headerTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          _ConnectionStatusPill(
            status: ui.connectionStatus,
            deviceName: ui.connectedDeviceName,
            onTap: () => context.push('/connection'),
          ),
          IconButton(
            tooltip: '설정',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(outerPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: isLandscape
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: _HeroCallCard(
                              snapshot: snapshot,
                              highlight: ui.callHighlightActive,
                              showAllCountersGrid:
                                  ui.showCounterName &&
                                  (snapshot.counters.length > 1 ||
                                      snapshot.counterCalls.length > 1),
                              showCounterName: ui.showCounterName,
                              cardColor: cardColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: _SideStatusPanel(
                              snapshot: snapshot,
                              cardColor: cardColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                              isDark: ui.isDarkMode,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: _HeroCallCard(
                              snapshot: snapshot,
                              highlight: ui.callHighlightActive,
                              showAllCountersGrid:
                                  ui.showCounterName &&
                                  (snapshot.counters.length > 1 ||
                                      snapshot.counterCalls.length > 1),
                              showCounterName: ui.showCounterName,
                              cardColor: cardColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            flex: 2,
                            child: _SideStatusPanel(
                              snapshot: snapshot,
                              cardColor: cardColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                              isDark: ui.isDarkMode,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              Card(
                color: cardColor,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.campaign_rounded,
                        color: AppColors.brandAccent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ui.announcement,
                          style: AppTypography.headerTitle.copyWith(
                            color: primaryText,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionStatusPill extends StatelessWidget {
  const _ConnectionStatusPill({
    required this.status,
    required this.deviceName,
    required this.onTap,
  });

  final DisplayConnectionStatus status;
  final String? deviceName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, color) = switch (status) {
      DisplayConnectionStatus.connected => (
        deviceName ?? '연결됨',
        AppColors.callHighlight,
      ),
      DisplayConnectionStatus.scanning ||
      DisplayConnectionStatus.connecting ||
      DisplayConnectionStatus.reconnecting => ('연결 중', AppColors.recallPulse),
      DisplayConnectionStatus.disconnected => (
        '연결 끊김',
        AppColors.connectionLost,
      ),
      DisplayConnectionStatus.idle => (
        '연결 설정',
        isDark ? AppColors.textMutedDark : AppColors.textSecondaryLight,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.bluetooth_rounded, size: 15, color: color),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  label,
                  style: AppTypography.caption.copyWith(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCallCard extends StatelessWidget {
  const _HeroCallCard({
    required this.snapshot,
    required this.highlight,
    required this.showAllCountersGrid,
    required this.showCounterName,
    required this.cardColor,
    required this.primaryText,
    required this.secondaryText,
  });

  final QueueDisplaySnapshot snapshot;
  final bool highlight;
  final bool showAllCountersGrid;
  final bool showCounterName;
  final Color cardColor;
  final Color primaryText;
  final Color secondaryText;

  @override
  Widget build(BuildContext context) {
    final signalColor = snapshot.isRecall
        ? AppColors.recallPulse
        : AppColors.callHighlight;
    final isDark = cardColor == AppColors.bgSurfaceDark;
    final tileBg = isDark
        ? AppColors.bgElevatedDark
        : AppColors.bgElevatedLight;
    final tileBorder = isDark
        ? AppColors.borderSubtleDark
        : AppColors.borderSubtleLight;

    final callByCounterId = <String, CounterCallSummary>{
      for (final c in snapshot.counterCalls) c.counterId: c,
    };
    final counterEntries = snapshot.counters.isNotEmpty
        ? snapshot.counters
        : snapshot.counterCalls
              .map((c) => CounterInfo(id: c.counterId, name: c.counterName))
              .toList();

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: AppMotion.normal,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: highlight ? signalColor : tileBorder,
            width: highlight ? 3 : 1,
          ),
          boxShadow: isDark
              ? null
              : <BoxShadow>[
                  BoxShadow(
                    color: AppColors.textPrimaryLight.withValues(alpha: 0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 260;
            final pad = isCompact ? 12.0 : 20.0;
            final gridMaxHeight = (constraints.maxHeight * 0.24).clamp(
              44.0,
              180.0,
            );

            return Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      Text(
                        '현재 호출 번호',
                        style: AppTypography.headerTitle.copyWith(
                          fontSize: isCompact ? 14 : null,
                          color: secondaryText,
                        ),
                      ),
                      if (snapshot.currentCalledNumber > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.callHighlight.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.callHighlight),
                          ),
                          child: Text(
                            '입장 가능',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.callHighlight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (snapshot.isRecall)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.recallPulse,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '재호출',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: isCompact ? 4 : 8),
                  Expanded(
                    child: SizedBox.expand(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: RollingNumberText(
                            snapshot.currentFormattedNumber,
                            style: AppTypography.heroCallNumber.copyWith(
                              color: signalColor,
                              fontSize: 240,
                              height: 0.98,
                              letterSpacing: -4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: isCompact ? 4 : 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      snapshot.currentCalledNumber == 0
                          ? (!showCounterName ||
                                    snapshot.currentCounterName.isEmpty ||
                                    snapshot.currentCounterId == '__all__'
                                ? '순번관리하기 연결 대기 중'
                                : '${snapshot.currentCounterName} 호출 대기 중')
                          : (!showCounterName ||
                                    snapshot.currentCounterName.isEmpty ||
                                    snapshot.currentCounterId == '__all__'
                                ? '입장해 주세요'
                                : '${snapshot.currentCounterName}로 오세요'),
                      style: AppTypography.heroCounterGuide.copyWith(
                        fontSize: isCompact ? 20 : null,
                        color: primaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (showAllCountersGrid &&
                      counterEntries.isNotEmpty) ...<Widget>[
                    SizedBox(height: isCompact ? 6 : 14),
                    Divider(height: 1, color: tileBorder),
                    SizedBox(height: isCompact ? 6 : 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: gridMaxHeight),
                      child: SingleChildScrollView(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: counterEntries.map((counter) {
                            final activeCall = callByCounterId[counter.id];
                            final isLatest =
                                activeCall != null &&
                                snapshot.currentCounterId == counter.id;
                            return Container(
                              constraints: const BoxConstraints(
                                minWidth: 132,
                                maxWidth: 180,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isLatest
                                    ? signalColor.withValues(alpha: 0.14)
                                    : tileBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isLatest ? signalColor : tileBorder,
                                  width: isLatest ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    counter.name,
                                    style: AppTypography.caption.copyWith(
                                      color: isLatest
                                          ? signalColor
                                          : secondaryText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      activeCall != null
                                          ? '${activeCall.currentFormattedNumber}번'
                                          : '대기 중',
                                      style: AppTypography.headerTitle.copyWith(
                                        color: activeCall != null
                                            ? (isLatest
                                                  ? signalColor
                                                  : primaryText)
                                            : secondaryText,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures:
                                            AppTypography.tabularFeatures,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SideStatusPanel extends StatelessWidget {
  const _SideStatusPanel({
    required this.snapshot,
    required this.cardColor,
    required this.primaryText,
    required this.secondaryText,
    required this.isDark,
  });

  final QueueDisplaySnapshot snapshot;
  final Color cardColor;
  final Color primaryText;
  final Color secondaryText;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final chipBg = isDark
        ? AppColors.bgElevatedDark
        : AppColors.bgElevatedLight;

    return RepaintBoundary(
      child: Card(
        color: cardColor,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 270;
            final pad = isCompact ? 12.0 : 20.0;
            final gap = isCompact ? 8.0 : 14.0;

            final nextWaiter = snapshot.nextWaiting.firstOrNull;
            final remainingWaiters = snapshot.nextWaiting.length > 1
                ? snapshot.nextWaiting.sublist(1)
                : const <String>[];

            final headerSection = <Widget>[
              Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '현재 ${snapshot.lastIssuedFormattedNumber}번까지 발권',
                      style: AppTypography.statusMetric.copyWith(
                        fontSize: isCompact ? 20 : null,
                        color: AppColors.brandAccent,
                      ),
                    ),
                  ),
                  Text(
                    '대기 ${snapshot.waitingCount}팀',
                    style: AppTypography.statusMetric.copyWith(
                      fontSize: isCompact ? 20 : null,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
              SizedBox(height: gap),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isCompact ? 10 : 14),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.brandPrimary.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            '다음 대기자',
                            style: AppTypography.headerTitle.copyWith(
                              color: AppColors.brandAccent,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '곧 호출',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.brandAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isCompact ? 4 : 8),
                    if (nextWaiter == null)
                      Text(
                        '대기 중인 순번이 없습니다.',
                        style: AppTypography.caption.copyWith(
                          color: secondaryText,
                        ),
                      )
                    else
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$nextWaiter번',
                          style: AppTypography.recentCallNumber.copyWith(
                            fontSize: isCompact ? 30 : 44,
                            color: primaryText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: gap),
              Text(
                '대기자 목록',
                style: AppTypography.headerTitle.copyWith(color: secondaryText),
              ),
              const SizedBox(height: 8),
            ];

            Widget buildWaiterRow(String numberStr, int orderIndex) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '$numberStr번',
                      style: AppTypography.recentCallNumber.copyWith(
                        fontSize: isCompact ? 24 : 32,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '대기 $orderIndex번째',
                        style: AppTypography.headerTitle.copyWith(
                          color: secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }

            final emptyWaitersMessage = nextWaiter == null
                ? '대기 중인 순번이 없습니다.'
                : '다음 대기자 외 추가 대기자가 없습니다.';

            if (isCompact) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ...headerSection,
                    if (remainingWaiters.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          emptyWaitersMessage,
                          style: AppTypography.caption.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < remainingWaiters.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        buildWaiterRow(remainingWaiters[i], i + 2),
                      ],
                  ],
                ),
              );
            }

            return Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ...headerSection,
                  Expanded(
                    child: remainingWaiters.isEmpty
                        ? Center(
                            child: Text(
                              emptyWaitersMessage,
                              style: AppTypography.caption.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: remainingWaiters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 6),
                            itemBuilder: (ctx, i) =>
                                buildWaiterRow(remainingWaiters[i], i + 2),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
