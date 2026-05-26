import 'package:flutter/services.dart';
import 'debug_log.dart';

const _channel = MethodChannel('khushu/settings');

Future<void> openPermissionSettings() async {
  try {
    await _channel.invokeMethod('openPermissionSettings');
  } catch (e) {
    DebugLog.gpsWarning('Failed to open permission settings: $e');
  }
}
