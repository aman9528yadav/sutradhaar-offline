import 'package:flutter/services.dart';

/// Non-blocking haptic & system sound helper.
/// Safely wraps platform channels in try/catch so Web, Desktop, and
/// emulators without vibration hardware never throw or stall UI updates.
class FeedbackService {
  const FeedbackService._();

  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> lightImpact() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> mediumImpact() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> deleteFeedback() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }
}
