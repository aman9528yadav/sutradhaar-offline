import 'package:flutter/services.dart';

/// Non-blocking haptic and system sound wrapper that safely degrades
/// on Web, Desktop, or emulators without throwing exceptions.
class FeedbackHelper {
  const FeedbackHelper._();

  static Future<void> lightImpact() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // Safely ignored on unsupported platforms
    }
  }

  static Future<void> selectionClick() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Safely ignored on unsupported platforms
    }
  }

  static Future<void> mediumImpact() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // Safely ignored on unsupported platforms
    }
  }
}
