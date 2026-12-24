import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/study_models.dart';
import 'state/study_tracker_controller.dart';
import 'widgets/date_log_view.dart';
import 'widgets/focus_timer_view.dart';
import 'widgets/stats_and_mocks_view.dart';
import 'widgets/study_header_bar.dart';
import 'widgets/syllabus_tree_view.dart';

class StudyTrackerScreen extends StatefulWidget {
  final bool darkMode;

  const StudyTrackerScreen({
    super.key,
    this.darkMode = true,
  });

  @override
  State<StudyTrackerScreen> createState() => _StudyTrackerScreenState();
}

class _StudyTrackerScreenState extends State<StudyTrackerScreen>
    with SingleTickerProviderStateMixin {
  late final StudyTrackerController _controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _controller = StudyTrackerController();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onPlayTimerFromSyllabus(
    SubjectNode sub,
    ChapterNode ch,
    TopicNode top,
    SubtopicNode? st,
  ) {
    _controller.configureTimerTarget(
      subjectId: sub.id,
      chapterId: ch.id,
      topicId: top.id,
      subtopicId: st?.id,
    );
    _tabController.animateTo(3); // Switch to Focus Timer Tab
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0B0D12) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF141720) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const orangeAccent = Color(0xFFF97316);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (!_controller.isLoaded) {
          return Scaffold(
            backgroundColor: bgColor,
            body: const Center(child: CircularProgressIndicator(color: orangeAccent)),
          );
        }

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const Icon(LucideIcons.layers, color: orangeAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Multi-Exam Study Tracker',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: orangeAccent,
              labelColor: orangeAccent,
              unselectedLabelColor: subColor,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(icon: Icon(LucideIcons.layers, size: 16), text: 'Syllabus'),
                Tab(icon: Icon(LucideIcons.calendar, size: 16), text: 'Date Log'),
                Tab(icon: Icon(LucideIcons.listTodo, size: 16), text: 'Tasks'),
                Tab(icon: Icon(LucideIcons.clock, size: 16), text: 'Focus'),
                Tab(icon: Icon(LucideIcons.barChart3, size: 16), text: 'Stats & Mocks'),
              ],
            ),
          ),
          body: Column(
            children: [
              // Header Bar (Exam Switcher & Filters)
              StudyHeaderBar(
                controller: _controller,
                darkMode: isDark,
              ),

              // 5-Tab Navigation Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Syllabus Tree
                    SyllabusTreeView(
                      controller: _controller,
                      darkMode: isDark,
                      onPlayTimer: _onPlayTimerFromSyllabus,
                    ),

                    // Tab 2: Date Log
                    DateLogView(
                      controller: _controller,
                      darkMode: isDark,
                    ),

                    // Tab 3: Tasks Checklist
                    _buildTasksTab(isDark, cardBg, textColor, subColor, orangeAccent),

                    // Tab 4: Focus Timer
                    FocusTimerView(
                      controller: _controller,
                      darkMode: isDark,
                    ),

                    // Tab 5: Stats & Mock Tests
                    StatsAndMocksView(
                      controller: _controller,
                      darkMode: isDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTasksTab(bool isDark, Color cardBg, Color textColor, Color subColor, Color orangeAccent) {
    final tasks = _controller.tasks;
    final activeExam = _controller.activeExam;
    final taskTitleCtrl = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // Add Task Input Row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: taskTitleCtrl,
                  style: TextStyle(color: textColor, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Add daily practice task...',
                    hintStyle: TextStyle(color: subColor, fontSize: 12),
                    filled: true,
                    fillColor: cardBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  if (taskTitleCtrl.text.trim().isNotEmpty && activeExam.subjects.isNotEmpty) {
                    _controller.addStudyTask(
                      taskTitleCtrl.text.trim(),
                      activeExam.subjects.first.id,
                    );
                    taskTitleCtrl.clear();
                  }
                },
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: orangeAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Task List
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text('No practice tasks for today', style: TextStyle(color: subColor)),
                  )
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (ctx, idx) {
                      final t = tasks[idx];
                      return Card(
                        color: cardBg,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: subColor.withValues(alpha: 0.15)),
                        ),
                        child: CheckboxListTile(
                          value: t.done,
                          activeColor: const Color(0xFF10B981),
                          title: Text(
                            t.title,
                            style: TextStyle(
                              color: t.done ? subColor : textColor,
                              decoration: t.done ? TextDecoration.lineThrough : null,
                              fontSize: 13,
                            ),
                          ),
                          onChanged: (_) => _controller.toggleTaskDone(t.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
