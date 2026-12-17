import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunbeon_display/app.dart';
import 'package:sunbeon_display/core/ble/ble_central_gateway.dart';
import 'package:sunbeon_display/features/display_board/domain/queue_display_snapshot.dart';
import 'package:sunbeon_display/features/display_board/presentation/display_board_view_model.dart';

void main() {
  testWidgets('DisplayBoardScreen renders snapshots pushed via transport', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final mockGateway = MockDisplayTransportGateway();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
        ],
        child: const SunbeonDisplayApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('현재 호출 번호'), findsOneWidget);
    expect(find.text('000'), findsOneWidget);

    mockGateway.emitSnapshot(
      QueueDisplaySnapshot(
        sequenceDate: '2026-12-17',
        currentCalledNumber: 35,
        currentFormattedNumber: '035',
        currentCounterName: '1번 창구',
        lastIssuedNumber: 42,
        lastIssuedFormattedNumber: '042',
        waitingCount: 7,
        holdCount: 0,
        callEventId: 'evt-35',
        recentCalls: <RecentCallItem>[
          RecentCallItem(
            ticketNumber: 35,
            formattedNumber: '035',
            counterName: '1번 창구',
            calledAt: DateTime.now().toUtc(),
          ),
        ],
        nextWaiting: const <String>['036', '037'],
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('035'), findsWidgets);
    expect(find.text('1번 창구로 오세요'), findsOneWidget);
    expect(find.text('현재 042번까지 발권'), findsOneWidget);
    expect(find.text('대기 7팀'), findsOneWidget);
  });
}
