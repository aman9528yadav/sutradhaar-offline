import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../models/study_models.dart';
import '../utils/study_seed_data.dart';

const String kStudyTrackerStorageKey = 'sutradhaar_study_tracker_v1.1';

class StudyTrackerController extends ChangeNotifier {
  List<ExamProfile> _exams = [];
  String _activeExamId = 'preset-jee-mains';
  List<StudyLogItem> _logs = [];
  List<StudyTaskItem> _tasks = [];
  List<MockTestItem> _mockTests = [];

  // Focus Timer State (Timestamp-based)
  String? _timerSubjectId;
  String? _timerChapterId;
  String? _timerTopicId;
  String? _timerSubtopicId;
  int _timerPresetMinutes = 25; // 25m default
  bool _isTimerCountUp = false;
  bool _isTimerRunning = false;
  DateTime? _timerStartedAt;
  int _timerAccumulatedMs = 0;
  Timer? _ticker;

  // Filters & Search
  String _selectedSubjectFilterId = 'all'; // 'all' or subjectId
  String _searchQuery = '';
  String _activeRevisionFilter = 'all'; // 'all', 'due', 'rev'
  String _selectedLogDate = ''; // YYYY-MM-DD
  bool _isLoaded = false;

  List<ExamProfile> get exams => _exams.where((e) => !e.isArchived).toList();
  String get activeExamId => _activeExamId;

  ExamProfile get activeExam {
    return _exams.firstWhere(
      (e) => e.id == _activeExamId,
      orElse: () => _exams.isNotEmpty
          ? _exams.first
          : StudySeedData.createDefaultPresets().first,
    );
  }

  List<StudyLogItem> get logs => List.unmodifiable(_logs);
  List<StudyTaskItem> get tasks => List.unmodifiable(_tasks);
  List<MockTestItem> get mockTests => List.unmodifiable(_mockTests);

  String get selectedSubjectFilterId => _selectedSubjectFilterId;
  String get searchQuery => _searchQuery;
  String get activeRevisionFilter => _activeRevisionFilter;
  String get selectedLogDate => _selectedLogDate;
  bool get isLoaded => _isLoaded;

  // Timer getters
  bool get isTimerRunning => _isTimerRunning;
  int get timerPresetMinutes => _timerPresetMinutes;
  bool get isTimerCountUp => _isTimerCountUp;
  String? get timerSubjectId => _timerSubjectId;
  String? get timerChapterId => _timerChapterId;
  String? get timerTopicId => _timerTopicId;
  String? get timerSubtopicId => _timerSubtopicId;

  int get timerElapsedSeconds {
    int extraMs = 0;
    if (_isTimerRunning && _timerStartedAt != null) {
      extraMs = DateTime.now().difference(_timerStartedAt!).inMilliseconds;
    }
    return ((_timerAccumulatedMs + extraMs) / 1000).floor();
  }

  int get timerRemainingSeconds {
    if (_isTimerCountUp) return timerElapsedSeconds;
    final totalSec = _timerPresetMinutes * 60;
    final rem = totalSec - timerElapsedSeconds;
    return rem < 0 ? 0 : rem;
  }

  StudyTrackerController() {
    final now = DateTime.now();
    _selectedLogDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final box = Hive.isBoxOpen('notes_box')
          ? Hive.box('notes_box')
          : await Hive.openBox('notes_box');

      final raw = box.get(kStudyTrackerStorageKey) as String?;
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>?;
        if (decoded != null) {
          _activeExamId = decoded['activeExamId'] as String? ?? 'preset-jee-mains';
          final rawExams = decoded['exams'] as List?;
          if (rawExams != null) {
            _exams = rawExams
                .whereType<Map<String, dynamic>>()
                .map(ExamProfile.fromJson)
                .toList();
          }
          final rawLogs = decoded['logs'] as List?;
          if (rawLogs != null) {
            _logs = rawLogs
                .whereType<Map<String, dynamic>>()
                .map(StudyLogItem.fromJson)
                .toList();
          }
          final rawTasks = decoded['tasks'] as List?;
          if (rawTasks != null) {
            _tasks = rawTasks
                .whereType<Map<String, dynamic>>()
                .map(StudyTaskItem.fromJson)
                .toList();
          }
          final rawMocks = decoded['mockTests'] as List?;
          if (rawMocks != null) {
            _mockTests = rawMocks
                .whereType<Map<String, dynamic>>()
                .map(MockTestItem.fromJson)
                .toList();
          }
        }
      }

