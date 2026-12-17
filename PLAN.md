# Sunbeon Display — 개발 플랜 (PLAN.md)

## 1. 프로젝트 개요

**Sunbeon Display(순번 전광판)**는 은행·병원·매장 대기실의 TV나 태블릿에 설치되어, **중앙 관리자 앱(`Sunbeon Manager`)으로부터 실시간 순번 호출 및 대기 현황을 수신해 화면과 음성으로 안내하는 전용 전광판 애플리케이션**입니다.

### 1.1 시스템 토폴로지 (`서명하기 앱 N : 관리자 앱 1 : 디스플레이 앱 N`)
```text
┌────────────────────┐
│ 서명하기 앱 #1~N    │ ──▶ ┌─────────────────────────┐      QueueDisplaySnapshot
│ (grepiu_sign 등)   │     │  Sunbeon Manager (1대)  │ ───┬──▶ ┌──────────────────────────┐
└────────────────────┘     │  중앙 순번 채번·호출 허브  │    │   │ Sunbeon Display #1 (본 앱)│
                           └─────────────────────────┘    │   └──────────────────────────┘
                                                          └──▶ ┌──────────────────────────┐
                                                               │ Sunbeon Display #N (본 앱)│
                                                               └──────────────────────────┘
```

- **Git 저장소**: `https://github.com/kimjinmoo/app_sunbeon_display.git`
- **패키지 / Application ID**: `com.grepiu.sunbeondisplay`
- **프레임워크**: Flutter (Dart 3.x, Stable)
- **아키텍처**: Feature-First + Riverpod MVVM
- **타겟 환경**: Android (대기실 TV / Android Box / 가로·세로 거치 태블릿)

---

## 2. 핵심 기능 명세 (Functional Requirements)

### 2.1 실시간 은행 스타일 순번 전광판 표시 (`DisplayBoardScreen`)
- **현재 호출 번호 대형 표시**: 지금 호출된 번호(`currentFormattedNumber`, 예: `035`)와 안내 창구(`currentCounterName`, 예: `1번 창구로 오세요`)를 화면 중심에 초대형으로 표시.
- **발권 도착 현황 표시**: `lastIssuedFormattedNumber`("현재 `042`번까지 발권됨")와 `waitingCount`("대기 `7`팀")를 표시해 대기 고객이 본인 차례까지 남은 흐름을 쉽게 파악.
- **최근 호출 번호 목록**: 직전 호출된 3~5건(`recentCalls`)을 창구명과 함께 정렬 표시해 방금 지나간 번호도 재확인 가능.
- **다음 대기 순번 미리보기**: 곧 호출 예정인 대기 번호 목록(`nextWaiting`)을 하단 스트립에 표시.
- **호출 및 재호출 강조**: `callEventId`가 변경될 때마다 화면 깜빡임/글로우 펄스와 함께 차임벨 + 한국어 TTS 음성 안내(`"035번 고객님, 1번 창구로 오세요"`)를 재생하며, `isRecall == true`일 경우 "재호출" 강조 표시.

### 2.2 관리자 허브(`Sunbeon Manager`) 다중 채널 연동 (`N : 1 : N`)
- **3-Way 동작 모드 (`DisplayTransportMode`)**:
  1. **BLE Central 모드 (GMP-1)**: 관리자 앱(`SM-XXXX`)의 GATT Service(`9b5e0001-...`)에 연결해 `client.register` / `display.subscribe`를 등록하고, `queue.called` / `queue.state_changed` TX Notify를 실시간 수신. 연결 직후 `queue.status`로 전체 스냅샷 즉시 동기화.
  2. **Server 실시간 동기화 모드 (`grepiu_server`)**: 원거리·대형 매장·다수 디스플레이(`N`대) 환경에서 서버 주소 및 매장/연동 코드로 SSE/WebSocket 구독.
  3. **데모 / 시뮬레이터 모드 (`demo`)**: 관리자 앱 없이도 화면 배치, 숫자 롤링, 차임벨/TTS 사운드를 로컬에서 즉시 미리보기 및 테스트 가능.
- **창구별 필터링 표시**: 디스플레이 설치 위치에 따라 전체 창구 통합 표시 또는 특정 창구(`counterId` 필터, 예: `1번 창구 전용 모니터`)만 필터링하여 표시.
- **자동 재연결 및 스냅샷 캐싱**:
  - 통신이 일시 단절되어도 마지막 수신 스냅샷을 로컬(`shared_preferences`)에 유지해 화면이 비지 않도록 보호.
  - 지수 백오프로 자동 재연결 후 즉시 최신 스냅샷(`queue.status`) 재동기화.

