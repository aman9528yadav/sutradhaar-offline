class StopwatchStateManager {
  bool running = false;
  int? startTsMs;
  int accumulatedMs = 0;

  int elapsedMsAt(int nowMs) {
    if (!running || startTsMs == null) return accumulatedMs;
    final delta = nowMs - startTsMs!;
    return accumulatedMs + (delta > 0 ? delta : 0);
  }
}
