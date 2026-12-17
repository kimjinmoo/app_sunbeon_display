import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Controls Android `FLAG_KEEP_SCREEN_ON` for unattended display boards.
abstract final class ScreenKeepOnService {
  static const MethodChannel _channel = MethodChannel(
    'com.grepiu.sunbeondisplay/screen_keep_on',
  );

  static Future<bool> setEnabled(bool enabled) async {
    if (kIsWeb || !Platform.isAndroid) return false;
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
