import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the Android process, partial CPU wake lock, and BLE Central sync
/// alive while `순번표시하기` is in the background or screen-dimmed.
abstract final class DisplayBleKeepAliveService {
  static const MethodChannel _channel = MethodChannel(
    'com.grepiu.sunbeondisplay/ble_keep_alive',
  );

  static Future<bool> start({required String managerName}) async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('start', <String, dynamic>{
            'managerName': managerName,
          }) ??
          false;
    } catch (e) {
      debugPrint('DisplayBleKeepAliveService.start failed: $e');
      return false;
    }
  }

  static Future<void> stop() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (e) {
      debugPrint('DisplayBleKeepAliveService.stop failed: $e');
    }
  }

  static Future<bool> isRunning() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isRunning') ?? false;
    } catch (_) {
      return false;
    }
  }
}
