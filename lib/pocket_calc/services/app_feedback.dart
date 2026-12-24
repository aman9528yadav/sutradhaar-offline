import 'package:flutter/services.dart';

class AppFeedback {
  const AppFeedback._();

  static Future<void> selection({bool playSound = true}) async {
    await HapticFeedback.selectionClick();
    if (playSound) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> light({bool playSound = false}) async {
    await HapticFeedback.lightImpact();
    if (playSound) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> medium({bool playSound = true}) async {
    await HapticFeedback.mediumImpact();
    if (playSound) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> warning() async {
    await HapticFeedback.heavyImpact();
    await SystemSound.play(SystemSoundType.alert);
  }
}
