import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/ble/ble_central_gateway.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/sound/display_chime_service.dart';
import '../data/display_snapshot_cache.dart';
import '../domain/queue_display_snapshot.dart';

part 'display_board_view_model.freezed.dart';
part 'display_board_view_model.g.dart';

@freezed
abstract class DisplayBoardUiState with _$DisplayBoardUiState {
  const DisplayBoardUiState._();

  const factory DisplayBoardUiState({
    required QueueDisplaySnapshot snapshot,
    @Default(DisplayConnectionStatus.idle)
    DisplayConnectionStatus connectionStatus,
    String? clientId,
    @Default('전광판') String displayName,
    String? connectedDeviceName,
    String? connectedDeviceId,
    String? counterFilterId,
    @Default(AppConstants.appName) String storeTitle,
    @Default(AppConstants.defaultAnnouncement) String announcement,
    @Default(true) bool isDarkMode,
    @Default(true) bool soundEnabled,
    @Default(true) bool showCounterName,
    @Default(false) bool callHighlightActive,
    String? lastError,
  }) = _DisplayBoardUiState;

  /// Parsed multi-selected counter IDs (empty means all counters).
  List<String> get selectedCounterIds {
    final raw = counterFilterId;
    if (raw == null || raw.trim().isEmpty) return const <String>[];
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Returns the snapshot projected for [counterFilterId] (or all counters).
  QueueDisplaySnapshot get effectiveSnapshot =>
      snapshot.projectForCounters(selectedCounterIds);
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
  bool _hasUserInteraction = false;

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
    final clientId = await cache.getOrCreateClientId();
    final savedSnapshot = await cache.loadSnapshot();
    final savedSettings = await cache.loadSettings();
    final savedDevice = await cache.loadManagerDevice();
    if (!ref.mounted) return;

    if (_lastCallEventId == null && savedSnapshot?.callEventId != null) {
      _lastCallEventId = savedSnapshot!.callEventId;
    }

    if (!_hasUserInteraction) {
      state = state.copyWith(
        clientId: clientId,
        snapshot: savedSnapshot ?? state.snapshot,
        storeTitle: savedSettings.storeTitle ?? state.storeTitle,
        announcement: savedSettings.announcement ?? state.announcement,
        displayName: savedSettings.displayName ?? state.displayName,
        counterFilterId: savedSettings.counterFilterId,
        isDarkMode: savedSettings.isDarkMode,
        soundEnabled: savedSettings.soundEnabled,
        showCounterName: savedSettings.showCounterName,
        connectedDeviceId: savedDevice?.id,
        connectedDeviceName: savedDevice?.name,
      );

      if (savedDevice != null) {
        final gateway = ref.read(displayTransportGatewayProvider);
        if (await gateway.ensurePermissions() &&
            ref.mounted &&
            !_hasUserInteraction) {
          await gateway.connect(
            deviceId: savedDevice.id,
            deviceName: savedDevice.name,
            clientId: clientId,
            displayName: state.displayName,
            counterFilterId: savedSettings.counterFilterId,
          );
        }
      }
    } else if (state.clientId == null) {
      state = state.copyWith(clientId: clientId);
    }
  }

  void _onSnapshotReceived(QueueDisplaySnapshot snapshot) {
    final selectedIds = state.selectedCounterIds;
    final matchesFilter =
        selectedIds.isEmpty ||
        snapshot.currentCounterId == '__all__' ||
        (snapshot.currentCounterId != null &&
            selectedIds.contains(snapshot.currentCounterId));

    final isNewCallEvent =
        matchesFilter &&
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
      if (state.soundEnabled) {
        unawaited(DisplayChimeService.playCallChime());
      }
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
    _hasUserInteraction = true;
    final cache = ref.read(displaySnapshotCacheProvider);
    final clientId = state.clientId ?? await cache.getOrCreateClientId();
    await cache.saveManagerDevice(id: deviceId, name: deviceName);
    state = state.copyWith(
      clientId: clientId,
      connectedDeviceId: deviceId,
      connectedDeviceName: deviceName,
      lastError: null,
    );
    await ref
        .read(displayTransportGatewayProvider)
        .connect(
          deviceId: deviceId,
          deviceName: deviceName,
          clientId: clientId,
          displayName: state.displayName,
          counterFilterId: state.counterFilterId,
        );
  }

