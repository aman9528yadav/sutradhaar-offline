import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'local_storage_manager.dart';
import 'notification_service.dart';
import 'stopwatch_service.dart';
import 'timer_service.dart';

class BackgroundServiceManager with WidgetsBindingObserver {
  static const MethodChannel _channel = MethodChannel('sutradhaar/timer_stopwatch_bg');

  final LocalStorageManager storage = LocalStorageManager();
  final NotificationService notifications = NotificationService();
  late final TimerService timer = TimerService(storage);
  late final StopwatchService stopwatch = StopwatchService(storage);

  void Function(Map<String, dynamic> bgState)? onSyncFromNative;
  bool _initialized = false;

  void init({void Function(Map<String, dynamic> bgState)? onSync}) {
    onSyncFromNative = onSync;
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onServiceEvent') {
        await syncFromNative();
      }
    });
  }

  Future<void> syncFromNative() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getBackgroundState');
      if (raw != null && onSyncFromNative != null) {
        onSyncFromNative!(raw);
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      syncFromNative();
    }
  }

  void dispose() {
    if (_initialized) {
      WidgetsBinding.instance.removeObserver(this);
      _initialized = false;
    }
  }
}
