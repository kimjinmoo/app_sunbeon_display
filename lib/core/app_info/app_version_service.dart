import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

/// Checks app version against `conf.grepiu.com` (same API contract as
/// `grepiu_sign_app` and `app_sunbeon`) using [AppConstants.applicationId].
abstract final class AppVersionService {
  static const MethodChannel _channel = MethodChannel(
    'com.grepiu.sunbeondisplay/app_info',
  );

  /// Normalizes any version string (e.g. `v1.0.0+1`, `1.0`) into `MAJOR.MINOR.PATCH` (`1.0.0`).
  static String normalizeVersion(String raw) {
    final cleaned = raw
        .trim()
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('+')
        .first;
    final parts = cleaned
        .split('.')
        .where((p) => p.trim().isNotEmpty)
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final major = parts.isNotEmpty ? parts[0] : 1;
    final minor = parts.length > 1 ? parts[1] : 0;
    final patch = parts.length > 2 ? parts[2] : 0;
    return '$major.$minor.$patch';
  }

  static Future<String> getCurrentVersion() async {
    if (kIsWeb || !Platform.isAndroid) {
      return AppConstants.fallbackAppVersion;
    }
    try {
      final version = await _channel.invokeMethod<String>('getAppVersion');
      if (version != null && version.trim().isNotEmpty) {
        return normalizeVersion(version);
      }
    } catch (e) {
      debugPrint('AppVersionService.getCurrentVersion failed: $e');
    }
    return AppConstants.fallbackAppVersion;
  }

  /// Calls `GET https://conf.grepiu.com/common-api/v1/app/version`
  /// with `appPackage=com.grepiu.sunbeondisplay&os=ANDROID`.
  static Future<String?> checkLatestVersion() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final os = (!kIsWeb && Platform.isIOS) ? 'IOS' : 'ANDROID';
      final uri = Uri.https(
        AppConstants.versionApiHost,
        AppConstants.versionApiPath,
        <String, String>{'appPackage': AppConstants.applicationId, 'os': os},
      );
      final req = await client.getUrl(uri);
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final body = await utf8.decoder.bind(res).join();
        final json = jsonDecode(body);
        if (json is Map<String, dynamic> && json['code'] == '200') {
          final message = json['message']?.toString().trim();
          if (message != null && message.isNotEmpty) {
            return normalizeVersion(message);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('AppVersionService.checkLatestVersion failed: $e');
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<bool> openPlayStore() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('openStore', <String, dynamic>{
            'appPackage': AppConstants.applicationId,
          }) ??
          false;
    } catch (e) {
      debugPrint('AppVersionService.openPlayStore failed: $e');
      return false;
    }
  }

  /// Strict 3-part semantic version comparator (`MAJOR.MINOR.PATCH`, e.g. `1.0.0`).
  static int compareVersions(String v1, String v2) {
    List<int> parseVersionParts(String versionStr) {
      return normalizeVersion(
        versionStr,
      ).split('.').map((part) => int.tryParse(part) ?? 0).toList();
    }

    final parts1 = parseVersionParts(v1);
    final parts2 = parseVersionParts(v2);

    for (var i = 0; i < 3; i++) {
      final num1 = i < parts1.length ? parts1[i] : 0;
      final num2 = i < parts2.length ? parts2[i] : 0;
      if (num1 > num2) return 1;
      if (num1 < num2) return -1;
    }
    return 0;
  }

  static bool isUpdateAvailable(String? latestVersion, String currentVersion) {
    if (latestVersion == null || latestVersion.trim().isEmpty) return false;
    return compareVersions(latestVersion, currentVersion) > 0;
  }
}