### 2.3 전광판 운영 설정 (`/settings`) & 연결 관리 (`/connection`)
- **화면 및 키오스크 설정**:
  - 화면 꺼짐 방지(Wake-lock) 상시 활성화, 몰입형 전체화면 모드
  - 테마 선택(고대비 Dark 전광판 / Light 전광판), 가로·세로 레이아웃 강제 또는 자동 회전
  - 상단 매장/기관명 및 하단 공지 티커 문구 설정
  - 오조작 방지(설정 버튼 잠금 / 길게 눌러 설정 진입)
- **사운드 & TTS 안내 설정**:
  - 호출 차임벨 On/Off, TTS 한국어 음성 안내 On/Off, 안내 멘트 템플릿, 음성 속도/음량 조절
- **연결 관리 화면 (`/connection`)**:
  - 통신 모드 전환(`BLE` / `Server` / `Demo`), BLE 관리자 장치 스캔(`SM-XXXX`), 서버 코드 연결, 창구 필터 선택, 수신 페이로드 디버그 로그 확인.

---

## 3. 기술 스택 및 의존성

| 분류 | 패키지 | 용도 |
| :--- | :--- | :--- |
| **상태관리 (MVVM)** | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` | 선언적 의존성 주입 및 `Notifier` / `AsyncNotifier` 기반 ViewModel |
| **모델 & 불변성** | `freezed`, `freezed_annotation`, `json_annotation` | `QueueDisplaySnapshot` 계약 모델, 불변 UiState |
| **라우팅** | `go_router` | 전광판 / 연결 설정 / 환경 설정 라우팅 |
| **애니메이션** | `flutter_animate`, Flutter Built-in Physics | 숫자 롤링, 호출 글로우 펄스, 최근 호출 슬라이드 |
| **로컬 캐시/설정** | `shared_preferences` | 마지막 유효 스냅샷, 연결 모드, 창구 필터, 매장/안내 설정 저장 |
| **BLE / 서버 (Phase 2~3)** | `flutter_reactive_ble` (또는 `flutter_blue_plus`), HTTP/SSE 클라이언트 | `BleCentralGateway` 및 서버 SSE 구독 구현체 |
| **사운드/TTS (Phase 2)** | `audioplayers`, `flutter_tts` (또는 네이티브 채널) | 호출 차임벨 및 한국어 음성 안내 |
| **유틸리티** | `intl`, `uuid` | 시각 포맷팅, GMP-1 `reqId` 생성 |

---

## 4. Riverpod MVVM 아키텍처 및 폴더 구조

Feature-First 구조로 기능을 분리하고, 각 기능 내부를 `data` / `domain` / `presentation` 3계층으로 구성합니다.

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── ble/                    # GMP-1 Central 인터페이스, GATT UUID 상수, BlePacketFramer/Codec
│   ├── constants/              # 앱 상수, 기본 안내 문구, 재연결 백오프 상수
│   ├── display/                # Wake-lock 및 몰입형 전체화면 제어 추상화
│   ├── router/                 # GoRouter 설정
│   ├── server/                 # grepiu_server SSE/WebSocket 클라이언트 추상화
│   ├── sound/                  # 차임벨 & 한국어 TTS 안내 서비스
│   ├── theme/                  # DESIGN.md 기반 전광판 컬러, 타이포그래피, 모션 토큰
│   ├── utils/                  # 날짜/시각 포맷터, 로깅 유틸
│   └── widgets/                # 공용 컴포넌트 (RollingNumberText 등)
└── features/
    ├── connection/             # BLE(GMP-1) 스캔/구독 & Server 연결 관리 & Demo 시뮬레이터
    │   ├── data/               # BleDisplayTransport, ServerDisplayTransport, DemoTransport
    │   ├── domain/             # DisplayTransportGateway, ConnectionStateModel
    │   └── presentation/       # ConnectionScreen, ConnectionViewModel
    ├── display_board/          # 메인 순번 전광판 화면 (가로/세로 반응형)
    │   ├── data/               # DisplaySnapshotCacheRepository
    │   ├── domain/             # QueueDisplaySnapshot, RecentCallItem, DisplayBoardState
    │   └── presentation/       # DisplayBoardScreen, DisplayBoardViewModel, widgets/
    └── settings/               # 매장명, 공지 티커, 테마, 사운드/TTS, 잠금 설정
        ├── data/               # DisplaySettingsRepository
        ├── domain/             # DisplaySettingsModel
        └── presentation/       # SettingsScreen, SettingsViewModel
```

