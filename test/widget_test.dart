import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sunbeon_display/app.dart';
import 'package:sunbeon_display/core/app_info/app_update_dialog.dart';
import 'package:sunbeon_display/core/app_info/app_version_service.dart';
import 'package:sunbeon_display/core/ble/ble_central_gateway.dart';
import 'package:sunbeon_display/core/licenses/app_license_registry.dart';
import 'package:sunbeon_display/core/permissions/display_permission_service.dart';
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
          displayPermissionGatewayProvider.overrideWithValue(
            FakeDisplayPermissionGateway(),
          ),
        ],
        child: const SunbeonDisplayApp(initialLocation: '/'),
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
    expect(find.text('입장 가능'), findsOneWidget);
    expect(find.text('1번 창구로 오세요'), findsOneWidget);
    expect(find.text('현재 042번까지 발권'), findsOneWidget);
    expect(find.text('대기 7팀'), findsOneWidget);
    expect(find.text('다음 대기자'), findsOneWidget);
    expect(find.text('036번'), findsOneWidget);
    expect(find.text('대기자 목록'), findsOneWidget);
    expect(find.text('037번'), findsOneWidget);
    expect(find.text('대기 2번째'), findsOneWidget);
    expect(find.text('최근 호출 번호'), findsNothing);
  });

  testWidgets(
    'Splash navigates to PermissionOnboarding then DisplayBoardScreen',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final mockGateway = MockDisplayTransportGateway();
      final fakePerms = FakeDisplayPermissionGateway(
        initialStatus: const DisplayPermissionStatus(
          bluetoothGranted: false,
          bluetoothPermanentlyDenied: false,
          onboardingCompleted: false,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            displayTransportGatewayProvider.overrideWithValue(mockGateway),
            displayPermissionGatewayProvider.overrideWithValue(fakePerms),
          ],
          child: const SunbeonDisplayApp(
            initialLocation: '/splash',
            splashDuration: Duration(milliseconds: 50),
          ),
        ),
      );

      expect(find.text('실시간 순번 안내 전광판'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('전광판 시작 준비'), findsOneWidget);
      expect(find.text('권한 허용하고 시작하기'), findsOneWidget);

      // Must remain blocked until privacy policy & disclaimer consent is checked.
      await tester.tap(find.text('권한 허용하고 시작하기'));
      await tester.pumpAndSettle();
      expect(find.text('전광판 시작 준비'), findsOneWidget);

      await tester.tap(find.text('[필수] 개인정보처리방침 및 면책 조항 동의'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('권한 허용하고 시작하기'));
      await tester.pumpAndSettle();

      expect(find.text('현재 호출 번호'), findsOneWidget);
    },
  );

  testWidgets('Defaults to bright light theme and shows version in settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final mockGateway = MockDisplayTransportGateway();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
          displayPermissionGatewayProvider.overrideWithValue(
            FakeDisplayPermissionGateway(),
          ),
        ],
        child: const SunbeonDisplayApp(initialLocation: '/'),
      ),
    );
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);

    // No paired manager device -> startup connection check modal does not appear
    expect(find.text('연동 기기 상태 점검'), findsNothing);

    await tester.tap(find.byTooltip('설정'));
    await tester.pumpAndSettle();

    expect(find.text('화면 켜짐 유지'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('버전 및 업데이트'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('버전 및 업데이트'), findsOneWidget);
    expect(find.textContaining('현재 버전 v1.0.0'), findsOneWidget);
  });

  testWidgets(
    'Shows paired manager check modal on startup and reconnect modal on disconnect',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'sunbeon_display_manager_id': 'mock-sm-01',
        'sunbeon_display_manager_name': 'SM-STORE-01',
      });
      final mockGateway = MockDisplayTransportGateway();

      final container = ProviderContainer(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
          displayPermissionGatewayProvider.overrideWithValue(
            FakeDisplayPermissionGateway(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SunbeonDisplayApp(initialLocation: '/'),
        ),
      );
      await tester.pumpAndSettle();

      // Startup checkpoint modal appears automatically for paired Manager device
      expect(find.text('연동 기기 상태 점검'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('SM-STORE-01'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('접속 완료'), findsOneWidget);

      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(find.text('연동 기기 상태 점검'), findsNothing);

      // Disconnect triggers reconnect/sync modal automatically
      container
          .read(displayBoardViewModelProvider.notifier)
          .triggerDisconnectAlert('순번관리하기 연결이 끊겼습니다.');
      await tester.pumpAndSettle();

      expect(find.text('블루투스 재접속 및 동기화'), findsOneWidget);
      await tester.tap(find.text('재접속 · 동기화'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(find.text('블루투스 재접속 및 동기화'), findsNothing);
    },
  );

  testWidgets('AppUpdatePromptDialog displays current and latest versions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppUpdatePromptDialog(
            currentVersion: '1.0.0',
            latestVersion: '1.1.0',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('새 버전이 출시되었습니다'), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
    expect(find.text('v1.1.0'), findsOneWidget);
    expect(find.text('업데이트 하기'), findsOneWidget);
  });

  testWidgets('ConnectionScreen renames device and syncs immediately via BLE', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sunbeon_display_manager_id': 'mock-sm-01',
      'sunbeon_display_manager_name': 'SM-STORE-01',
    });
    final mockGateway = MockDisplayTransportGateway();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          displayTransportGatewayProvider.overrideWithValue(mockGateway),
          displayPermissionGatewayProvider.overrideWithValue(
            FakeDisplayPermissionGateway(),
          ),
        ],
        child: const SunbeonDisplayApp(initialLocation: '/connection'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('내 디바이스 이름'), findsOneWidget);
    await tester.tap(find.text('이름 변경'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '로비 대형 TV');
    await tester.tap(find.text('저장 및 동기화'));
    await tester.pumpAndSettle();

    expect(mockGateway.lastSubscribedDisplayName, '로비 대형 TV');
    expect(find.textContaining('로비 대형 TV'), findsWidgets);
  });

  test('AppLicenseRegistry registers Pretendard SIL OFL license', () async {
    AppLicenseRegistry.register();
    final entries = await LicenseRegistry.licenses.toList();
    final hasPretendard = entries.any(
      (entry) =>
          entry.packages.contains('Pretendard') &&
          entry.paragraphs.any((p) => p.text.contains('SIL OPEN FONT LICENSE')),
    );
    expect(hasPretendard, isTrue);
  });

  test('AppVersionService enforces 1.0.0 semantic version scheme', () {
    expect(AppVersionService.normalizeVersion('v1.0.0+1'), '1.0.0');
    expect(AppVersionService.normalizeVersion('1.2'), '1.2.0');
    expect(AppVersionService.compareVersions('1.0.0+5', '1.0.0'), 0);
    expect(AppVersionService.isUpdateAvailable('1.0.1', '1.0.0'), isTrue);
    expect(AppVersionService.isUpdateAvailable('1.0.0', '1.0.0+1'), isFalse);
  });
}
