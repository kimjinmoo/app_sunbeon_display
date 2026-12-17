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

  static Future<String> getCurrentVersion() async {
    if (kIsWeb || !Platform.isAndroid) {
      return AppConstants.fallbackAppVersion;
    }
    try {
      final version = await _channel.invokeMethod<String>('getAppVersion');
      if (version != null && version.trim().isNotEmpty) {
        return version.trim();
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
            return message;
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

  /// Semantic version comparator (1.0.0 structure).
  static int compareVersions(String v1, String v2) {
    List<int> parseVersionParts(String versionStr) {
      final clean = versionStr.trim().split('+').first;
      return clean
          .split('.')
          .map(
            (part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
          )
          .toList();
    }

    final parts1 = parseVersionParts(v1);
    final parts2 = parseVersionParts(v2);
    final maxLength = parts1.length > parts2.length
        ? parts1.length
        : parts2.length;

    for (var i = 0; i < maxLength; i++) {
      final num1 = i < parts1.length ? parts1[i] : 0;
      final num2 = i < parts2.length ? parts2[i] : 0;
      if (num1 > num2) return 1;
      if (num1 < num2) return -1;
    }

    int parseBuildNumber(String versionStr) {
      final parts = versionStr.trim().split('+');
      if (parts.length > 1) {
        return int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      }
      return 0;
    }

    final build1 = parseBuildNumber(v1);
    final build2 = parseBuildNumber(v2);
    if (build1 > build2) return 1;
    if (build1 < build2) return -1;
    return 0;
  }

  static bool isUpdateAvailable(String? latestVersion, String currentVersion) {
    if (latestVersion == null || latestVersion.trim().isEmpty) return false;
    return compareVersions(latestVersion, currentVersion) > 0;
  }
}
