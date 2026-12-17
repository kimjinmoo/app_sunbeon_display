import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/ble/ble_central_gateway.dart';
import '../../../core/constants/app_constants.dart';
import '../data/display_snapshot_cache.dart';
import '../domain/queue_display_snapshot.dart';

part 'display_board_view_model.freezed.dart';
part 'display_board_view_model.g.dart';

@freezed
abstract class DisplayBoardUiState with _$DisplayBoardUiState {
  const factory DisplayBoardUiState({
    required QueueDisplaySnapshot snapshot,
    @Default(DisplayConnectionStatus.idle)
    DisplayConnectionStatus connectionStatus,
    String? connectedDeviceName,
    String? connectedDeviceId,
    String? counterFilterId,
    @Default(AppConstants.appName) String storeTitle,
    @Default(AppConstants.defaultAnnouncement) String announcement,
    @Default(true) bool isDarkMode,
    @Default(false) bool callHighlightActive,
    String? lastError,
  }) = _DisplayBoardUiState;
}

@Riverpod(keepAlive: true)
DisplayTransportGateway displayTransportGateway(Ref ref) {
  final gateway = FlutterReactiveBleDisplayGateway();
  ref.onDispose(gateway.dispose);
  return gateway;
}

@Riverpod(keepAlive: true)
DisplaySnapshotCache displaySnapshotCache(Ref ref) {
  return DisplaySnapshotCache();
}

@Riverpod(keepAlive: true)
class DisplayBoardViewModel extends _$DisplayBoardViewModel {
  static const Uuid _uuid = Uuid();
  StreamSubscription<DisplayConnectionStatus>? _statusSub;
  StreamSubscription<QueueDisplaySnapshot>? _snapshotSub;
  StreamSubscription<String>? _errorSub;
  Timer? _highlightTimer;
  String? _lastCallEventId;

  @override
  DisplayBoardUiState build() {
    final gateway = ref.watch(displayTransportGatewayProvider);

    _statusSub?.cancel();
    _statusSub = gateway.statusStream.listen((status) {
      state = state.copyWith(connectionStatus: status);
    });

    _snapshotSub?.cancel();
    _snapshotSub = gateway.snapshotStream.listen(_onSnapshotReceived);

    _errorSub?.cancel();
    _errorSub = gateway.errorStream.listen((err) {
      state = state.copyWith(lastError: err);
    });

    ref.onDispose(() {
      _highlightTimer?.cancel();
      _statusSub?.cancel();
      _snapshotSub?.cancel();
      _errorSub?.cancel();
    });

    Future<void>.microtask(_restorePersistedState);

    return DisplayBoardUiState(
      snapshot: QueueDisplaySnapshot.empty(),
      connectionStatus: gateway.currentStatus,
    );
  }

  Future<void> _restorePersistedState() async {
    final cache = ref.read(displaySnapshotCacheProvider);
    final savedSnapshot = await cache.loadSnapshot();
    final savedSettings = await cache.loadSettings();
    final savedDevice = await cache.loadManagerDevice();

    state = state.copyWith(
      snapshot: savedSnapshot ?? state.snapshot,
      storeTitle: savedSettings.storeTitle ?? state.storeTitle,
      announcement: savedSettings.announcement ?? state.announcement,
      counterFilterId: savedSettings.counterFilterId,
      isDarkMode: savedSettings.isDarkMode,
      connectedDeviceId: savedDevice?.id,
      connectedDeviceName: savedDevice?.name,
    );

    if (savedDevice != null) {
      final gateway = ref.read(displayTransportGatewayProvider);
      if (await gateway.ensurePermissions()) {
        await gateway.connect(
          deviceId: savedDevice.id,
          deviceName: savedDevice.name,
          counterFilterId: savedSettings.counterFilterId,
        );
      }
    }
  }

  void _onSnapshotReceived(QueueDisplaySnapshot snapshot) {
    final isNewCallEvent =
        snapshot.callEventId != null &&
        snapshot.callEventId != _lastCallEventId;
    if (snapshot.callEventId != null) {
      _lastCallEventId = snapshot.callEventId;
    }

    state = state.copyWith(
      snapshot: snapshot,
      lastError: null,
      callHighlightActive: isNewCallEvent ? true : state.callHighlightActive,
    );

    if (isNewCallEvent) {
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        state = state.copyWith(callHighlightActive: false);
      });
    }

    unawaited(ref.read(displaySnapshotCacheProvider).saveSnapshot(snapshot));
  }

  Future<void> connectToManager({
    required String deviceId,
    required String deviceName,
  }) async {
    final cache = ref.read(displaySnapshotCacheProvider);
    await cache.saveManagerDevice(id: deviceId, name: deviceName);
    state = state.copyWith(
      connectedDeviceId: deviceId,
      connectedDeviceName: deviceName,
      lastError: null,
    );
    await ref
        .read(displayTransportGatewayProvider)
        .connect(
          deviceId: deviceId,
          deviceName: deviceName,
          counterFilterId: state.counterFilterId,
        );
  }

  Future<void> disconnect() async {
    await ref.read(displayTransportGatewayProvider).disconnect();
    await ref.read(displaySnapshotCacheProvider).clearManagerDevice();
    state = state.copyWith(
      connectedDeviceId: null,
      connectedDeviceName: null,
      connectionStatus: DisplayConnectionStatus.idle,
    );
  }

  Future<void> updateSettings({
    String? storeTitle,
    String? announcement,
    String? counterFilterId,
    bool? isDarkMode,
  }) async {
    await ref
        .read(displaySnapshotCacheProvider)
        .saveSettings(
          storeTitle: storeTitle,
          announcement: announcement,
          counterFilterId: counterFilterId,
          isDarkMode: isDarkMode,
        );
    state = state.copyWith(
      storeTitle: storeTitle ?? state.storeTitle,
      announcement: announcement ?? state.announcement,
      counterFilterId: counterFilterId ?? state.counterFilterId,
      isDarkMode: isDarkMode ?? state.isDarkMode,
    );
  }

  /// Simulates a call snapshot locally for offline testing/demo.
  void simulateDemoCall(int ticketNumber, {bool isRecall = false}) {
    final formatted = ticketNumber.toString().padLeft(3, '0');
    final next1 = (ticketNumber + 1).toString().padLeft(3, '0');
    final next2 = (ticketNumber + 2).toString().padLeft(3, '0');
    final now = DateTime.now().toUtc();
    _onSnapshotReceived(
      QueueDisplaySnapshot(
        sequenceDate: now.toIso8601String().substring(0, 10),
        currentCalledNumber: ticketNumber,
        currentFormattedNumber: formatted,
        currentCounterName: '1번 창구',
        lastIssuedNumber: ticketNumber + 2,
        lastIssuedFormattedNumber: next2,
        nextIssueNumber: ticketNumber + 3,
        nextIssueFormattedNumber: (ticketNumber + 3).toString().padLeft(3, '0'),
        waitingCount: 2,
        holdCount: 0,
        callEventId: _uuid.v4(),
        isRecall: isRecall,
        recentCalls: <RecentCallItem>[
          RecentCallItem(
            ticketNumber: ticketNumber,
            formattedNumber: formatted,
            counterName: '1번 창구',
            calledAt: now,
          ),
          ...state.snapshot.recentCalls.take(4),
        ],
        nextWaiting: <String>[next1, next2],
        updatedAt: now,
      ),
    );
  }
}
