import 'package:flutter/services.dart';
import 'local_storage_manager.dart';
import 'stopwatch_state_manager.dart';

class StopwatchService {
  static const MethodChannel _channel = MethodChannel('sutradhaar/timer_stopwatch_bg');
  final StopwatchStateManager state = StopwatchStateManager();
  final LocalStorageManager _storage;

  StopwatchService(this._storage);

  Future<void> start({required int startTsMs, required int accumulatedMs}) async {
    state.running = true;
    state.startTsMs = startTsMs;
    state.accumulatedMs = accumulatedMs;
    await _storage.saveStopwatchState(
      running: true,
      startTsMs: startTsMs,
      accumulatedMs: accumulatedMs,
    );
    try {
      await _channel.invokeMethod('startStopwatch', {
        'startMs': startTsMs,
        'accumMs': accumulatedMs,
      });
    } catch (_) {}
  }

  Future<void> pause(int accumulatedMs) async {
    state.running = false;
    state.startTsMs = null;
    state.accumulatedMs = accumulatedMs;
    await _storage.saveStopwatchState(
      running: false,
      startTsMs: null,
      accumulatedMs: accumulatedMs,
    );
    try {
      await _channel.invokeMethod('pauseStopwatch');
    } catch (_) {}
  }

  Future<void> resume({required int startTsMs, required int accumulatedMs}) async {
    state.running = true;
    state.startTsMs = startTsMs;
    state.accumulatedMs = accumulatedMs;
    await _storage.saveStopwatchState(
      running: true,
      startTsMs: startTsMs,
      accumulatedMs: accumulatedMs,
    );
    try {
      await _channel.invokeMethod('resumeStopwatch');
    } catch (_) {}
  }

  Future<void> stop() async {
    state.running = false;
    state.startTsMs = null;
    state.accumulatedMs = 0;
    await _storage.saveStopwatchState(
      running: false,
      startTsMs: null,
      accumulatedMs: 0,
    );
    try {
      await _channel.invokeMethod('stopStopwatch');
    } catch (_) {}
  }
}
