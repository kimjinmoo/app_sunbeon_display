import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ble/ble_central_gateway.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../display_board/presentation/display_board_view_model.dart';

/// BLE (GMP-1) connection & demo simulator screen for 순번표시하기.
class ConnectionScreen extends ConsumerStatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConsumerState<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends ConsumerState<ConnectionScreen> {
  StreamSubscription<List<DiscoveredManagerDevice>>? _scanSub;
  List<DiscoveredManagerDevice> _devices = const <DiscoveredManagerDevice>[];
  bool _scanning = false;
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

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(displayBoardViewModelProvider);
    final isConnected =
        ui.connectionStatus == DisplayConnectionStatus.connected;

    return Scaffold(
      appBar: AppBar(title: const Text('순번관리하기 연결 (BLE)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: Icon(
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
                    '단말: ${ui.displayName} (${ui.clientId ?? '-'})\n상태: ${ui.connectionStatus.name}${ui.lastError != null ? ' · ${ui.lastError}' : ''}',
                  ),
                  trailing: ui.connectedDeviceId != null
                      ? TextButton(
                          onPressed: () => ref
                              .read(displayBoardViewModelProvider.notifier)
                              .disconnect(),
                          child: const Text('연결 해제'),
                        )
                      : null,
                ),
                if (isConnected)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => ref
                            .read(displayBoardViewModelProvider.notifier)
                            .requestSync(),
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: const Text('최신 순번 동기화'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _scanning ? null : _startScan,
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
          for (final d in _devices)
            Card(
              child: ListTile(
                leading: const Icon(Icons.bluetooth_rounded),
                title: Text(d.name),
                subtitle: Text('${d.id} · 신호 ${d.rssi} dBm'),
                trailing: FilledButton.tonal(
                  onPressed: () async {
                    await ref
                        .read(displayBoardViewModelProvider.notifier)
                        .connectToManager(deviceId: d.id, deviceName: d.name);
                  },
                  child: const Text('연결'),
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
    );
  }
}
