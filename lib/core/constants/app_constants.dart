/// Application-wide constants for 순번표시하기 (Sunbeon Display).
abstract final class AppConstants {
  static const String appName = '순번표시하기';
  static const String applicationId = 'com.grepiu.sunbeondisplay';
  static const String fallbackAppVersion = '1.0.0';
  static const String versionApiHost = 'conf.grepiu.com';
  static const String versionApiPath = '/common-api/v1/app/version';
  static const String privacyPolicyUrl =
      'https://www.grepiu.com/sunbeon_display_privacy.html';
  static const String defaultAnnouncement = '접수 후 잠시만 기다려 주시면 순서대로 안내해 드립니다.';

  /// Dedicated GMP-1 BLE service UUID & prefix exposed by 순번관리하기.
  static const String managerBlePrefix = 'SM-';
  static const String serviceUuid = '9b5e0001-7c2b-4d8e-9b1a-6f3e2c1d0001';
  static const String rxCharacteristicUuid =
      '9b5e0002-7c2b-4d8e-9b1a-6f3e2c1d0002';
  static const String txCharacteristicUuid =
      '9b5e0003-7c2b-4d8e-9b1a-6f3e2c1d0003';
}
