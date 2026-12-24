import 'package:flutter/foundation.dart';

enum ExamCategory { engineering, medical, ssc, state, custom }

enum RevisionState { fresh, needsRevision, formulaOnly, mastered }

extension RevisionStateX on RevisionState {
  String get label {
    switch (this) {
      case RevisionState.fresh:
        return 'Fresh';
      case RevisionState.needsRevision:
        return 'Needs Rev';
      case RevisionState.formulaOnly:
        return 'Formula';
      case RevisionState.mastered:
        return 'Mastered';
    }
  }
}

enum MistakeTag { conceptGap, calculationMistake, formulaForgot, timePressure, none }

extension MistakeTagX on MistakeTag {
  String get label {
    switch (this) {
      case MistakeTag.conceptGap:
        return 'Concept Gap';
      case MistakeTag.calculationMistake:
        return 'Calculation Mistake';
      case MistakeTag.formulaForgot:
        return 'Formula Forgot';
      case MistakeTag.timePressure:
        return 'Time Pressure';
      case MistakeTag.none:
        return 'None';
    }
  }
}

class SubtopicNode {
  final String id;
  final String topicId;
  final String name;
  final int order;
  final bool done;
  final RevisionState revisionState;
  final int reviewStep; // 0, 1 (+1d), 2 (+3d), 3 (+7d), 4 (+21d)
  final String? lastReviewedAt;
  final String? nextReviewAt;
  final int loggedMinutes;

  const SubtopicNode({
    required this.id,
    required this.topicId,
    required this.name,
    this.order = 0,
    this.done = false,
    this.revisionState = RevisionState.fresh,
    this.reviewStep = 0,
    this.lastReviewedAt,
    this.nextReviewAt,
    this.loggedMinutes = 0,
  });

