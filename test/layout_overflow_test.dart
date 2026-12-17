import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunbeon_display/app.dart';
import 'package:sunbeon_display/core/app_info/app_update_dialog.dart';
import 'package:sunbeon_display/core/ble/ble_central_gateway.dart';
import 'package:sunbeon_display/core/permissions/display_permission_service.dart';
import 'package:sunbeon_display/features/display_board/domain/queue_display_snapshot.dart';
import 'package:sunbeon_display/features/display_board/presentation/display_board_view_model.dart';

class _TrackingMockGateway extends MockDisplayTransportGateway {
  int requestStatusCalls = 0;

  @override
  Future<void> requestStatus() async {
    requestStatusCalls++;
  }
}

void main() {
  final viewports = <({String name, Size size})>[
    (name: 'mobile portrait', size: const Size(360, 640)),
    (name: 'mobile landscape', size: const Size(640, 360)),
    (name: 'tablet portrait', size: const Size(800, 1280)),
    (name: 'tablet landscape', size: const Size(1280, 800)),
  ];

  QueueDisplaySnapshot richSnapshot() {
    final now = DateTime.now().toUtc();
    return QueueDisplaySnapshot(
      sequenceDate: '2026-12-17',
      currentCalledNumber: 128,
      currentFormattedNumber: '128',
      currentCounterId: 'counter-1',
      currentCounterName: '종합 민원 상담 1번 창구',
      lastIssuedNumber: 140,
      lastIssuedFormattedNumber: '140',
      waitingCount: 12,
      holdCount: 1,
      callEventId: 'evt-128',
      isRecall: true,
      counters: const <CounterInfo>[
        CounterInfo(id: 'counter-1', name: '종합 민원 1번 창구'),
        CounterInfo(id: 'counter-2', name: '수납 2번 창구'),
        CounterInfo(id: 'counter-3', name: '상담 3번 창구'),
      ],
      counterCalls: <CounterCallSummary>[
        CounterCallSummary(
          counterId: 'counter-1',
          counterName: '종합 민원 1번 창구',
          currentTicketNumber: 128,
          currentFormattedNumber: '128',
          calledAt: now,
        ),
        CounterCallSummary(
          counterId: 'counter-2',
          counterName: '수납 2번 창구',
          currentTicketNumber: 127,
          currentFormattedNumber: '127',
          calledAt: now,
        ),
      ],
      recentCalls: <RecentCallItem>[
        RecentCallItem(
          ticketNumber: 128,
          formattedNumber: '128',
          counterId: 'counter-1',
          counterName: '종합 민원 상담 1번 창구',
          calledAt: now,
        ),
        RecentCallItem(
          ticketNumber: 127,
          formattedNumber: '127',
          counterId: 'counter-2',
          counterName: '수납 2번 창구',
          calledAt: now,
        ),
      ],
      nextWaiting: const <String>['129', '130', '131', '132'],
      updatedAt: now,
    );
  }

  for (final vp in viewports) {
    testWidgets(
      'No overflow on ${vp.name} across splash, board, settings, connection',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        tester.view.physicalSize = vp.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final gateway = _TrackingMockGateway();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              displayTransportGatewayProvider.overrideWithValue(gateway),
              displayPermissionGatewayProvider.overrideWithValue(
                FakeDisplayPermissionGateway(),
              ),
            ],
            child: const SunbeonDisplayApp(
              initialLocation: '/splash',
              splashDuration: Duration(milliseconds: 50),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull);

        // Navigate past splash to DisplayBoardScreen
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
        gateway.emitSnapshot(richSnapshot());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Open SettingsScreen
        await tester.tap(find.byTooltip('설정'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Open ConnectionScreen
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('연결 설정'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'No overflow with keyboard open on SettingsScreen and rename dialog (mobile portrait & landscape)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final gateway = _TrackingMockGateway();

      for (final scenario in <({Size size, double keyboard})>[
        (size: const Size(360, 640), keyboard: 280),
        (size: const Size(640, 360), keyboard: 180),
      ]) {
        tester.view.physicalSize = scenario.size;
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = FakeViewPadding(bottom: scenario.keyboard);
        addTearDown(tester.view.reset);

        // SettingsScreen TextField focus with keyboard open
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey<String>('settings_${scenario.size}'),
            overrides: [
              displayTransportGatewayProvider.overrideWithValue(gateway),
              displayPermissionGatewayProvider.overrideWithValue(
                FakeDisplayPermissionGateway(),
              ),
            ],
            child: const SunbeonDisplayApp(initialLocation: '/settings'),
          ),
        );
        await tester.pumpAndSettle();
        final titleField = find.widgetWithText(TextField, '상단 매장/안내 타이틀');
        await tester.scrollUntilVisible(
          titleField,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(titleField);
        await tester.pumpAndSettle();
        await tester.tap(titleField);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // ConnectionScreen rename AlertDialog with keyboard open
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey<String>('connection_${scenario.size}'),
            overrides: [
              displayTransportGatewayProvider.overrideWithValue(gateway),
              displayPermissionGatewayProvider.overrideWithValue(
                FakeDisplayPermissionGateway(),
              ),
            ],
            child: const SunbeonDisplayApp(initialLocation: '/connection'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('이름 변경'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('취소'));
        await tester.pumpAndSettle();

        // AppUpdatePromptDialog with tight viewport
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: AppUpdatePromptDialog(
                currentVersion: '1.0.0',
                latestVersion: '1.2.0',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'App-wide resume sync triggers requestStatus even on SettingsScreen',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'sunbeon_display_manager_id': 'mock-sm-01',
        'sunbeon_display_manager_name': 'SM-STORE-01',
      });
      final gateway = _TrackingMockGateway();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            displayTransportGatewayProvider.overrideWithValue(gateway),
            displayPermissionGatewayProvider.overrideWithValue(
              FakeDisplayPermissionGateway(),
            ),
          ],
          child: const SunbeonDisplayApp(initialLocation: '/settings'),
        ),
      );
      await tester.pumpAndSettle();

      final before = gateway.requestStatusCalls;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(gateway.requestStatusCalls, greaterThan(before));
    },
  );
}
