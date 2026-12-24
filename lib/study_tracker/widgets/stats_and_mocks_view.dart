import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/study_models.dart';
import '../state/study_tracker_controller.dart';

class StatsAndMocksView extends StatefulWidget {
  final StudyTrackerController controller;
  final bool darkMode;

  const StatsAndMocksView({
    super.key,
    required this.controller,
    required this.darkMode,
  });

  @override
  State<StatsAndMocksView> createState() => _StatsAndMocksViewState();
}

class _StatsAndMocksViewState extends State<StatsAndMocksView> {
  int _activeSegment = 0; // 0 = Stats, 1 = Mock Tests

  void _showAddMockDialog(BuildContext context) {
    final activeExam = widget.controller.activeExam;
    final titleCtrl = TextEditingController();
    final scoreCtrl = TextEditingController();
    final maxCtrl = TextEditingController(text: '${activeExam.maxScore}');
    final accuracyCtrl = TextEditingController(text: '85');
    MistakeTag selectedMistake = MistakeTag.none;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) {
          final isDark = widget.darkMode;
          final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
          final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
          final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
          const orangeAccent = Color(0xFFF97316);

          return AlertDialog(
            backgroundColor: bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Log Mock Test Result', style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(labelText: 'Test Title', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: scoreCtrl,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: textColor),
                          decoration: const InputDecoration(labelText: 'Marks Obtained', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: maxCtrl,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: textColor),
                          decoration: const InputDecoration(labelText: 'Max Marks', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: accuracyCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(labelText: 'Accuracy % (Optional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<MistakeTag>(
                    value: selectedMistake,
                    dropdownColor: bgColor,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(labelText: 'Primary Mistake Tag', border: OutlineInputBorder()),
                    items: MistakeTag.values
                        .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDlgState(() => selectedMistake = val);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final obtained = int.tryParse(scoreCtrl.text.trim()) ?? 0;
                  final maxScore = int.tryParse(maxCtrl.text.trim()) ?? activeExam.maxScore;
                  final accuracy = double.tryParse(accuracyCtrl.text.trim());

                  final mock = MockTestItem(
                    id: 'mock-${DateTime.now().millisecondsSinceEpoch}',
                    examId: activeExam.id,
                    type: 'Full Test',
                    title: titleCtrl.text.trim(),
                    date: DateTime.now().toString().split(' ')[0],
                    totalObtained: obtained,
                    maxMarks: maxScore,
                    accuracy: accuracy,
                    mistakeTag: selectedMistake,
                  );

                  widget.controller.addMockTest(mock);
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: orangeAccent, foregroundColor: Colors.white),
                child: const Text('Save Mock Test'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeExam = widget.controller.activeExam;
    final isDark = widget.darkMode;
    final cardBg = isDark ? const Color(0xFF141720) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const orangeAccent = Color(0xFFF97316);

    return Column(
      children: [
        // Segment Selector (Stats vs Mock Tests)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subColor.withValues(alpha: 0.15)),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeSegment = 0),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _activeSegment == 0 ? orangeAccent : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'STATS & PROGRESS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _activeSegment == 0 ? Colors.white : textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeSegment = 1),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _activeSegment == 1 ? orangeAccent : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'MOCK TESTS (${widget.controller.mockTests.length})',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _activeSegment == 1 ? Colors.white : textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Segment Body
        Expanded(
          child: _activeSegment == 0
              ? ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    // Summary Grid Cards
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: subColor.withValues(alpha: 0.15)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Hours', style: TextStyle(color: subColor, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text(
                                  '${(activeExam.totalLoggedMinutes / 60).toStringAsFixed(1)}h',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: orangeAccent,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: subColor.withValues(alpha: 0.15)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Syllabus Done', style: TextStyle(color: subColor, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text(
                                  '${activeExam.overallCompletionPercent.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF10B981),
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Subject Completion Rings List
                    Text('Subject Progress Breakdown', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 10),

                    ...activeExam.subjects.map((sub) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: subColor.withValues(alpha: 0.15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(sub.name, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(
                                    '${sub.completionPercent.toStringAsFixed(0)}% • ${sub.totalLoggedMinutes}m',
                                    style: const TextStyle(color: orangeAccent, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (sub.completionPercent / 100.0).clamp(0.0, 1.0),
                                  backgroundColor: subColor.withValues(alpha: 0.15),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                                  minHeight: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mock Test Logs', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                        ElevatedButton.icon(
                          onPressed: () => _showAddMockDialog(context),
                          icon: const Icon(LucideIcons.plus, size: 14),
                          label: const Text('Add Mock Result', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: orangeAccent, foregroundColor: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (widget.controller.mockTests.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text('No mock tests logged yet', style: TextStyle(color: subColor)),
                        ),
                      )
                    else
                      ...widget.controller.mockTests.map((mock) {
                        return Card(
                          color: cardBg,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: subColor.withValues(alpha: 0.15)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(mock.title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                                    Text(
                                      '${mock.totalObtained} / ${mock.maxMarks} (${mock.scorePercentage.toStringAsFixed(0)}%)',
                                      style: const TextStyle(color: orangeAccent, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text('Date: ${mock.date}', style: TextStyle(color: subColor, fontSize: 11)),
                                    if (mock.accuracy != null) ...[
                                      const SizedBox(width: 10),
                                      Text('Accuracy: ${mock.accuracy!.toStringAsFixed(0)}%', style: TextStyle(color: subColor, fontSize: 11)),
                                    ],
                                  ],
                                ),
                                if (mock.mistakeTag != MistakeTag.none) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Mistake: ${mock.mistakeTag.label}',
                                      style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
        ),
      ],
    );
  }
}
