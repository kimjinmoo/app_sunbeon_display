# Google Play Console 포그라운드 서비스(`connectedDevice`) 제출 안내 — 순번표시하기

- **데모 영상 파일**: `markets/foreground_service_demo_display.mp4`
- **포그라운드 서비스 유형**: `connectedDevice` (`DisplayBleKeepAliveService`)

## Play Console 소명 문구 (한국어)
```
순번표시하기는 매장·병원·창구 벽면이나 데스크에 설치해 대기 고객에게 호출 번호를 실시간으로 안내하는 전광판 앱입니다.
근거리 블루투스(BLE)로 연결된 순번관리하기 기기로부터 호출 번호와 대기 현황을 끊김 없이 수신하고, 일시적 화면 전환이나 백그라운드 상태에서도 자동 재연결 및 실시간 동기화를 유지하기 위해 `connectedDevice` 포그라운드 서비스를 사용합니다. 연결 유지 중에는 상단 알림바에 연결 상태를 표시하며, 사용자가 연결을 해제하거나 앱을 종료하면 즉시 중지됩니다.
```

## Play Console Declaration (English)
```
Sunbeon Display is a dedicated queue display board app that receives real-time called ticket numbers and counter announcements over Bluetooth Low Energy (BLE) from a paired Sunbeon Manager device.
The `connectedDevice` foreground service (`DisplayBleKeepAliveService`) maintains the active BLE connection and automatic reconnection/sync so customers never miss a live queue call even if the app briefly enters the background. A persistent notification shows the active connection status, and the service stops immediately when the user disconnects or closes the app.
```
