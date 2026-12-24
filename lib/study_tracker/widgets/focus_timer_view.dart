import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../state/study_tracker_controller.dart';

class FocusTimerView extends StatelessWidget {
  final StudyTrackerController controller;
  final bool darkMode;

  const FocusTimerView({
    super.key,
    required this.controller,
    required this.darkMode,
  });

  String _formatSeconds(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = darkMode;
    final cardBg = isDark ? const Color(0xFF141720) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const orangeAccent = Color(0xFFF97316);

    final isRunning = controller.isTimerRunning;
    final displaySec = controller.timerRemainingSeconds;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Timer Presets Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [15, 25, 50, 90].map((m) {
              final isSel = controller.timerPresetMinutes == m && !controller.isTimerCountUp;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text('${m}m'),
                  selected: isSel,
                  selectedColor: orangeAccent,
                  backgroundColor: cardBg,
                  labelStyle: TextStyle(
                    color: isSel ? Colors.white : textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) => controller.configureTimerTarget(presetMinutes: m, isCountUp: false),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Big Timer Clock Display Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
            decoration: BoxDecoration(
              color: cardBg,
              shape: BoxShape.circle,
              border: Border.all(color: orangeAccent, width: 4),
              boxShadow: const [
                BoxShadow(color: Color(0x33F97316), blurRadius: 20, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatSeconds(displaySec),
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    color: orangeAccent,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRunning ? '● Session Running' : 'Paused',
                  style: TextStyle(fontSize: 12, color: isRunning ? const Color(0xFF10B981) : subColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Timer Action Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FloatingActionButton.large(
                backgroundColor: isRunning ? Colors.amber : orangeAccent,
                foregroundColor: Colors.white,
                onPressed: () {
                  if (isRunning) {
                    controller.pauseTimer();
                  } else {
                    controller.startTimer();
                  }
                },
                child: Icon(isRunning ? LucideIcons.pause : LucideIcons.play, size: 32),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                backgroundColor: cardBg,
                foregroundColor: Colors.redAccent,
                onPressed: controller.resetTimer,
                child: const Icon(LucideIcons.rotateCcw, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