  Future<void> requestSync() async {
    await ref.read(displayTransportGatewayProvider).requestStatus();
  }

  Future<void> disconnect() async {
    _hasUserInteraction = true;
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
    String? displayName,
    String? counterFilterId,
    bool clearCounterFilter = false,
    bool? isDarkMode,
    bool? soundEnabled,
    bool? showCounterName,
  }) async {
    _hasUserInteraction = true;
    final nextFilter = clearCounterFilter
        ? null
        : (counterFilterId ?? state.counterFilterId);
    final nextDisplayName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : state.displayName;

    await ref
        .read(displaySnapshotCacheProvider)
        .saveSettings(
          storeTitle: storeTitle,
          announcement: announcement,
          displayName: nextDisplayName,
          counterFilterId: clearCounterFilter ? '' : counterFilterId,
          isDarkMode: isDarkMode,
          soundEnabled: soundEnabled,
          showCounterName: showCounterName,
        );

    state = state.copyWith(
      storeTitle: storeTitle ?? state.storeTitle,
      announcement: announcement ?? state.announcement,
      displayName: nextDisplayName,
      counterFilterId: nextFilter,
      isDarkMode: isDarkMode ?? state.isDarkMode,
      soundEnabled: soundEnabled ?? state.soundEnabled,
      showCounterName: showCounterName ?? state.showCounterName,
      callHighlightActive: (counterFilterId != null || clearCounterFilter)
          ? false
          : state.callHighlightActive,
    );

    if (displayName != null || counterFilterId != null || clearCounterFilter) {
      await ref
          .read(displayTransportGatewayProvider)
          .updateSubscription(
            displayName: nextDisplayName,
            counterFilterId: nextFilter,
          );
    }
  }

  Future<void> toggleCounterSelection(String counterId) async {
    final current = List<String>.of(state.selectedCounterIds);
    if (current.contains(counterId)) {
      current.remove(counterId);
    } else {
      current.add(counterId);
    }
    if (current.isEmpty) {
      await updateSettings(clearCounterFilter: true);
    } else {
      await updateSettings(counterFilterId: current.join(','));
    }
  }

  /// Simulates a call snapshot locally for offline testing/demo.
  void simulateDemoCall(
    int ticketNumber, {
    bool isRecall = false,
    String counterId = 'counter-1',
    String counterName = '1번 창구',
  }) {
    final formatted = ticketNumber.toString().padLeft(3, '0');
    final next1 = (ticketNumber + 1).toString().padLeft(3, '0');
    final next2 = (ticketNumber + 2).toString().padLeft(3, '0');
    final now = DateTime.now().toUtc();
    _onSnapshotReceived(
      QueueDisplaySnapshot(
        sequenceDate: now.toIso8601String().substring(0, 10),
        currentCalledNumber: ticketNumber,
        currentFormattedNumber: formatted,
        currentCounterId: counterId,
        currentCounterName: counterName,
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
            counterId: counterId,
            counterName: counterName,
            calledAt: now,
          ),
          ...state.snapshot.recentCalls.take(4),
        ],
        nextWaiting: <String>[next1, next2],
        counters: const <CounterInfo>[
          CounterInfo(id: 'counter-1', name: '1번 창구'),
          CounterInfo(id: 'counter-2', name: '2번 창구'),
        ],
        counterCalls: <CounterCallSummary>[
          CounterCallSummary(
            counterId: counterId,
            counterName: counterName,
            currentTicketNumber: ticketNumber,
            currentFormattedNumber: formatted,
            calledAt: now,
          ),
        ],
        updatedAt: now,
      ),
    );
  }
}
