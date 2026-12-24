import 'package:flutter/services.dart';

class FeedbackService {
  const FeedbackService._();

  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> tapLight() async {
    try {
      await HapticFeedback.lightImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> medium() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> success() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> error({bool vibrate = true}) async {
    try {
      await HapticFeedback.heavyImpact();
      if (vibrate) {
        await HapticFeedback.vibrate();
      }
    } catch (_) {}
  }
}
