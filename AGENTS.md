# Sunbeon Display — 프로젝트 정책 및 개발 가이드 (AGENTS.md)

이 문서는 **Sunbeon Display(순번 전광판)** 프로젝트에서 작업하는 모든 개발자와 AI 에이전트가 반드시 준수해야 하는 아키텍처, 통신, 디자인 및 품질 정책을 정의합니다.

---

## 1. 프로젝트 기본 정보

- **프로젝트명**: 순번표시하기 (Sunbeon Display — 순번 안내 전광판 클라이언트 앱)
- **Git 저장소 URL**: `https://github.com/kimjinmoo/app_sunbeon_display.git`
- **패키지 / Application ID**: `com.grepiu.sunbeondisplay`
  - Android `applicationId` 및 `namespace`: `com.grepiu.sunbeondisplay`
  - iOS `PRODUCT_BUNDLE_IDENTIFIER`: `com.grepiu.sunbeondisplay`
- **타겟 배포 및 테스트 플랫폼**: **Android 전용(현재 iOS 미배포)** — 별도 요청이 없는 한 네이티브 구현·빌드·테스트 검증은 Android 기준으로만 진행한다.
- **시스템 연동 토폴로지 (`N : 1 : N`)**:
  - **접수/서명 클라이언트 (`N`대, 예: `grepiu_sign`)** → **관리자 허브 (`1`대, `Sunbeon Manager`)** → **외부 디스플레이 앱 (`N`대, `Sunbeon Display`)**
  - 본 앱은 **표시 전용(`role: "display"`) 클라이언트**이며, 순번 채번·호출 제어의 단일 진실 원천(SSOT)은 항상 관리자 허브(`Sunbeon Manager`) 또는 연동 서버(`grepiu_server`)에 둔다.
- **기술 스택**: Flutter (Dart 3.x), Riverpod (MVVM), Freezed, GoRouter, `flutter_animate`, `shared_preferences`
- **표준 외부 통신 규격**: GMP-1 (Central 역할 — `display.subscribe`, `queue.status`, `queue.called`, `queue.state_changed` 수신) & Server SSE/WebSocket
- **참조 문서**:
  - 기능 명세 및 마일스톤: `PLAN.md`
  - UI/UX 및 전광판 모션 스펙: `DESIGN.md`

---

## 2. 아키텍처 정책 (Riverpod MVVM)

### 2.1 계층별 책임 (Strict Separation of Concerns)
1. **Presentation (`presentation/`) — View & ViewModel**:
   - **View (Widget)**: `ConsumerWidget` / `ConsumerStatefulWidget`만 사용. 전광판 렌더링, 오도미터 숫자 롤링, 호출 펄스·사운드/TTS 트리거, 사용자 설정 이벤트를 ViewModel 메서드로 전달한다.
   - **ViewModel (`@riverpod` `Notifier` / `AsyncNotifier`)**: 화면별 불변 `UiState`를 노출하고, 연결 라이프사이클 및 스냅샷 상태 갱신을 조율한다.
2. **Domain (`domain/`)**:
   - 순수 Dart 모델(`@freezed` — `QueueDisplaySnapshot`, `RecentCallItem`, `DisplaySettings`), Repository 인터페이스, 창구 필터링·안내 문구 포맷팅·재호출 감지 로직(`callEventId` 비교)을 포함한다. Flutter UI 패키지(`package:material_ui/material_ui.dart`, `package:flutter/material.dart`)에 의존하지 않는다.
3. **Data (`data/`)**:
   - BLE Central 구현체, Server SSE/WebSocket 구독 구현체, `shared_preferences` 기반 마지막 스냅샷 및 설정 영속화 Repository를 포함한다.

### 2.2 상태 관리 규칙
- 모든 Provider는 `riverpod_annotation` (`@riverpod`) 코드 생성을 기본으로 사용한다.
- 상태 클래스는 반드시 **불변(Immutable)**이어야 한다 (`@freezed` 사용).
- 전광판 리빌드 범위를 최소화하기 위해 위젯에서 필요한 필드만 `ref.watch(provider.select((s) => s.field))`로 구독한다.

---

## 3. 전광판 표시 · 사운드 · UI/UX 정책

1. **디자인 토큰 강제**: 모든 컬러, 타이포그래피, 라운딩, 애니메이션 Duration/Curve는 `lib/core/theme/`에 정의된 `DESIGN.md` 토큰을 사용한다. 위젯 내 임의의 `Color(0xFF...)` 하드코딩을 금지한다.
2. **원거리 가시성 & 고정폭 숫자**:
   - 모든 순번 번호(`035`, `042`), 대기 인원 수, 호출 창구 안내, 최근 호출 목록에는 반드시 `FontFeature.tabularFigures()`를 적용한다.
   - 기본 테마는 원거리 시인성과 번인/눈부심을 고려해 고대비 Dark 전광판 모드를 우선 지원하며 Light 모드 전환도 제공한다.
