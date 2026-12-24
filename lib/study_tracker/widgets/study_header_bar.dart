import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/study_models.dart';
import '../state/study_tracker_controller.dart';

class StudyHeaderBar extends StatelessWidget {
  final StudyTrackerController controller;
  final bool darkMode;

  const StudyHeaderBar({
    super.key,
    required this.controller,
    required this.darkMode,
  });

  @override
  Widget build(BuildContext context) {
    final activeExam = controller.activeExam;
    final isDark = darkMode;
    final cardBg = isDark ? const Color(0xFF141720) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const orangeAccent = Color(0xFFF97316);
    const blueAccent = Color(0xFF3B82F6);

    return Container(
      color: cardBg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          // Top Strip: Exam Switcher, Countdown & Streak
          Row(
            children: [
              // Exam Switcher Popup Chip
              PopupMenuButton<String>(
                color: cardBg,
                initialValue: controller.activeExamId,
                onSelected: controller.switchActiveExam,
                itemBuilder: (ctx) => controller.exams
                    .map((e) => PopupMenuItem<String>(
                          value: e.id,
                          child: Row(
                            children: [
                              Icon(
                                e.id == controller.activeExamId
                                    ? LucideIcons.check
                                    : LucideIcons.graduationCap,
                                size: 16,
                                color: blueAccent,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                e.name,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: e.id == controller.activeExamId
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: blueAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: blueAccent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.graduationCap, size: 14, color: blueAccent),
                      const SizedBox(width: 6),
                      Text(
                        activeExam.name,
                        style: const TextStyle(
                          color: blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(LucideIcons.chevronDown, size: 12, color: blueAccent),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Countdown Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: orangeAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: orangeAccent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.hourglass, size: 12, color: orangeAccent),
                    const SizedBox(width: 4),
                    Text(
                      activeExam.daysRemaining >= 0
                          ? '${activeExam.daysRemaining} days left'
                          : 'Exam Passed',
                      style: const TextStyle(
                        color: orangeAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Overall Completion Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${activeExam.overallCompletionPercent.toStringAsFixed(0)}% Done',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Subject Filter Pills Row
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterPill(
                  id: 'all',
                  label: 'All Subjects',
                  isSelected: controller.selectedSubjectFilterId == 'all',
                  onTap: () => controller.setSelectedSubjectFilter('all'),
                  textColor: textColor,
                  subColor: subColor,
                  blueAccent: blueAccent,
                ),
                ...activeExam.subjects.map((sub) => Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: _buildFilterPill(
                        id: sub.id,
                        label: sub.name,
                        isSelected: controller.selectedSubjectFilterId == sub.id,
                        onTap: () => controller.setSelectedSubjectFilter(sub.id),
                        textColor: textColor,
                        subColor: subColor,
                        blueAccent: blueAccent,
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String id,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Color textColor,
    required Color subColor,
    required Color blueAccent,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? blueAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? blueAccent : subColor.withValues(alpha: 0.25),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : textColor,
            ),
          ),
        ),
      ),
    );
  }
}
