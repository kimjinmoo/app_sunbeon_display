import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Plays a notification chime on Android when a new call arrives on the board.
abstract final class DisplayChimeService {
  static const MethodChannel _channel = MethodChannel(
    'com.grepiu.sunbeondisplay/sound',
  );

  static Future<void> playCallChime() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('playCallChime');
    } catch (e) {
      debugPrint('Display chime skipped/failed: $e');
    }
  }
}
