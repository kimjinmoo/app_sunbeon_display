import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart' as uuid_lib;

import '../../features/display_board/domain/queue_display_snapshot.dart';
import '../constants/app_constants.dart';
import 'ble_packet_framer.dart';
import 'display_ble_keep_alive_service.dart';

enum DisplayConnectionStatus {
  idle,
  scanning,
  connecting,
  connected,
  reconnecting,
  disconnected,
}

class DiscoveredManagerDevice {
  const DiscoveredManagerDevice({
    required this.id,
    required this.name,
    required this.rssi,
  });

  final String id;
  final String name;
  final int rssi;
}

/// Abstract BLE Central gateway hiding `flutter_reactive_ble` from ViewModels.
abstract interface class DisplayTransportGateway {
  Stream<DisplayConnectionStatus> get statusStream;
  Stream<QueueDisplaySnapshot> get snapshotStream;
  Stream<String> get errorStream;

  DisplayConnectionStatus get currentStatus;

  Future<bool> ensurePermissions();
  Stream<List<DiscoveredManagerDevice>> scanManagers({
    Duration duration = const Duration(seconds: 6),
  });
  Future<void> connect({
    required String deviceId,
    required String deviceName,
    required String clientId,
    required String displayName,
    String? counterFilterId,
  });
  Future<void> updateSubscription({
    required String displayName,
    String? counterFilterId,
  });
  Future<void> disconnect();
  Future<void> requestStatus();
  Future<void> dispose();
}

/// Persistent bidirectional BLE Central client for 순번표시하기 (1:N Display).
class FlutterReactiveBleDisplayGateway implements DisplayTransportGateway {
  FlutterReactiveBleDisplayGateway([FlutterReactiveBle? ble])
    : _ble = ble ?? FlutterReactiveBle();

  static const uuid_lib.Uuid _uuidGen = uuid_lib.Uuid();
  static final Uuid _serviceUuid = Uuid.parse(AppConstants.serviceUuid);
  static final Uuid _rxUuid = Uuid.parse(AppConstants.rxCharacteristicUuid);
  static final Uuid _txUuid = Uuid.parse(AppConstants.txCharacteristicUuid);

  final FlutterReactiveBle _ble;
  final StreamController<DisplayConnectionStatus> _statusCtrl =
      StreamController<DisplayConnectionStatus>.broadcast();
  final StreamController<QueueDisplaySnapshot> _snapshotCtrl =
      StreamController<QueueDisplaySnapshot>.broadcast();
  final StreamController<String> _errorCtrl =
      StreamController<String>.broadcast();

  DisplayConnectionStatus _status = DisplayConnectionStatus.idle;
  StreamSubscription<ConnectionStateUpdate>? _connSub;
  StreamSubscription<List<int>>? _notifySub;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  Timer? _syncFallbackTimer;
  DateTime? _lastChunkAt;
  Future<void> _writeChain = Future<void>.value();

  String _clientId = 'display_default';
  String _displayName = AppConstants.appName;
  String? _targetDeviceId;
  String? _targetDeviceName;
  String? _counterFilterId;
  int _writeChunkSize = 20;
  bool _shouldStayConnected = false;
  int _connectionGen = 0;
  int _reconnectAttempt = 0;

  @override
  Stream<DisplayConnectionStatus> get statusStream => _statusCtrl.stream;

  @override
  Stream<QueueDisplaySnapshot> get snapshotStream => _snapshotCtrl.stream;

  @override
  Stream<String> get errorStream => _errorCtrl.stream;

  @override
  DisplayConnectionStatus get currentStatus => _status;