  SubtopicNode copyWith({
    String? id,
    String? topicId,
    String? name,
    int? order,
    bool? done,
    RevisionState? revisionState,
    int? reviewStep,
    String? lastReviewedAt,
    String? nextReviewAt,
    int? loggedMinutes,
  }) {
    return SubtopicNode(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      name: name ?? this.name,
      order: order ?? this.order,
      done: done ?? this.done,
      revisionState: revisionState ?? this.revisionState,
      reviewStep: reviewStep ?? this.reviewStep,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      loggedMinutes: loggedMinutes ?? this.loggedMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'topicId': topicId,
        'name': name,
        'order': order,
        'done': done,
        'revisionState': revisionState.name,
        'reviewStep': reviewStep,
        'lastReviewedAt': lastReviewedAt,
        'nextReviewAt': nextReviewAt,
        'loggedMinutes': loggedMinutes,
      };

  factory SubtopicNode.fromJson(Map<String, dynamic> json) => SubtopicNode(
        id: json['id'] as String? ?? '',
        topicId: json['topicId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        done: json['done'] == true,
        revisionState: RevisionState.values.firstWhere(
          (e) => e.name == json['revisionState'],
          orElse: () => RevisionState.fresh,
        ),
        reviewStep: (json['reviewStep'] as num?)?.toInt() ?? 0,
        lastReviewedAt: json['lastReviewedAt'] as String?,
        nextReviewAt: json['nextReviewAt'] as String?,
        loggedMinutes: (json['loggedMinutes'] as num?)?.toInt() ?? 0,
      );
}

class TopicNode {
  final String id;
  final String chapterId;
  final String name;
  final int order;
  final bool done; // for leaf topics
  final List<SubtopicNode> subtopics;

  const TopicNode({
    required this.id,
    required this.chapterId,
    required this.name,
    this.order = 0,
    this.done = false,
    this.subtopics = const [],
  });

  bool get isLeaf => subtopics.isEmpty;

  double get completionPercent {
    if (subtopics.isEmpty) return done ? 100.0 : 0.0;
    final doneCount = subtopics.where((s) => s.done).length;
    return (doneCount / subtopics.length) * 100.0;
  }

  int get totalLoggedMinutes {
    int sum = 0;
    for (final s in subtopics) {
      sum += s.loggedMinutes;
    }
    return sum;
  }

  TopicNode copyWith({
    String? id,
    String? chapterId,
    String? name,
    int? order,
    bool? done,
    List<SubtopicNode>? subtopics,
  }) {
    return TopicNode(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      name: name ?? this.name,
      order: order ?? this.order,
      done: done ?? this.done,
      subtopics: subtopics ?? this.subtopics,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapterId': chapterId,
        'name': name,
        'order': order,
        'done': done,
        'subtopics': subtopics.map((s) => s.toJson()).toList(),
      };

  factory TopicNode.fromJson(Map<String, dynamic> json) => TopicNode(
        id: json['id'] as String? ?? '',
        chapterId: json['chapterId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        done: json['done'] == true,
        subtopics: (json['subtopics'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(SubtopicNode.fromJson)
                .toList() ??
            const [],
      );
}

class ChapterNode {
  final String id;
  final String subjectId;
  final String name;
  final int order;
  final List<TopicNode> topics;

  const ChapterNode({
    required this.id,
    required this.subjectId,
    required this.name,
    this.order = 0,
    this.topics = const [],
  });

  double get completionPercent {
    if (topics.isEmpty) return 0.0;
    int totalItems = 0;
    int doneItems = 0;
    for (final t in topics) {
      if (t.isLeaf) {
        totalItems += 1;
        if (t.done) doneItems += 1;
      } else {
        totalItems += t.subtopics.length;
        doneItems += t.subtopics.where((s) => s.done).length;
      }
    }
    if (totalItems <= 0) return 0.0;
    return (doneItems / totalItems) * 100.0;
  }

  int get totalLoggedMinutes {
    int sum = 0;
    for (final t in topics) {
      sum += t.totalLoggedMinutes;
    }
    return sum;
  }

  ChapterNode copyWith({
    String? id,
    String? subjectId,
    String? name,
    int? order,
    List<TopicNode>? topics,
  }) {
    return ChapterNode(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      name: name ?? this.name,
      order: order ?? this.order,
      topics: topics ?? this.topics,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'name': name,
        'order': order,
        'topics': topics.map((t) => t.toJson()).toList(),
      };

  factory ChapterNode.fromJson(Map<String, dynamic> json) => ChapterNode(
        id: json['id'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        topics: (json['topics'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(TopicNode.fromJson)
                .toList() ??
            const [],
      );
}

class SubjectNode {
  final String id;
  final String examId;
  final String name;
  final int order;
  final List<ChapterNode> chapters;

  const SubjectNode({
    required this.id,
    required this.examId,
    required this.name,
    this.order = 0,
    this.chapters = const [],
  });

  double get completionPercent {
    if (chapters.isEmpty) return 0.0;
    int totalItems = 0;
    int doneItems = 0;
    for (final c in chapters) {
      for (final t in c.topics) {
        if (t.isLeaf) {
          totalItems += 1;
          if (t.done) doneItems += 1;
        } else {
          totalItems += t.subtopics.length;
          doneItems += t.subtopics.where((s) => s.done).length;
        }
      }
    }
    if (totalItems <= 0) return 0.0;
    return (doneItems / totalItems) * 100.0;
  }

  int get totalLoggedMinutes {
    int sum = 0;
    for (final c in chapters) {
      sum += c.totalLoggedMinutes;
    }
    return sum;
  }

  SubjectNode copyWith({
    String? id,
    String? examId,
    String? name,
    int? order,
    List<ChapterNode>? chapters,
  }) {
    return SubjectNode(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      name: name ?? this.name,
      order: order ?? this.order,
      chapters: chapters ?? this.chapters,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'name': name,
        'order': order,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };

  factory SubjectNode.fromJson(Map<String, dynamic> json) => SubjectNode(
        id: json['id'] as String? ?? '',
        examId: json['examId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        chapters: (json['chapters'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(ChapterNode.fromJson)
                .toList() ??
            const [],
      );
}

class ExamProfile {
  final String id;
  final String name;
  final ExamCategory category;
  final String presetKey;
  final int presetVersion;
  final String examDate; // YYYY-MM-DD
  final int maxScore;
  final int targetScore;
  final int dailyGoalMinutes;
  final bool isArchived;
  final List<SubjectNode> subjects;

  const ExamProfile({
    required this.id,
    required this.name,
    this.category = ExamCategory.engineering,
    this.presetKey = 'custom',
    this.presetVersion = 1,
    required this.examDate,
    required this.maxScore,
    this.targetScore = 0,
    this.dailyGoalMinutes = 360, // 6.0 hours default
    this.isArchived = false,
    this.subjects = const [],
  });

  int get daysRemaining {
    try {
      final target = DateTime.parse(examDate);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return target.difference(today).inDays;
    } catch (_) {
      return 0;
    }
  }

  double get overallCompletionPercent {
    if (subjects.isEmpty) return 0.0;
    int totalItems = 0;
    int doneItems = 0;
    for (final s in subjects) {
      for (final c in s.chapters) {
        for (final t in c.topics) {
          if (t.isLeaf) {
            totalItems += 1;
            if (t.done) doneItems += 1;
          } else {
            totalItems += t.subtopics.length;
            doneItems += t.subtopics.where((st) => st.done).length;
          }
        }
      }
    }
    if (totalItems <= 0) return 0.0;
    return (doneItems / totalItems) * 100.0;
  }

  int get totalLoggedMinutes {
    int sum = 0;
    for (final s in subjects) {
      sum += s.totalLoggedMinutes;
    }
    return sum;
  }

  ExamProfile copyWith({
    String? id,
    String? name,
    ExamCategory? category,
    String? presetKey,
    int? presetVersion,
    String? examDate,
    int? maxScore,
    int? targetScore,
    int? dailyGoalMinutes,
    bool? isArchived,
    List<SubjectNode>? subjects,
  }) {
    return ExamProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      presetKey: presetKey ?? this.presetKey,
      presetVersion: presetVersion ?? this.presetVersion,
      examDate: examDate ?? this.examDate,
      maxScore: maxScore ?? this.maxScore,
      targetScore: targetScore ?? this.targetScore,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      isArchived: isArchived ?? this.isArchived,
      subjects: subjects ?? this.subjects,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'presetKey': presetKey,
        'presetVersion': presetVersion,
        'examDate': examDate,
        'maxScore': maxScore,
        'targetScore': targetScore,
        'dailyGoalMinutes': dailyGoalMinutes,
        'isArchived': isArchived,
        'subjects': subjects.map((s) => s.toJson()).toList(),
      };

  factory ExamProfile.fromJson(Map<String, dynamic> json) => ExamProfile(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        category: ExamCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => ExamCategory.engineering,
        ),
        presetKey: json['presetKey'] as String? ?? 'custom',
        presetVersion: (json['presetVersion'] as num?)?.toInt() ?? 1,
        examDate: json['examDate'] as String? ?? '2025-05-15',
        maxScore: (json['maxScore'] as num?)?.toInt() ?? 300,
        targetScore: (json['targetScore'] as num?)?.toInt() ?? 0,
        dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 360,
        isArchived: json['isArchived'] == true,
        subjects: (json['subjects'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(SubjectNode.fromJson)
                .toList() ??
            const [],
      );
}

class StudyLogItem {
  final String id;
  final String examId;
  final String date; // YYYY-MM-DD
  final int minutes;
  final String subjectId;
  final String? chapterId;
  final String? topicId;
  final String? subtopicId;
  final String note;
  final String source; // 'manual' or 'timer'
  final String createdAt;

  const StudyLogItem({
    required this.id,
    required this.examId,
    required this.date,
    required this.minutes,
    required this.subjectId,
    this.chapterId,
    this.topicId,
    this.subtopicId,
    this.note = '',
    this.source = 'manual',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'date': date,
        'minutes': minutes,
        'subjectId': subjectId,
        'chapterId': chapterId,
        'topicId': topicId,
        'subtopicId': subtopicId,
        'note': note,
        'source': source,
        'createdAt': createdAt,
      };

  factory StudyLogItem.fromJson(Map<String, dynamic> json) => StudyLogItem(
        id: json['id'] as String? ?? '',
        examId: json['examId'] as String? ?? '',
        date: json['date'] as String? ?? '2025-01-01',
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
        subjectId: json['subjectId'] as String? ?? '',
        chapterId: json['chapterId'] as String?,
        topicId: json['topicId'] as String?,
        subtopicId: json['subtopicId'] as String?,
        note: json['note'] as String? ?? '',
        source: json['source'] as String? ?? 'manual',
        createdAt: json['createdAt'] as String? ?? '',
      );
}

class StudyTaskItem {
  final String id;
  final String examId;
  final String title;
  final String subjectId;
  final String date; // YYYY-MM-DD
  final bool done;

  const StudyTaskItem({
    required this.id,
    required this.examId,
    required this.title,
    required this.subjectId,
    required this.date,
    this.done = false,
  });

  StudyTaskItem copyWith({
    String? id,
    String? examId,
    String? title,
    String? subjectId,
    String? date,
    bool? done,
  }) {
    return StudyTaskItem(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      title: title ?? this.title,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'title': title,
        'subjectId': subjectId,
        'date': date,
        'done': done,
      };

  factory StudyTaskItem.fromJson(Map<String, dynamic> json) => StudyTaskItem(
        id: json['id'] as String? ?? '',
        examId: json['examId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        date: json['date'] as String? ?? '2025-01-01',
        done: json['done'] == true,
      );
}

class MockTestItem {
  final String id;
  final String examId;
  final String type; // 'Full Test', 'Part Test', 'PYQ Set'
  final String title;
  final String date; // YYYY-MM-DD
  final int totalObtained;
  final int maxMarks;
  final double? accuracy;
  final MistakeTag mistakeTag;
  final Map<String, int> subjectMarks;

  const MockTestItem({
    required this.id,
    required this.examId,
    required this.type,
    required this.title,
    required this.date,
    required this.totalObtained,
    required this.maxMarks,
    this.accuracy,
    this.mistakeTag = MistakeTag.none,
    this.subjectMarks = const {},
  });

  double get scorePercentage {
    if (maxMarks <= 0) return 0.0;
    return (totalObtained / maxMarks) * 100.0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'type': type,
        'title': title,
        'date': date,
        'totalObtained': totalObtained,
        'maxMarks': maxMarks,
        'accuracy': accuracy,
        'mistakeTag': mistakeTag.name,
        'subjectMarks': subjectMarks,
      };

  factory MockTestItem.fromJson(Map<String, dynamic> json) => MockTestItem(
        id: json['id'] as String? ?? '',
        examId: json['examId'] as String? ?? '',
        type: json['type'] as String? ?? 'Full Test',
        title: json['title'] as String? ?? 'Mock Test',
        date: json['date'] as String? ?? '2025-01-01',
        totalObtained: (json['totalObtained'] as num?)?.toInt() ?? 0,
        maxMarks: (json['maxMarks'] as num?)?.toInt() ?? 300,
        accuracy: (json['accuracy'] as num?)?.toDouble(),
        mistakeTag: MistakeTag.values.firstWhere(
          (e) => e.name == json['mistakeTag'],
          orElse: () => MistakeTag.none,
        ),
        subjectMarks: (json['subjectMarks'] as Map?)
                ?.map((k, v) => MapEntry(k.toString(), (v as num).toInt())) ??
            const {},
      );
}
