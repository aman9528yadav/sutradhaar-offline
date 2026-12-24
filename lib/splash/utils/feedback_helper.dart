import 'package:flutter/services.dart';

/// Non-blocking haptic & system sound helper with safe fallback across platforms.
class FeedbackHelper {
  const FeedbackHelper._();

  static Future<void> triggerReplayFeedback() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Ignore on desktop/web environments without haptic hardware.
    }
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {
      // Ignore when OS system click sounds are disabled or unavailable.
    }
  }
}
