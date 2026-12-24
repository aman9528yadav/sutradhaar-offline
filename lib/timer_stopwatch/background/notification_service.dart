import 'package:flutter/services.dart';

class NotificationService {
  static const MethodChannel _channel = MethodChannel('sutradhaar/timer_stopwatch_bg');
  bool _permissionGranted = false;

  bool get permissionGranted => _permissionGranted;

  Future<bool> ensurePermission() async {
    try {
      final res = await _channel.invokeMethod<bool>('requestNotificationPermission');
      _permissionGranted = res ?? false;
      return _permissionGranted;
    } catch (_) {
      _permissionGranted = false;
      return false;
    }
  }
}
