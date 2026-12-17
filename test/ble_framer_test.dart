import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunbeon_display/core/ble/ble_central_gateway.dart';
import 'package:sunbeon_display/core/ble/ble_packet_framer.dart';
import 'package:sunbeon_display/features/display_board/domain/queue_display_snapshot.dart';
import 'package:sunbeon_display/features/display_board/presentation/display_board_view_model.dart';

void main() {
  test('BlePacketFramer reassembles chunked QueueDisplaySnapshot', () {
    final snapshot = QueueDisplaySnapshot(
      sequenceDate: '2026-12-17',
      currentCalledNumber: 12,
      currentFormattedNumber: '012',
      currentCounterId: 'counter-2',
      currentCounterName: '2번 창구',
      lastIssuedNumber: 20,
      lastIssuedFormattedNumber: '020',
      waitingCount: 8,
      holdCount: 1,
      callEventId: 'evt-12',
      isRecall: true,
      nextWaiting: const <String>['013', '014'],
      updatedAt: DateTime.utc(2026, 12, 17, 7, 0),
    );
    final bytes = Uint8List.fromList(
      utf8.encode(jsonEncode(snapshot.toJson())),
    );
    final chunks = BlePacketFramer.chunk(bytes, maxChunkSize: 20);

    final framer = BlePacketFramer();
    final frames = <Uint8List>[];
    for (final c in chunks) {
      frames.addAll(framer.feed(c));
    }

    expect(frames.length, 1);
    final decoded = QueueDisplaySnapshot.fromJson(
      jsonDecode(utf8.decode(frames.first)) as Map<String, dynamic>,
    );
    expect(decoded.currentFormattedNumber, '012');
    expect(decoded.currentCounterId, 'counter-2');
    expect(decoded.isRecall, true);
    expect(decoded.lastIssuedFormattedNumber, '020');
  });

  test(
    'QueueDisplaySnapshot.projectForCounter isolates 1:N counter display',
    () {
      final now = DateTime.utc(2026, 12, 17, 7, 0);
      final sharedSnapshot = QueueDisplaySnapshot(
        sequenceDate: '2026-12-17',
        currentCalledNumber: 25,
        currentFormattedNumber: '025',
        currentCounterId: 'counter-2',
        currentCounterName: '2번 창구',
        lastIssuedNumber: 30,
        lastIssuedFormattedNumber: '030',
        waitingCount: 5,
        holdCount: 0,
        callEventId: 'evt-25',
        isRecall: true,
        counters: const <CounterInfo>[
          CounterInfo(id: 'counter-1', name: '1번 창구'),
          CounterInfo(id: 'counter-2', name: '2번 창구'),
        ],
        counterCalls: <CounterCallSummary>[
          CounterCallSummary(
            counterId: 'counter-1',
            counterName: '1번 창구',
            currentTicketNumber: 24,
            currentFormattedNumber: '024',
            calledAt: now,
          ),
          CounterCallSummary(
            counterId: 'counter-2',
            counterName: '2번 창구',
            currentTicketNumber: 25,
            currentFormattedNumber: '025',
            calledAt: now,
          ),
        ],
        recentCalls: <RecentCallItem>[
          RecentCallItem(
            ticketNumber: 25,
            formattedNumber: '025',
            counterId: 'counter-2',
            counterName: '2번 창구',
            calledAt: now,
          ),
          RecentCallItem(
            ticketNumber: 24,
            formattedNumber: '024',
            counterId: 'counter-1',
            counterName: '1번 창구',
            calledAt: now,
          ),
        ],
        updatedAt: now,
      );

      final counter1View = sharedSnapshot.projectForCounter('counter-1');
      expect(counter1View.currentFormattedNumber, '024');
      expect(counter1View.currentCounterName, '1번 창구');
      expect(counter1View.recentCalls.length, 1);
      expect(counter1View.recentCalls.first.ticketNumber, 24);
      expect(counter1View.isRecall, false);

      final allView = sharedSnapshot.projectForCounter(null);
      expect(allView.currentFormattedNumber, '025');
      expect(allView.recentCalls.length, 2);
    },
  );

  test(
    'DisplayBoardViewModel uses persistent clientId and filters call highlights by counter',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'sunbeon_display_client_id': 'display_fixed01',
        'sunbeon_display_counter_filter': 'counter-1',
        'sunbeon_display_sound_enabled': false,
      });

      final mockGateway = MockDisplayTransportGateway();
      final container = ProviderContainer(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await mockGateway.dispose();
      });

      // Trigger build and allow _restorePersistedState microtask to finish.
      container.read(displayBoardViewModelProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final vm = container.read(displayBoardViewModelProvider.notifier);
      await vm.connectToManager(
        deviceId: 'mgr-1',
        deviceName: 'SunbeonManager',
      );
      expect(mockGateway.lastRegisteredClientId, 'display_fixed01');
      expect(mockGateway.lastSubscribedCounterFilterId, 'counter-1');

      final now = DateTime.utc(2026, 12, 17, 7, 1);
      // Event for counter-2 should NOT trigger highlight on counter-1 display.
      mockGateway.emitSnapshot(
        QueueDisplaySnapshot(
          sequenceDate: '2026-12-17',
          currentCalledNumber: 12,
          currentFormattedNumber: '012',
          currentCounterId: 'counter-2',
          currentCounterName: '2번 창구',
          lastIssuedNumber: 15,
          lastIssuedFormattedNumber: '015',
          waitingCount: 3,
          holdCount: 0,
          callEventId: 'evt-c2',
          updatedAt: now,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(displayBoardViewModelProvider).callHighlightActive,
        false,
      );

      // Event for counter-1 SHOULD trigger highlight.
      mockGateway.emitSnapshot(
        QueueDisplaySnapshot(
          sequenceDate: '2026-12-17',
          currentCalledNumber: 13,
          currentFormattedNumber: '013',
          currentCounterId: 'counter-1',
          currentCounterName: '1번 창구',
          lastIssuedNumber: 15,
          lastIssuedFormattedNumber: '015',
          waitingCount: 2,
          holdCount: 0,
          callEventId: 'evt-c1',
          updatedAt: now,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final state = container.read(displayBoardViewModelProvider);
      expect(state.callHighlightActive, true);
      expect(state.effectiveSnapshot.currentFormattedNumber, '013');
    },
  );

  test(
    'DisplayBoardViewModel clears recentCalls on reset and ignores pre-reset calls',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'sunbeon_display_sound_enabled': false,
      });

      final mockGateway = MockDisplayTransportGateway();
      final container = ProviderContainer(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await mockGateway.dispose();
      });

      container.read(displayBoardViewModelProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final beforeReset = DateTime.utc(2026, 12, 17, 10, 0);
      final resetTime = DateTime.utc(2026, 12, 17, 10, 5);
      final afterReset = DateTime.utc(2026, 12, 17, 10, 10);

      // 1) Active call populates recentCalls
      mockGateway.emitSnapshot(
        QueueDisplaySnapshot(
          sequenceDate: '2026-12-17',
          currentCalledNumber: 5,
          currentFormattedNumber: '005',
          currentCounterId: 'counter-1',
          currentCounterName: '1번 창구',
          lastIssuedNumber: 5,
          lastIssuedFormattedNumber: '005',
          waitingCount: 0,
          holdCount: 0,
          callEventId: 'evt-5',
          recentCalls: <RecentCallItem>[
            RecentCallItem(
              ticketNumber: 5,
              formattedNumber: '005',
              counterId: 'counter-1',
              counterName: '1번 창구',
              calledAt: beforeReset,
            ),
          ],
          updatedAt: beforeReset,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(displayBoardViewModelProvider).snapshot.recentCalls,
        hasLength(1),
      );

      // 2) Reset snapshot clears recentCalls even if stale items were included
      mockGateway.emitSnapshot(
        QueueDisplaySnapshot(
          sequenceDate: '2026-12-17',
          currentCalledNumber: 0,
          currentFormattedNumber: '000',
          currentCounterName: '',
          lastIssuedNumber: 0,
          lastIssuedFormattedNumber: '000',
          waitingCount: 0,
          holdCount: 0,
          recentCalls: <RecentCallItem>[
            RecentCallItem(
              ticketNumber: 5,
              formattedNumber: '005',
              counterId: 'counter-1',
              counterName: '1번 창구',
              calledAt: beforeReset,
            ),
          ],
          updatedAt: resetTime,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(displayBoardViewModelProvider).snapshot.recentCalls,
        isEmpty,
      );

      // 3) Next call after reset filters out any pre-reset recentCalls
      mockGateway.emitSnapshot(
        QueueDisplaySnapshot(
          sequenceDate: '2026-12-17',
          currentCalledNumber: 1,
          currentFormattedNumber: '001',
          currentCounterId: 'counter-1',
          currentCounterName: '1번 창구',
          lastIssuedNumber: 1,
          lastIssuedFormattedNumber: '001',
          waitingCount: 0,
          holdCount: 0,
          callEventId: 'evt-new-1',
          recentCalls: <RecentCallItem>[
            RecentCallItem(
              ticketNumber: 1,
              formattedNumber: '001',
              counterId: 'counter-1',
              counterName: '1번 창구',
              calledAt: afterReset,
            ),
            RecentCallItem(
              ticketNumber: 5,
              formattedNumber: '005',
              counterId: 'counter-1',
              counterName: '1번 창구',
              calledAt: beforeReset,
            ),
          ],
          updatedAt: afterReset,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final recent = container
          .read(displayBoardViewModelProvider)
          .snapshot
          .recentCalls;
      expect(recent, hasLength(1));
      expect(recent.first.formattedNumber, '001');
    },
  );
}
