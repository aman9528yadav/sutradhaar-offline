class TimerStateManager {
  bool running = false;
  int? endTsMs;
  int pausedRemainingMs = 0;
  String label = 'Timer';

  int remainingMsAt(int nowMs) {
    if (!running || endTsMs == null) return pausedRemainingMs;
    final rem = endTsMs! - nowMs;
    return rem > 0 ? rem : 0;
  }
}