      if (_exams.isEmpty) {
        _exams = StudySeedData.createDefaultPresets();
      }
    } catch (_) {
      _exams = StudySeedData.createDefaultPresets();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final box = Hive.isBoxOpen('notes_box')
          ? Hive.box('notes_box')
          : await Hive.openBox('notes_box');

      final payload = jsonEncode({
        'activeExamId': _activeExamId,
        'exams': _exams.map((e) => e.toJson()).toList(),
        'logs': _logs.map((l) => l.toJson()).toList(),
        'tasks': _tasks.map((t) => t.toJson()).toList(),
        'mockTests': _mockTests.map((m) => m.toJson()).toList(),
      });

      await box.put(kStudyTrackerStorageKey, payload);
    } catch (_) {}
  }

  void switchActiveExam(String examId) {
    if (_activeExamId == examId) return;
    _activeExamId = examId;
    _selectedSubjectFilterId = 'all';
    _persist();
    notifyListeners();
  }

  void setSelectedSubjectFilter(String subjectId) {
    _selectedSubjectFilterId = subjectId;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setRevisionFilter(String filter) {
    _activeRevisionFilter = filter;
    notifyListeners();
  }

  void setSelectedLogDate(String date) {
    _selectedLogDate = date;
    notifyListeners();
  }

  // --- REVISION & SYLLABUS ACTIONS ---
  void toggleSubtopicDone(String subtopicId) {
    final now = DateTime.now().toString().split(' ')[0];
    bool updated = false;

    _exams = _exams.map((ex) {
      if (ex.id != _activeExamId) return ex;
      return ex.copyWith(
        subjects: ex.subjects.map((sub) {
          return sub.copyWith(
            chapters: sub.chapters.map((ch) {
              return ch.copyWith(
                topics: ch.topics.map((top) {
                  return top.copyWith(
                    subtopics: top.subtopics.map((st) {
                      if (st.id == subtopicId) {
                        updated = true;
                        final nextDone = !st.done;
                        int nextStep = st.reviewStep;
                        String? nextReview;
                        if (nextDone) {
                          nextStep = (st.reviewStep + 1).clamp(1, 4);
                          final days = nextStep == 1 ? 1 : (nextStep == 2 ? 3 : (nextStep == 3 ? 7 : 21));
                          nextReview = DateTime.now().add(Duration(days: days)).toString().split(' ')[0];
                        }
                        return st.copyWith(
                          done: nextDone,
                          reviewStep: nextStep,
                          lastReviewedAt: now,
                          nextReviewAt: nextReview,
                          revisionState: nextStep == 4 ? RevisionState.mastered : st.revisionState,
                        );
                      }
                      return st;
                    }).toList(),
                  );
                }).toList(),
              );
            }).toList(),
          );
        }).toList(),
      );
    }).toList();

    if (updated) {
      _persist();
      notifyListeners();
    }
  }

  void setSubtopicRevisionState(String subtopicId, RevisionState state) {
    _exams = _exams.map((ex) {
      if (ex.id != _activeExamId) return ex;
      return ex.copyWith(
        subjects: ex.subjects.map((sub) {
          return sub.copyWith(
            chapters: sub.chapters.map((ch) {
              return ch.copyWith(
                topics: ch.topics.map((top) {
                  return top.copyWith(
                    subtopics: top.subtopics.map((st) {
                      if (st.id == subtopicId) {
                        return st.copyWith(revisionState: state);
                      }
                      return st;
                    }).toList(),
                  );
                }).toList(),
              );
            }).toList(),
          );
        }).toList(),
      );
    }).toList();

    _persist();
    notifyListeners();
  }

  // --- STUDY LOG ACTIONS ---
  void logStudyMinutes({
    required String subjectId,
    String? chapterId,
    String? topicId,
    String? subtopicId,
    required int minutes,
    String note = '',
    String source = 'manual',
  }) {
    if (minutes <= 0) return;

    final logItem = StudyLogItem(
      id: 'log-${DateTime.now().millisecondsSinceEpoch}',
      examId: _activeExamId,
      date: _selectedLogDate,
      minutes: minutes,
      subjectId: subjectId,
      chapterId: chapterId,
      topicId: topicId,
      subtopicId: subtopicId,
      note: note.trim(),
      source: source,
      createdAt: DateTime.now().toString(),
    );

    _logs = [logItem, ..._logs];

    // Increment logged minutes on subtopic if present
    if (subtopicId != null) {
      _exams = _exams.map((ex) {
        if (ex.id != _activeExamId) return ex;
        return ex.copyWith(
          subjects: ex.subjects.map((sub) {
            return sub.copyWith(
              chapters: sub.chapters.map((ch) {
                return ch.copyWith(
                  topics: ch.topics.map((top) {
                    return top.copyWith(
                      subtopics: top.subtopics.map((st) {
                        if (st.id == subtopicId) {
                          return st.copyWith(loggedMinutes: st.loggedMinutes + minutes);
                        }
                        return st;
                      }).toList(),
                    );
                  }).toList(),
                );
              }).toList(),
            );
          }).toList(),
        );
      }).toList();
    }

    // Emit event to global event bus
    SutradhaarEventBus.instance.emit(
      CalculatorResultDispatchedEvent(
        resultValue: '$minutes',
        expressionOrUnit: 'Study Log (${activeExam.name})',
        targetTool: 'study_tracker',
      ),
    );

    _persist();
    notifyListeners();
  }

  void deleteLog(String logId) {
    _logs = _logs.where((l) => l.id != logId).toList();
    _persist();
    notifyListeners();
  }

  // --- FOCUS TIMER ACTIONS ---
  void configureTimerTarget({
    String? subjectId,
    String? chapterId,
    String? topicId,
    String? subtopicId,
    int? presetMinutes,
    bool? isCountUp,
  }) {
    _timerSubjectId = subjectId ?? _timerSubjectId;
    _timerChapterId = chapterId ?? _timerChapterId;
    _timerTopicId = topicId ?? _timerTopicId;
    _timerSubtopicId = subtopicId ?? _timerSubtopicId;
    if (presetMinutes != null) _timerPresetMinutes = presetMinutes;
    if (isCountUp != null) _isTimerCountUp = isCountUp;
    notifyListeners();
  }

  void startTimer() {
    if (_isTimerRunning) return;
    _isTimerRunning = true;
    _timerStartedAt = DateTime.now();

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isTimerCountUp && timerRemainingSeconds <= 0) {
        pauseTimer();
        // Auto-log completed session
        if (_timerSubjectId != null) {
          logStudyMinutes(
            subjectId: _timerSubjectId!,
            chapterId: _timerChapterId,
            topicId: _timerTopicId,
            subtopicId: _timerSubtopicId,
            minutes: _timerPresetMinutes,
            note: 'Focus Timer Completed (${_timerPresetMinutes}m)',
            source: 'timer',
          );
        }
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void pauseTimer() {
    if (!_isTimerRunning) return;
    if (_timerStartedAt != null) {
      _timerAccumulatedMs += DateTime.now().difference(_timerStartedAt!).inMilliseconds;
    }
    _isTimerRunning = false;
    _timerStartedAt = null;
    _ticker?.cancel();
    notifyListeners();
  }

  void resetTimer() {
    pauseTimer();
    _timerAccumulatedMs = 0;
    notifyListeners();
  }

  // --- TASKS ACTIONS ---
  void addStudyTask(String title, String subjectId) {
    if (title.trim().isEmpty) return;
    final task = StudyTaskItem(
      id: 'task-${DateTime.now().millisecondsSinceEpoch}',
      examId: _activeExamId,
      title: title.trim(),
      subjectId: subjectId,
      date: _selectedLogDate,
    );
    _tasks = [task, ..._tasks];
    _persist();
    notifyListeners();
  }

  void toggleTaskDone(String taskId) {
    _tasks = _tasks.map((t) {
      if (t.id == taskId) {
        return t.copyWith(done: !t.done);
      }
      return t;
    }).toList();
    _persist();
    notifyListeners();
  }

  // --- MOCK TEST ACTIONS ---
  void addMockTest(MockTestItem mock) {
    _mockTests = [mock, ..._mockTests];
    _persist();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
