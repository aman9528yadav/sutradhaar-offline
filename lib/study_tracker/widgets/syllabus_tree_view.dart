import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/study_models.dart';
import '../state/study_tracker_controller.dart';

class SyllabusTreeView extends StatelessWidget {
  final StudyTrackerController controller;
  final bool darkMode;
  final Function(SubjectNode, ChapterNode, TopicNode, SubtopicNode?) onPlayTimer;

  const SyllabusTreeView({
    super.key,
    required this.controller,
    required this.darkMode,
    required this.onPlayTimer,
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

    final subjects = controller.selectedSubjectFilterId == 'all'
        ? activeExam.subjects
        : activeExam.subjects
            .where((s) => s.id == controller.selectedSubjectFilterId)
            .toList();

    return Column(
      children: [
        // Search & Revision Filter Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    style: TextStyle(color: textColor, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search chapters, topics...',
                      hintStyle: TextStyle(color: subColor, fontSize: 12),
                      prefixIcon: Icon(LucideIcons.search, size: 16, color: subColor),
                      filled: true,
                      fillColor: cardBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: subColor.withValues(alpha: 0.2)),
                      ),
                    ),
                    onChanged: controller.setSearchQuery,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                color: cardBg,
                initialValue: controller.activeRevisionFilter,
                onSelected: controller.setRevisionFilter,
                itemBuilder: (ctx) => [
                  PopupMenuItem(value: 'all', child: Text('All Nodes', style: TextStyle(color: textColor))),
                  PopupMenuItem(value: 'due', child: Text('Due (<100%)', style: TextStyle(color: textColor))),
                  PopupMenuItem(value: 'rev', child: Text('Needs Revision', style: TextStyle(color: textColor))),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: subColor.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.filter, size: 14, color: orangeAccent),
                      const SizedBox(width: 4),
                      Text(
                        controller.activeRevisionFilter.toUpperCase(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: orangeAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Syllabus Tree List
        Expanded(
          child: subjects.isEmpty
              ? Center(
                  child: Text('No subjects found', style: TextStyle(color: subColor)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  itemCount: subjects.length,
                  itemBuilder: (ctx, idx) {
                    final sub = subjects[idx];

                    return ExpansionTile(
                      key: ValueKey(sub.id),
                      initiallyExpanded: true,
                      tilePadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Text(
                            sub.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${sub.completionPercent.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                      children: sub.chapters.map((ch) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: subColor.withValues(alpha: 0.15)),
                          ),
                          child: ExpansionTile(
                            key: ValueKey(ch.id),
                            title: Text(
                              ch.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            subtitle: Text(
                              '${ch.completionPercent.toStringAsFixed(0)}% Done • ${ch.totalLoggedMinutes}m',
                              style: TextStyle(fontSize: 11, color: subColor),
                            ),
                            children: ch.topics.map((top) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 12, right: 8, bottom: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(LucideIcons.cornerDownRight, size: 14, color: subColor),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            top.name,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(LucideIcons.playCircle, size: 18, color: orangeAccent),
                                          onPressed: () => onPlayTimer(sub, ch, top, null),
                                        ),
                                      ],
                                    ),
                                    ...top.subtopics.map((st) {
                                      return Padding(
                                        padding: const EdgeInsets.only(left: 20, top: 4, bottom: 4),
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              value: st.done,
                                              activeColor: const Color(0xFF10B981),
                                              onChanged: (_) => controller.toggleSubtopicDone(st.id),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    st.name,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: st.done ? subColor : textColor,
                                                      decoration: st.done ? TextDecoration.lineThrough : null,
                                                    ),
                                                  ),
                                                  if (st.nextReviewAt != null)
                                                    Text(
                                                      'Next Rev: ${st.nextReviewAt}',
                                                      style: const TextStyle(fontSize: 10, color: blueAccent),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(LucideIcons.playCircle, size: 16, color: orangeAccent),
                                              onPressed: () => onPlayTimer(sub, ch, top, st),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
