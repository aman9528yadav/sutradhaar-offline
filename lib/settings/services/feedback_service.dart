import 'package:flutter/services.dart';

enum FeedbackKind {
  selection,
  light,
  medium,
  heavy,
  success,
  error,
}

class FeedbackService {
  const FeedbackService._();

  static Future<void> trigger({
    required FeedbackKind kind,
    required bool hapticsEnabled,
    required bool soundEnabled,
  }) async {
    if (hapticsEnabled) {
      try {
        switch (kind) {
          case FeedbackKind.selection:
            await HapticFeedback.selectionClick();
            break;
          case FeedbackKind.light:
            await HapticFeedback.lightImpact();
            break;
          case FeedbackKind.medium:
            await HapticFeedback.mediumImpact();
            break;
          case FeedbackKind.heavy:
            await HapticFeedback.heavyImpact();
            break;
          case FeedbackKind.success:
            await HapticFeedback.mediumImpact();
            break;
          case FeedbackKind.error:
            await HapticFeedback.vibrate();
            break;
        }
      } catch (_) {
        // Safely ignored on platforms without vibration hardware (Web/Desktop).
      }
    }

    if (soundEnabled) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {
        // Safely ignored when OS sound channels are unavailable.
      }
    }
  }
}