3. **재호출(`isRecall`) 및 중복 이벤트 처리**:
   - `QueueDisplaySnapshot.callEventId`가 이전과 다르면(신규 호출 또는 동일 번호 재호출) 전광판 하이라이트 애니메이션과 차임벨/TTS 안내를 트리거한다.
   - 단순 발권 증가(`waitingCount` 또는 `lastIssuedNumber`만 증가) 시에는 호출 차임벨을 울리지 않고 발권 현황 숫자만 부드럽게 갱신한다.
4. **무인 키오스크 / TV 안정성**:
   - 전광판 화면 활성화 시 화면 꺼짐 방지(Wake-lock) 및 몰입형 전체화면(Immersive mode)을 유지한다.
   - 네트워크/BLE 연결이 일시 끊어져도 마지막 유효 스냅샷을 유지하고, 백그라운드 지수 백오프(Exponential Backoff)로 자동 재연결한 뒤 즉시 `queue.status`로 누락 상태를 복구한다.
5. **성능 최적화**:
   - 대형 호출 번호 위젯과 최근 호출/대기 리스트에는 `RepaintBoundary`를 적용해 60/120fps를 유지한다.

---

## 4. 표준 외부 통신 및 개인정보 보호 정책

1. **역할 기반 클라이언트 독립성 (App-Agnostic Standard)**:
   - 특정 매장/관리자 앱 구현 세부사항에 종속되지 않고 표준 `QueueDisplaySnapshot` 계약과 GMP-1(`v: 1`) Envelope로만 통신한다.
2. **인터페이스 추상화 필수**:
   - BLE Central 플러그인 구현체는 반드시 `lib/core/ble/`의 추상 인터페이스(`BleCentralGateway`) 뒤에 숨긴다.
   - Server SSE/WebSocket 구현체 역시 `lib/core/server/`의 추상 인터페이스 뒤에 분리하여, 통신 채널이 달라도 동일한 `Stream<QueueDisplaySnapshot>`을 Domain에 공급한다.
3. **개인정보 비노출 원칙**:
   - 전광판 화면 및 로그에는 고객 개인 연락처(`contact`) 원문을 저장하거나 표시하지 않는다.
4. **테스트 가능성**:
   - 실기기 BLE/서버 없이도 전광판 UI, 재호출 감지, 창구 필터, 자동 재연결, 데모 모드를 검증할 수 있도록 `MockDisplayTransport` / `DemoSnapshotProvider`를 유지한다.

---

## 5. 코딩 컨벤션

- **네이밍**:
  - 파일명: `snake_case.dart`
  - 클래스/Enum: `PascalCase`
  - 변수/함수/Provider: `camelCase`
  - ViewModel 파일: `<feature>_view_model.dart`, 화면 파일: `<feature>_screen.dart`
- **위젯 작성**:
  - `const` 생성자를 가능한 모든 곳에 사용한다.
  - UI 분리 시 `_buildSomething()` 메서드 대신 독립적인 `StatelessWidget` / `ConsumerWidget` 클래스로 분리한다.
- **코드 생성 파일**:
  - `*.g.dart`, `*.freezed.dart` 파일은 수동 편집을 금지한다.
  - 모델/Provider 변경 후 반드시 아래 명령을 실행한다:
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```

---

## 6. 품질 게이트 및 테스트 정책

기능 구현 또는 수정 완료 전 아래 검증을 모두 통과해야 합니다.

1. **정적 분석**: `flutter analyze` — 에러 및 경고 `0`건.
2. **코드 포맷팅**: `dart format --set-exit-if-changed .`
3. **테스트 실행**: `flutter test` — 모든 테스트 통과.
   - **프로토콜/스냅샷 테스트**: `BlePacketFramer` 청킹/재조립, GMP-1 `queue.called` / `queue.state_changed` 디코딩, `callEventId` 기반 호출/재호출 판별 및 창구 필터 로직 검증.
   - **ViewModel 테스트**: `ProviderContainer`를 사용해 연결 상태 전이, 스냅샷 갱신, 재연결 복구, 데모 모드 동작 검증.
   - **Widget 테스트**: 전광판 초대형 호출 번호 렌더링, 최근 호출/대기 순번 표시, 연결 상태 배지 및 설정 전환 검증.
4. **플랫폼 빌드/테스트 범위**: 현재 iOS는 배포하지 않으므로 네이티브 빌드 및 플랫폼 테스트는 **Android만** 검증한다 (`cd android && ./gradlew :app:compileDebugKotlin` 등). iOS 빌드·시뮬레이터 테스트는 사용자가 명시적으로 요청한 경우에만 실행한다.

---

## 7. 문서 동기화 규칙

- 기능 범위, 연동 프로토콜, 폴더 구조가 변경되면 `PLAN.md`를 업데이트한다.
- 컬러, 타이포그래피, 전광판 레이아웃, 애니메이션 스펙이 변경되면 `DESIGN.md`를 업데이트한다.
- 프로젝트 전역 규칙이나 기술 스택 정책이 변경되면 `AGENTS.md`를 업데이트한다.