---

## 5. 표준 GMP-1 프로토콜 연동 규격 (Display Role)

본 앱은 `Sunbeon Manager`가 노출하는 표준 GMP-1 서비스에 **Central (`role: "display"`)**로 접속합니다.

### GATT UUID (Sunbeon Manager 동일 규격)
- **광고 대상 접두어**: `SM-` (예: `SM-4F2A`)
- **Primary Service UUID**: `9b5e0001-7c2b-4d8e-9b1a-6f3e2c1d0001` (`순번관리하기` 전용 규격)
- **RX Characteristic (Write)**: `9b5e0002-7c2b-4d8e-9b1a-6f3e2c1d0002` — Display → Manager (`client.register`, `display.subscribe`, `queue.status`)
- **TX Characteristic (Notify / Read)**: `9b5e0003-7c2b-4d8e-9b1a-6f3e2c1d0003` — Manager → Display (`ack`, `queue.called`, `queue.state_changed`)
- **Device Info Characteristic (Read)**: `9b5e0004-7c2b-4d8e-9b1a-6f3e2c1d0004`

### 수신 스냅샷 계약 (`QueueDisplaySnapshot`)
```json
{
  "sequenceDate": "2026-12-17",
  "currentCalledNumber": 35,
  "currentFormattedNumber": "035",
  "currentCounterName": "1번 창구",
  "lastIssuedNumber": 42,
  "lastIssuedFormattedNumber": "042",
  "waitingCount": 7,
  "holdCount": 1,
  "callEventId": "uuid-...",
  "isRecall": false,
  "recentCalls": [
    { "formattedNumber": "035", "counterName": "1번 창구", "calledAt": "2026-12-17T02:10:00Z" },
    { "formattedNumber": "034", "counterName": "2번 창구", "calledAt": "2026-12-17T02:08:00Z" }
  ],
  "nextWaiting": ["036", "037", "038", "039"],
  "updatedAt": "2026-12-17T02:10:00Z"
}
```

---

## 6. 단계별 개발 마일스톤

### Phase 0: 프로젝트 부트스트랩 및 기본 구조 구성
- Flutter 프로젝트 생성 (`com.grepiu.sunbeondisplay`, Git 저장소 `app_sunbeon_display` 연결).
- 핵심 패키지 구성 (`riverpod`, `freezed`, `go_router`, `flutter_animate`, `intl`, `shared_preferences`).
- `DESIGN.md` 기반 전광판 디자인 토큰 및 Feature-First 기본 폴더 구조 구축.

### Phase 1: 도메인 계약(`QueueDisplaySnapshot`) & 전광판 UI 구현
- `QueueDisplaySnapshot`, `RecentCallItem`, `DisplaySettings` 도메인 모델 및 로컬 스냅샷 캐시 구현.
- 가로형(TV/태블릿) 및 세로형(키오스크) 반응형 `DisplayBoardScreen` 구현.
- `RollingNumberText` 오도미터 롤링, 호출 글로우 펄스, 하단 공지 티커, 오프라인 데모 시뮬레이터 구현.

### Phase 2: 차임벨/TTS 안내 & 키오스크 화면 제어
- `SoundAnnouncementService` 구현 (`callEventId` 변화 감지 시 차임벨 + 한국어 TTS 안내).
- Wake-lock(화면 꺼짐 방지), 몰입형 전체화면, 설정 잠금(롱프레스 해제) 구현.

### Phase 3: 표준 BLE Central (GMP-1) 연동
- `BlePacketFramer`, `BleProtocolCodec`, `BleCentralGateway` 구현.
- `SM-XXXX` 스캔 → 연결 → `display.subscribe` 등록 → `queue.status` 초기 동기화 → `queue.called` / `queue.state_changed` 실시간 수신 및 자동 재연결 구현.

### Phase 4: Server SSE/WebSocket 연동 (`N`대 확장)
- `grepiu_server` 기반 실시간 구독 구현 (`ServerDisplayTransport`), 창구 필터링 및 다중 전광판 동시 동기화 검증.

### Phase 5: 폴리싱 & QA
- 프레이머/코덱/창구필터/ViewModel/Widget 테스트 보강, `flutter analyze` 0 경고, `dart format`, Android 릴리즈 빌드 점검.
