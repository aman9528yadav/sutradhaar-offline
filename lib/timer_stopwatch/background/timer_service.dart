import 'package:flutter/services.dart';
import 'local_storage_manager.dart';
import 'timer_state_manager.dart';

class TimerService {
  static const MethodChannel _channel = MethodChannel('sutradhaar/timer_stopwatch_bg');
  final TimerStateManager state = TimerStateManager();
  final LocalStorageManager _storage;

  TimerService(this._storage);

  Future<void> start({required int endTsMs, required String label}) async {
    state.running = true;
    state.endTsMs = endTsMs;
    state.label = label;
    await _storage.saveTimerState(
      running: true,
      endTsMs: endTsMs,
      pausedRemainingMs: state.pausedRemainingMs,
      label: label,
    );
    try {
      await _channel.invokeMethod('startTimer', {'endMs': endTsMs, 'label': label});
    } catch (_) {}
  }

  Future<void> pause(int remainingMs) async {
    state.running = false;
    state.endTsMs = null;
    state.pausedRemainingMs = remainingMs;
    await _storage.saveTimerState(
      running: false,
      endTsMs: null,
      pausedRemainingMs: remainingMs,
      label: state.label,
    );
    try {
      await _channel.invokeMethod('pauseTimer');
    } catch (_) {}
  }

  Future<void> resume({required int endTsMs, required String label}) async {
    state.running = true;
    state.endTsMs = endTsMs;
    state.label = label;
    await _storage.saveTimerState(
      running: true,
      endTsMs: endTsMs,
      pausedRemainingMs: state.pausedRemainingMs,
      label: label,
    );
    try {
      await _channel.invokeMethod('resumeTimer');
    } catch (_) {}
  }

  Future<void> stop() async {
    state.running = false;
    state.endTsMs = null;
    await _storage.saveTimerState(
      running: false,
      endTsMs: null,
      pausedRemainingMs: state.pausedRemainingMs,
      label: state.label,
    );
    try {
      await _channel.invokeMethod('stopTimer');
    } catch (_) {}
  }
}