  void _emitStatus(DisplayConnectionStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_statusCtrl.isClosed) {
      _statusCtrl.add(next);
    }
  }

  void _emitError(String message) {
    if (!_errorCtrl.isClosed) {
      _errorCtrl.add(message);
    }
  }

  static String extractDisplayName(DiscoveredDevice d) {
    final m = d.manufacturerData;
    if (m.length > 2 && m[0] == 0xFF && m[1] == 0xFF) {
      final name = utf8.decode(m.sublist(2), allowMalformed: true).trim();
      if (name.isNotEmpty) return name;
    }
    return d.name.isNotEmpty ? d.name : d.id;
  }

  @override
  Future<bool> ensurePermissions() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    final res = await <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();
    return res.values.every((s) => s.isGranted || s.isLimited);
  }

  @override
  Stream<List<DiscoveredManagerDevice>> scanManagers({
    Duration duration = const Duration(seconds: 6),
  }) async* {
    final found = <String, DiscoveredManagerDevice>{};
    final ctrl = StreamController<List<DiscoveredManagerDevice>>();
    final sub = _ble.scanForDevices(withServices: <Uuid>[_serviceUuid]).listen((
      d,
    ) {
      found[d.id] = DiscoveredManagerDevice(
        id: d.id,
        name: extractDisplayName(d),
        rssi: d.rssi,
      );
      ctrl.add(found.values.toList());
    }, onError: ctrl.addError);
    final timer = Timer(duration, () async {
      await sub.cancel();
      await ctrl.close();
    });
    try {
      yield* ctrl.stream;
    } finally {
      timer.cancel();
      await sub.cancel();
    }
  }

  @override
  Future<void> connect({
    required String deviceId,
    required String deviceName,
    required String clientId,
    required String displayName,
    String? counterFilterId,
  }) async {
    _targetDeviceId = deviceId;
    _targetDeviceName = deviceName;
    _clientId = clientId;
    _displayName = displayName;
    _counterFilterId = counterFilterId;
    _shouldStayConnected = true;
    _reconnectAttempt = 0;
    _reconnectTimer?.cancel();
    unawaited(DisplayBleKeepAliveService.start(managerName: deviceName));
    await _establishConnection();
  }

  @override
  Future<void> updateSubscription({
    required String displayName,
    String? counterFilterId,
  }) async {
    _displayName = displayName;
    _counterFilterId = counterFilterId;
    if (_status != DisplayConnectionStatus.connected) return;
    await _sendCommand('display.subscribe', <String, dynamic>{
      'displayName': _displayName,
      'counterId': (_counterFilterId != null && _counterFilterId!.isNotEmpty)
          ? _counterFilterId
          : null,
    });
  }

  Future<void> _establishConnection() async {
    final targetName = _targetDeviceName;
    final targetId = _targetDeviceId;
    if (!_shouldStayConnected || targetId == null || targetName == null) return;

    final gen = ++_connectionGen;
    await _teardownConnection();
    if (gen != _connectionGen || !_shouldStayConnected) return;
    _emitStatus(DisplayConnectionStatus.scanning);

    try {
      final device = await _ble
          .scanForDevices(withServices: <Uuid>[_serviceUuid])
          .firstWhere(
            (d) =>
                d.id == targetId ||
                extractDisplayName(d).trim().toLowerCase() ==
                    targetName.trim().toLowerCase(),
          )
          .timeout(const Duration(seconds: 8));

      if (gen != _connectionGen || !_shouldStayConnected) return;
      _targetDeviceId = device.id;
      _emitStatus(DisplayConnectionStatus.connecting);

      final connected = Completer<void>();
      _connSub = _ble
          .connectToDevice(
            id: device.id,
            connectionTimeout: const Duration(seconds: 10),
          )
          .listen(
            (u) {
              if (gen != _connectionGen) return;
              if (u.connectionState == DeviceConnectionState.connected &&
                  !connected.isCompleted) {
                connected.complete();
              } else if (u.connectionState ==
                  DeviceConnectionState.disconnected) {
                if (!connected.isCompleted) {
                  connected.completeError(
                    u.failure ?? StateError('Disconnected'),
                  );
                } else if (_shouldStayConnected) {
                  _scheduleReconnect();
                }
              }
            },
            onError: (Object e) {
              if (gen != _connectionGen) return;
              if (!connected.isCompleted) {
                connected.completeError(e);
              } else if (_shouldStayConnected) {
                _scheduleReconnect();
              }
            },
          );

      await connected.future.timeout(const Duration(seconds: 12));
      if (gen != _connectionGen || !_shouldStayConnected) {
        await _teardownConnection();
        return;
      }

      try {
        final mtu = await _ble.requestMtu(deviceId: device.id, mtu: 247);
        _writeChunkSize = (mtu - 3).clamp(20, 244);
      } catch (_) {
        _writeChunkSize = 20;
      }
      if (gen != _connectionGen || !_shouldStayConnected) {
        await _teardownConnection();
        return;
      }

      final tx = QualifiedCharacteristic(
        serviceId: _serviceUuid,
        characteristicId: _txUuid,
        deviceId: device.id,
      );
      final framer = BlePacketFramer();
      _lastChunkAt = null;
      _notifySub = _ble
          .subscribeToCharacteristic(tx)
          .listen(
            (bytes) {
              if (gen != _connectionGen) return;
              final now = DateTime.now();
              if (_lastChunkAt != null &&
                  now.difference(_lastChunkAt!) > const Duration(seconds: 2)) {
                framer.clear();
              }
              _lastChunkAt = now;
              for (final frame in framer.feed(bytes)) {
                _handleIncomingFrame(frame);
              }
            },
            onError: (Object e) {
              if (gen != _connectionGen) return;
              _emitError('TX 수신 오류: $e');
              if (_shouldStayConnected) _scheduleReconnect();
            },
          );

      // Allow Android BLE stack to complete CCCD notification descriptor write
      // before sending initial registration/status writes on RX.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (gen != _connectionGen || !_shouldStayConnected) {
        await _teardownConnection();
        return;
      }

      _reconnectAttempt = 0;
      _emitStatus(DisplayConnectionStatus.connected);
      unawaited(DisplayBleKeepAliveService.start(managerName: targetName));
      await _sendCommand('client.register', <String, dynamic>{
        'role': 'display',
        'displayName': _displayName,
        'counterId': (_counterFilterId != null && _counterFilterId!.isNotEmpty)
            ? _counterFilterId
            : null,
      });
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (gen != _connectionGen || !_shouldStayConnected) {
        await _teardownConnection();
        return;
      }
      await requestStatus();

      if (gen != _connectionGen || !_shouldStayConnected) {
        await _teardownConnection();
        return;
      }

      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) => unawaited(requestStatus()),
      );
    } catch (e) {
      if (gen != _connectionGen || !_shouldStayConnected) return;
      _emitError('순번관리하기($targetName) 연결 실패: $e');
      _emitStatus(DisplayConnectionStatus.disconnected);
      _scheduleReconnect();
    }
  }

  void _handleIncomingFrame(Uint8List frameBytes) {
    try {
      final decoded = jsonDecode(utf8.decode(frameBytes));
      if (decoded is! Map<String, dynamic>) return;
      final type = decoded['type'] as String?;
      final payload = decoded['payload'] as Map<String, dynamic>?;
      if (payload == null) return;

      if (type == 'queue.called' || type == 'queue.state_changed') {
        _syncFallbackTimer?.cancel();
        final snapshot = QueueDisplaySnapshot.fromJson(payload);
        if (!_snapshotCtrl.isClosed) {
          _snapshotCtrl.add(snapshot);
        }
      } else if (type == 'queue.sequence_sync') {
        final reason = payload['reason']?.toString();
        if (reason == 'reset') {
          _syncFallbackTimer?.cancel();
          if (!_snapshotCtrl.isClosed) {
            final nextNo = (payload['nextIssueNumber'] as num?)?.toInt() ?? 1;
            final formattedNext =
                payload['formattedNextNumber']?.toString() ??
                nextNo.toString().padLeft(3, '0');
            final now = DateTime.now().toUtc();
            _snapshotCtrl.add(
              QueueDisplaySnapshot(
                sequenceDate: now.toIso8601String().substring(0, 10),
                currentCalledNumber: 0,
                currentFormattedNumber: '000',
                currentCounterName: '',
                lastIssuedNumber: 0,
                lastIssuedFormattedNumber: '000',
                nextIssueNumber: nextNo,
                nextIssueFormattedNumber: formattedNext,
                waitingCount: 0,
                holdCount: 0,
                recentCalls: const <RecentCallItem>[],
                nextWaiting: const <String>[],
                counterCalls: const <CounterCallSummary>[],
                updatedAt: now,
              ),
            );
          }
          unawaited(requestStatus());
        } else {
          // Manager broadcasts `queue.sequence_sync` right before
          // `queue.state_changed` on ticket issuance/manual_set/cancel.
          // If the multi-chunk `queue.state_changed` is dropped over BLE,
          // pull the full authoritative snapshot automatically after 250ms.
          _scheduleSyncFallback();
        }
      } else if (type == 'ack') {
        final data = payload['data'] as Map<String, dynamic>?;
        final snapJson = data?['snapshot'] as Map<String, dynamic>?;
        if (snapJson != null && !_snapshotCtrl.isClosed) {
          _syncFallbackTimer?.cancel();
          _snapshotCtrl.add(QueueDisplaySnapshot.fromJson(snapJson));
        }
      }
    } catch (e) {
      debugPrint('Display frame parse error: $e');
      _scheduleSyncFallback();
    }
  }

  void _scheduleSyncFallback() {
    _syncFallbackTimer?.cancel();
    _syncFallbackTimer = Timer(const Duration(milliseconds: 250), () {
      if (_status == DisplayConnectionStatus.connected) {
        unawaited(requestStatus());
      }
    });
  }

  Future<void> _sendCommand(String type, Map<String, dynamic> payload) {
    final op = _writeChain.then((_) => _writeCommandNow(type, payload));
    _writeChain = op.catchError((_) {});
    return op;
  }

  Future<void> _writeCommandNow(
    String type,
    Map<String, dynamic> payload,
  ) async {
    final deviceId = _targetDeviceId;
    if (deviceId == null || _status != DisplayConnectionStatus.connected) {
      return;
    }
    final rx = QualifiedCharacteristic(
      serviceId: _serviceUuid,
      characteristicId: _rxUuid,
      deviceId: deviceId,
    );
    final envelope = <String, dynamic>{
      'v': 1,
      'type': type,
      'reqId': _uuidGen.v4(),
      'clientId': _clientId,
      'ts': DateTime.now().toUtc().millisecondsSinceEpoch,
      'payload': payload,
    };
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
    final chunks = BlePacketFramer.chunk(bytes, maxChunkSize: _writeChunkSize);
    try {
      for (var i = 0; i < chunks.length; i++) {
        await _ble.writeCharacteristicWithoutResponse(rx, value: chunks[i]);
        if (i + 1 < chunks.length) {
          await Future<void>.delayed(const Duration(milliseconds: 12));
        }
      }
    } catch (e) {
      _emitError('BLE 송신 오류($type): $e');
      if (_shouldStayConnected) {
        _scheduleReconnect();
      }
    }
  }

  void _scheduleReconnect() {
    if (!_shouldStayConnected) return;
    _emitStatus(DisplayConnectionStatus.reconnecting);
    _reconnectTimer?.cancel();
    final delaySeconds = (2 << _reconnectAttempt).clamp(2, 30);
    if (_reconnectAttempt < 4) {
      _reconnectAttempt++;
    }
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      unawaited(_establishConnection());
    });
  }

  @override
  Future<void> requestStatus() async {
    await _sendCommand('queue.status', <String, dynamic>{
      if (_counterFilterId != null && _counterFilterId!.isNotEmpty)
        'counterId': _counterFilterId,
    });
  }

  Future<void> _teardownConnection() async {
    _pingTimer?.cancel();
    _pingTimer = null;
    _syncFallbackTimer?.cancel();
    _syncFallbackTimer = null;
    _lastChunkAt = null;
    await _notifySub?.cancel();
    _notifySub = null;
    await _connSub?.cancel();
    _connSub = null;
  }

  @override
  Future<void> disconnect() async {
    _shouldStayConnected = false;
    _connectionGen++;
    _reconnectAttempt = 0;
    _reconnectTimer?.cancel();
    await _teardownConnection();
    unawaited(DisplayBleKeepAliveService.stop());
    _emitStatus(DisplayConnectionStatus.idle);
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _statusCtrl.close();
    await _snapshotCtrl.close();
    await _errorCtrl.close();
  }
}

