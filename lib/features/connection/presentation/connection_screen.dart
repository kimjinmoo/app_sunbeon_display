import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ble/ble_central_gateway.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../display_board/presentation/display_board_view_model.dart';

/// BLE (GMP-1) connection, device identity, and demo simulator screen.
class ConnectionScreen extends ConsumerStatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConsumerState<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends ConsumerState<ConnectionScreen> {
  StreamSubscription<List<DiscoveredManagerDevice>>? _scanSub;
  List<DiscoveredManagerDevice> _devices = const <DiscoveredManagerDevice>[];
  bool _scanning = false;
  bool _hasScanned = false;
  bool _syncing = false;
  bool _disconnecting = false;
  String? _connectingDeviceId;
  int _demoCounter = 1;

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }

  Future<void> _startScan() async {
    final gateway = ref.read(displayTransportGatewayProvider);
    final granted = await gateway.ensurePermissions();
    if (!granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('블루투스 스캔/연결 권한이 필요합니다.')));
      return;
    }

    await _scanSub?.cancel();
    setState(() {
      _scanning = true;
      _hasScanned = true;
      _devices = const <DiscoveredManagerDevice>[];
    });
    _scanSub = gateway.scanManagers().listen(
      (list) {
        if (!mounted) return;
        setState(() => _devices = list);
      },
      onDone: () {
        if (mounted) setState(() => _scanning = false);
      },
      onError: (_) {
        if (mounted) setState(() => _scanning = false);
      },
    );
  }

  Future<void> _openRenameDialog(String currentName) async {
    final nextName = await showDialog<String>(
      context: context,
      builder: (_) => _EditDisplayNameDialog(initialName: currentName),
    );
    if (nextName == null || nextName == currentName || !mounted) return;

    final hasPaired =
        ref.read(displayBoardViewModelProvider).connectedDeviceId != null;
    final synced = await ref
        .read(displayBoardViewModelProvider.notifier)
        .updateDisplayName(nextName);
    if (!mounted) return;

    final message = hasPaired
        ? (synced
              ? '내 디바이스 이름을 "$nextName"(으)로 변경하고 순번관리하기에 실시간 반영했습니다.'
              : '내 디바이스 이름을 "$nextName"(으)로 저장했습니다. 연결 복구 시 자동 반영됩니다.')
        : '내 디바이스 이름을 "$nextName"(으)로 저장했습니다.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleManualSyncOrReconnect() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      final ok = await ref
          .read(displayBoardViewModelProvider.notifier)
          .checkConnectionAndSync();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? '순번관리하기와 최신 순번을 동기화했습니다.'
                : '순번관리하기 연결을 확인하지 못했습니다. 백그라운드에서 자동 재연결을 계속 시도합니다.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _handleConnect(DiscoveredManagerDevice device) async {
    if (_connectingDeviceId != null || _disconnecting) return;
    await _scanSub?.cancel();
    setState(() {
      _scanning = false;
      _connectingDeviceId = device.id;
    });
    try {
      await ref
          .read(displayBoardViewModelProvider.notifier)
          .connectToManager(deviceId: device.id, deviceName: device.name);
      if (!mounted) return;
      final connected =
          ref.read(displayBoardViewModelProvider).connectionStatus ==
          DisplayConnectionStatus.connected;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            connected
                ? '${device.name}에 연결되었습니다.'
                : '${device.name} 연결을 시도하고 있습니다.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _connectingDeviceId = null);
      }
    }
  }

  Future<void> _handleDisconnect() async {
    if (_disconnecting || _connectingDeviceId != null) return;
    setState(() => _disconnecting = true);
    try {
      await ref.read(displayBoardViewModelProvider.notifier).disconnect();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('순번관리하기 연결을 해제했습니다.')));
    } finally {
      if (mounted) {
        setState(() => _disconnecting = false);
      }
    }
  }

  String _statusLabel(DisplayConnectionStatus status) {
    return switch (status) {
      DisplayConnectionStatus.connected => '연결됨 · 실시간 자동 동기화 중',
      DisplayConnectionStatus.scanning => '주변 순번관리하기 검색 중',
      DisplayConnectionStatus.connecting => '순번관리하기 연결 중',
      DisplayConnectionStatus.reconnecting => '자동 재연결 및 동기화 시도 중',
      DisplayConnectionStatus.disconnected => '연결 끊김 · 자동 재연결 대기 중',
      DisplayConnectionStatus.idle => '연결 대기 중',
    };
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    final isConnected =
        ui.connectionStatus == DisplayConnectionStatus.connected;
    final isTransitioning =
        _connectingDeviceId != null ||
        _disconnecting ||
        ui.connectionStatus == DisplayConnectionStatus.scanning ||
        ui.connectionStatus == DisplayConnectionStatus.connecting ||
        ui.connectionStatus == DisplayConnectionStatus.reconnecting;
    final hasPaired = ui.connectedDeviceId != null;

    return Scaffold(
      appBar: AppBar(title: const Text('순번관리하기 연결 (BLE)')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.tv_rounded,
                    color: AppColors.brandPrimary,
                  ),
                  title: const Text(
                    '내 디바이스 이름',
                    style: AppTypography.headerTitle,
                  ),
                  subtitle: Text(
                    '${ui.displayName} (${ui.clientId ?? '-'})\n변경 즉시 연결된 순번관리하기에 실시간 반영됩니다.',
                  ),
                  isThreeLine: true,
                  trailing: FilledButton.tonalIcon(
                    onPressed: () => _openRenameDialog(ui.displayName),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('이름 변경'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: isTransitioning
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            )
                          : Icon(
                              Icons.bluetooth_connected_rounded,
                              color: isConnected
                                  ? AppColors.callHighlight
                                  : AppColors.recallPulse,
                            ),
                      title: Text(
                        ui.connectedDeviceName ?? '연결된 순번관리하기 없음',
                        style: AppTypography.headerTitle,
                      ),
                      subtitle: Text(
                        _disconnecting
                            ? '상태: 연결 해제 중...'
                            : '상태: ${_statusLabel(ui.connectionStatus)}${ui.lastError != null ? '\n${ui.lastError}' : ''}',
                      ),
                      trailing: hasPaired
                          ? TextButton(
                              onPressed:
                                  (_disconnecting ||
                                      _connectingDeviceId != null)
                                  ? null
                                  : _handleDisconnect,
                              child: _disconnecting
                                  ? const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Text('해제 중...'),
                                      ],
                                    )
                                  : const Text('연결 해제'),
                            )
                          : null,
                    ),
                    if (hasPaired)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed:
                                (_syncing ||
                                    _disconnecting ||
                                    _connectingDeviceId != null)
                                ? null
                                : _handleManualSyncOrReconnect,
                            icon: _syncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              isConnected ? '최신 순번 동기화' : '지금 재연결 · 동기화',
                            ),
                          ),
                        ),
                      ),
                    if (isTransitioning)
                      const LinearProgressIndicator(minHeight: 3),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    (_scanning || _disconnecting || _connectingDeviceId != null)
                    ? null
                    : _startScan,
                icon: _scanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bluetooth_searching_rounded),
                label: Text(_scanning ? '주변 순번관리하기 검색 중...' : '주변 순번관리하기 찾기'),
              ),
              const SizedBox(height: 12),
              if (_hasScanned && !_scanning && _devices.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.recallPulse,
                    ),
                    title: Text('주변에서 순번관리하기를 찾지 못했습니다'),
                    subtitle: Text(
                      '순번관리하기 앱에서 블루투스 연동이 켜져 있는지 확인한 뒤 다시 검색해 주세요.',
                    ),
                  ),
                ),
              for (final d in _devices)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bluetooth_rounded),
                    title: Text(d.name),
                    subtitle: Text('${d.id} · 신호 ${d.rssi} dBm'),
                    trailing: FilledButton.tonal(
                      onPressed: (_connectingDeviceId != null || _disconnecting)
                          ? null
                          : () => _handleConnect(d),
                      child: _connectingDeviceId == d.id
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Text('연결 중...'),
                              ],
                            )
                          : const Text('연결'),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.play_circle_outline_rounded),
                  title: const Text('전광판 데모 호출 테스트'),
                  subtitle: Text(
                    '다음 데모 번호: ${_demoCounter.toString().padLeft(3, '0')}',
                  ),
                  trailing: FilledButton(
                    onPressed: () {
                      ref
                          .read(displayBoardViewModelProvider.notifier)
                          .simulateDemoCall(_demoCounter++);
                    },
                    child: const Text('호출 테스트'),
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

class _EditDisplayNameDialog extends StatefulWidget {
  const _EditDisplayNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<_EditDisplayNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      Navigator.pop(context, trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('내 디바이스 이름 변경'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '순번관리하기에 표시되는 전광판 단말 이름입니다. 변경 즉시 연결된 순번관리하기에 실시간 반영됩니다.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: '디바이스 이름 (예: 로비 TV, 2번 창구 전광판)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _submit, child: const Text('저장 및 동기화')),
      ],
    );
  }
}
