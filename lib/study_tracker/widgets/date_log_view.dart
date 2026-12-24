import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/study_models.dart';
import '../state/study_tracker_controller.dart';

class DateLogView extends StatelessWidget {
  final StudyTrackerController controller;
  final bool darkMode;

  const DateLogView({
    super.key,
    required this.controller,
    required this.darkMode,
  });

  void _showAddLogDialog(BuildContext context) {
    final activeExam = controller.activeExam;
    if (activeExam.subjects.isEmpty) return;

    String selectedSubId = activeExam.subjects.first.id;
    final minutesCtrl = TextEditingController(text: '60');
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) {
          final isDark = darkMode;
          final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
          final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
          final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
          const orangeAccent = Color(0xFFF97316);

          return AlertDialog(
            backgroundColor: bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Log Study Hours', style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedSubId,
                  dropdownColor: bgColor,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()),
                  items: activeExam.subjects
                      .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDlgState(() => selectedSubId = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: minutesCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Duration (Minutes)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Topic Note (Optional)', border: OutlineInputBorder()),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final mins = int.tryParse(minutesCtrl.text.trim()) ?? 0;
                  if (mins > 0) {
                    controller.logStudyMinutes(
                      subjectId: selectedSubId,
                      minutes: mins,
                      note: noteCtrl.text.trim(),
                    );
                  }
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: orangeAccent, foregroundColor: Colors.white),
                child: const Text('Save Log'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeExam = controller.activeExam;
    final isDark = darkMode;
    final cardBg = isDark ? const Color(0xFF141720) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const orangeAccent = Color(0xFFF97316);

    final todayLogs = controller.logs.where((l) => l.date == controller.selectedLogDate).toList();
    int todayTotalMins = 0;
    for (final l in todayLogs) {
      todayTotalMins += l.minutes;
    }

    final double todayTotalHours = todayTotalMins / 60.0;
    final double goalHours = activeExam.dailyGoalMinutes / 60.0;
    final double progressRatio = (todayTotalMins / activeExam.dailyGoalMinutes).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Daily Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: subColor.withValues(alpha: 0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Goal & Hours', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(
                    '${todayTotalHours.toStringAsFixed(1)}h / ${goalHours.toStringAsFixed(1)}h',
                    style: const TextStyle(
                      color: orangeAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  backgroundColor: orangeAccent.withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(orangeAccent),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Session Logs (${todayLogs.length})', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
            ElevatedButton.icon(
              onPressed: () => _showAddLogDialog(context),
              icon: const Icon(LucideIcons.plus, size: 14),
              label: const Text('Log Hours', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: orangeAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (todayLogs.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text('No study sessions logged for this date', style: TextStyle(color: subColor)),
            ),
          )
        else
          ...todayLogs.map((l) {
            final subName = activeExam.subjects
                .firstWhere((s) => s.id == l.subjectId, orElse: () => SubjectNode(id: '', examId: '', name: 'Subject'))
                .name;

            return Card(
              color: cardBg,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: subColor.withValues(alpha: 0.15)),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: orangeAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(LucideIcons.clock, color: orangeAccent, size: 18),
                ),
                title: Text(subName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: l.note.isNotEmpty ? Text(l.note, style: TextStyle(color: subColor, fontSize: 11)) : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l.minutes}m',
                      style: const TextStyle(
                        color: orangeAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.redAccent),
                      onPressed: () => controller.deleteLog(l.id),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
