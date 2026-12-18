import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'display_permission_service.g.dart';

/// Snapshot of runtime permission states required by 순번표시하기.
class DisplayPermissionStatus {
  const DisplayPermissionStatus({
    required this.bluetoothGranted,
    required this.bluetoothPermanentlyDenied,
    required this.onboardingCompleted,
  });

  final bool bluetoothGranted;
  final bool bluetoothPermanentlyDenied;
  final bool onboardingCompleted;

  bool get allRequiredGranted => bluetoothGranted;
  bool get needsOnboarding => !onboardingCompleted || !allRequiredGranted;
}

/// Abstract gateway for checking/requesting permissions in 순번표시하기.
abstract interface class DisplayPermissionGateway {
  Future<DisplayPermissionStatus> checkStatus();
  Future<DisplayPermissionStatus> requestAll();
  Future<void> markOnboardingCompleted();
  Future<bool> openSystemSettings();
}

/// Real Android implementation backed by `permission_handler` & `SharedPreferences`.
class AndroidDisplayPermissionGateway implements DisplayPermissionGateway {
  static const String _onboardingKey = 'sunbeon_display_permissions_onboarded';

  @override
  Future<DisplayPermissionStatus> checkStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_onboardingKey) ?? false;

    if (kIsWeb || !Platform.isAndroid) {
      return DisplayPermissionStatus(
        bluetoothGranted: true,
        bluetoothPermanentlyDenied: false,
        onboardingCompleted: completed,
      );
    }

    final scan = await Permission.bluetoothScan.status;
    final connect = await Permission.bluetoothConnect.status;

    final btGranted = _isAllowed(scan) && _isAllowed(connect);
    final btPermDenied =
        scan.isPermanentlyDenied || connect.isPermanentlyDenied;

    return DisplayPermissionStatus(
      bluetoothGranted: btGranted,
      bluetoothPermanentlyDenied: btPermDenied,
      onboardingCompleted: completed,
    );
  }

  @override
  Future<DisplayPermissionStatus> requestAll() async {
    if (!kIsWeb && Platform.isAndroid) {
      await <Permission>[
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.notification,
      ].request();
    }
    return checkStatus();
  }

  @override
  Future<void> markOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  @override
  Future<bool> openSystemSettings() => openAppSettings();

  bool _isAllowed(PermissionStatus status) =>
      status.isGranted || status.isLimited;
}

/// Fake gateway for deterministic widget/unit tests.
class FakeDisplayPermissionGateway implements DisplayPermissionGateway {
  FakeDisplayPermissionGateway({
    DisplayPermissionStatus? initialStatus,
    this.grantOnRequest = true,
  }) : _status =
           initialStatus ??
           const DisplayPermissionStatus(
             bluetoothGranted: true,
             bluetoothPermanentlyDenied: false,
             onboardingCompleted: true,
           );

  DisplayPermissionStatus _status;
  final bool grantOnRequest;

  @override
  Future<DisplayPermissionStatus> checkStatus() async => _status;

  @override
  Future<DisplayPermissionStatus> requestAll() async {
    if (grantOnRequest) {
      _status = DisplayPermissionStatus(
        bluetoothGranted: true,
        bluetoothPermanentlyDenied: false,
        onboardingCompleted: _status.onboardingCompleted,
      );
    }
    return _status;
  }

  @override
  Future<void> markOnboardingCompleted() async {
    _status = DisplayPermissionStatus(
      bluetoothGranted: _status.bluetoothGranted,
      bluetoothPermanentlyDenied: _status.bluetoothPermanentlyDenied,
      onboardingCompleted: true,
    );
  }

  @override
  Future<bool> openSystemSettings() async => true;
}

@Riverpod(keepAlive: true)
DisplayPermissionGateway displayPermissionGateway(Ref ref) {
  return AndroidDisplayPermissionGateway();
}
