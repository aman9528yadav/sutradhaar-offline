import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageManager {
  static const String _keyTimerRunning = 'bg_dart_timer_running';
  static const String _keyTimerEndMs = 'bg_dart_timer_end_ms';
  static const String _keyTimerPausedRemMs = 'bg_dart_timer_paused_rem_ms';
  static const String _keyTimerLabel = 'bg_dart_timer_label';

  static const String _keySwRunning = 'bg_dart_sw_running';
  static const String _keySwStartMs = 'bg_dart_sw_start_ms';
  static const String _keySwAccumMs = 'bg_dart_sw_accum_ms';

  Future<void> saveTimerState({
    required bool running,
    required int? endTsMs,
    required int pausedRemainingMs,
    required String label,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyTimerRunning, running);
      await prefs.setInt(_keyTimerEndMs, endTsMs ?? 0);
      await prefs.setInt(_keyTimerPausedRemMs, pausedRemainingMs);
      await prefs.setString(_keyTimerLabel, label);
    } catch (_) {}
  }

  Future<void> saveStopwatchState({
    required bool running,
    required int? startTsMs,
    required int accumulatedMs,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keySwRunning, running);
      await prefs.setInt(_keySwStartMs, startTsMs ?? 0);
      await prefs.setInt(_keySwAccumMs, accumulatedMs);
    } catch (_) {}
  }
}