/// In-memory mock gateway for unit/widget tests and demo mode.
class MockDisplayTransportGateway implements DisplayTransportGateway {
  final StreamController<DisplayConnectionStatus> _statusCtrl =
      StreamController<DisplayConnectionStatus>.broadcast();
  final StreamController<QueueDisplaySnapshot> _snapshotCtrl =
      StreamController<QueueDisplaySnapshot>.broadcast();
  final StreamController<String> _errorCtrl =
      StreamController<String>.broadcast();

  DisplayConnectionStatus _status = DisplayConnectionStatus.idle;
  String? lastRegisteredClientId;
  String? lastSubscribedDisplayName;
  String? lastSubscribedCounterFilterId;

  @override
  Stream<DisplayConnectionStatus> get statusStream => _statusCtrl.stream;

  @override
  Stream<QueueDisplaySnapshot> get snapshotStream => _snapshotCtrl.stream;

  @override
  Stream<String> get errorStream => _errorCtrl.stream;

  @override
  DisplayConnectionStatus get currentStatus => _status;

  @override
  Future<bool> ensurePermissions() async => true;

  @override
  Stream<List<DiscoveredManagerDevice>> scanManagers({
    Duration duration = const Duration(seconds: 6),
  }) async* {
    yield const <DiscoveredManagerDevice>[
      DiscoveredManagerDevice(id: 'mock-sm-01', name: 'SM-DEMO', rssi: -45),
    ];
  }

  @override
  Future<void> connect({
    required String deviceId,
    required String deviceName,
    required String clientId,
    required String displayName,
    String? counterFilterId,
  }) async {
    lastRegisteredClientId = clientId;
    lastSubscribedDisplayName = displayName;
    lastSubscribedCounterFilterId = counterFilterId;
    _status = DisplayConnectionStatus.connected;
    _statusCtrl.add(_status);
  }

  @override
  Future<void> updateSubscription({
    required String displayName,
    String? counterFilterId,
  }) async {
    lastSubscribedDisplayName = displayName;
    lastSubscribedCounterFilterId = counterFilterId;
  }

  @override
  Future<void> disconnect() async {
    _status = DisplayConnectionStatus.idle;
    _statusCtrl.add(_status);
  }

  @override
  Future<void> requestStatus() async {}

  void emitSnapshot(QueueDisplaySnapshot snapshot) {
    _snapshotCtrl.add(snapshot);
  }

  @override
  Future<void> dispose() async {
    await _statusCtrl.close();
    await _snapshotCtrl.close();
    await _errorCtrl.close();
  }
}
