import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controls Android `FLAG_KEEP_SCREEN_ON` and persists the user preference
/// for unattended display boards (defaults to `true`).
abstract final class ScreenKeepOnService {
  static const String _prefKey = 'sunbeon_display_keep_screen_on';
  static const MethodChannel _channel = MethodChannel(
    'com.grepiu.sunbeondisplay/screen_keep_on',
  );

  static Future<bool> loadSavedPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_prefKey) ?? true;
    } catch (e) {
      debugPrint('ScreenKeepOn load preference failed: $e');
      return true;
    }
  }

  static Future<void> restoreSavedPreference() async {
    final enabled = await loadSavedPreference();
    await setEnabled(enabled, persist: false);
  }

  static Future<bool> setEnabled(bool enabled, {bool persist = true}) async {
    if (persist) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefKey, enabled);
      } catch (e) {
        debugPrint('ScreenKeepOn save preference failed: $e');
      }
    }
    if (kIsWeb || !Platform.isAndroid) return enabled;
    try {
      return await _channel.invokeMethod<bool>('setEnabled', <String, dynamic>{
            'enabled': enabled,
          }) ??
          false;
    } catch (e) {
      debugPrint('ScreenKeepOn failed: $e');
      return false;
    }
  }
}
