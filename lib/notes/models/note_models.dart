import 'package:flutter/foundation.dart';

enum AppPalette {
  emerald('Emerald Green'),
  rose('Rose'),
  royalBlue('Royal Blue'),
  stealth('Stealth'),
  amber('Amber');

  final String label;
  const AppPalette(this.label);

  static AppPalette fromName(String? value) {
    return AppPalette.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppPalette.emerald,
    );
  }
}

enum NoteTint {
  defaultTint('Default'),
  emerald('Emerald'),
  amber('Amber'),
  sky('Sky'),
  rose('Rose'),
  slate('Slate');

  final String label;
  const NoteTint(this.label);

  static NoteTint fromName(String? value) {
    return NoteTint.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NoteTint.defaultTint,
    );
  }
}

@immutable
class ChecklistItem {
  final String id;
  final String text;
  final bool done;

  const ChecklistItem({
    required this.id,
    required this.text,
    required this.done,
  });

  ChecklistItem copyWith({
    String? id,
    String? text,
    bool? done,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'done': done,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      done: json['done'] == true,
    );
  }
}

@immutable
class NoteItem {
  final String id;
  final String title;
  final String body;
  final String tag;
  final NoteTint tint;
  final bool pinned;
  final bool locked;
  final bool archived;
  final bool trashed;
  final String dueLabel;
  final String updatedAt;
  final List<ChecklistItem> checklist;

  const NoteItem({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.tint,
    required this.pinned,
    required this.locked,
    required this.archived,
    required this.trashed,
    required this.dueLabel,
    required this.updatedAt,
    required this.checklist,
  });

  NoteItem copyWith({
    String? id,
    String? title,
    String? body,
    String? tag,
    NoteTint? tint,
    bool? pinned,
    bool? locked,
    bool? archived,
    bool? trashed,
    String? dueLabel,
    String? updatedAt,
    List<ChecklistItem>? checklist,
  }) {
    return NoteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      tag: tag ?? this.tag,
      tint: tint ?? this.tint,
      pinned: pinned ?? this.pinned,
      locked: locked ?? this.locked,
      archived: archived ?? this.archived,
      trashed: trashed ?? this.trashed,
      dueLabel: dueLabel ?? this.dueLabel,
      updatedAt: updatedAt ?? this.updatedAt,
      checklist: checklist ?? this.checklist,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'tag': tag,
        'tint': tint.name,
        'pinned': pinned,
        'locked': locked,
        'archived': archived,
        'trashed': trashed,
        'dueLabel': dueLabel,
        'updatedAt': updatedAt,
        'checklist': checklist.map((e) => e.toJson()).toList(),
      };

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    final rawChecklist = json['checklist'];
    final items = rawChecklist is List
        ? rawChecklist
            .whereType<Map>()
            .map((m) => ChecklistItem.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <ChecklistItem>[];
    return NoteItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      tag: json['tag']?.toString() ?? 'Personal',
      tint: NoteTint.fromName(json['tint']?.toString()),
      pinned: json['pinned'] == true,
      locked: json['locked'] == true,
      archived: json['archived'] == true,
      trashed: json['trashed'] == true,
      dueLabel: json['dueLabel']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? 'Just now',
      checklist: items,
    );
  }
}

@immutable
class QuickTemplate {
  final String id;
  final String name;
  final String desc;
  final String tag;
  final NoteTint tint;
  final String title;
  final String body;
  final List<ChecklistItem> checklist;

  const QuickTemplate({
    required this.id,
    required this.name,
    required this.desc,
    required this.tag,
    required this.tint,
    required this.title,
    required this.body,
    required this.checklist,
  });
}

@immutable
class NoteHistorySnapshot {
  final String title;
  final String body;
  final List<ChecklistItem> checklist;

  const NoteHistorySnapshot({
    required this.title,
    required this.body,
    required this.checklist,
  });
}

class SeedNotesData {
  static const List<String> filterChips = [
    'All',
    'Pinned',
    'Locked',
    'Checklists',
    'Study',
    'Work',
    'Personal',
    'Archive',
    'Trash',
  ];

  static const List<String> tags = ['Personal', 'Study', 'Work'];

  static List<NoteItem> initialNotes() => [
        const NoteItem(
          id: 'note-1',
          title: 'Monthly Groceries & Study Supplies',
          body:
              'Weekend run for hostel & study essentials:\n• Organic Milk & Curd Pack — ₹180\n• A4 Spiral Notebooks (Pack of 4) — ₹260\n• Reference Physics Question Bank — ₹599\n\nTotal estimate:\n180 + 260 + 599 =',
          tag: 'Personal',
          tint: NoteTint.emerald,
          pinned: true,
          locked: false,
          archived: false,
          trashed: false,
          dueLabel: 'Due Tomorrow',
          updatedAt: 'Nov 27, 2026',
          checklist: [
            ChecklistItem(
              id: 'c1',
              text: 'Pick up A4 spiral notebooks',
              done: true,
            ),
            ChecklistItem(
              id: 'c2',
              text: 'Buy dairy & fresh fruit',
              done: true,
            ),
            ChecklistItem(
              id: 'c3',
              text: 'Log bill in Spending Pulse',
              done: false,
            ),
          ],
        ),
        const NoteItem(
          id: 'note-2',
          title: 'JEE Physics Quick Formulas',
          body:
              '# Kinematics & Optics Essentials\n• Escape Velocity: v_e = √(2gR) ≈ 11.2 km/s\n• Mirror Formula: 1/f = 1/v + 1/u\n• Distance conversion check:\n12 km in miles =\n\nCross-reference with [[Monthly Groceries & Study Supplies]] for book list.',
          tag: 'Study',
          tint: NoteTint.sky,
          pinned: true,
          locked: false,
          archived: false,
          trashed: false,
          dueLabel: 'Exam in 6d',
          updatedAt: 'Nov 26, 2026',
          checklist: [
            ChecklistItem(
              id: 'c4',
              text: 'Revise Rotational Dynamics torque equations',
              done: true,
            ),
            ChecklistItem(
              id: 'c5',
              text: 'Solve 20 Ray Optics numericals',
              done: false,
            ),
          ],
        ),
        const NoteItem(
          id: 'note-3',
          title: 'Private Recovery Codes & Bank IFSC Vault',
          body:
              'Primary Savings Account IFSC: HDFC0001482\nBranch: Gomti Nagar, Lucknow\n2FA Master Recovery Phrase:\nriver-maple-orbit-prism-delta-quartz\nHardware Security Key Backup: 8842-9910',
          tag: 'Work',
          tint: NoteTint.amber,
          pinned: false,
          locked: true,
          archived: false,
          trashed: false,
          dueLabel: '',
          updatedAt: 'Nov 25, 2026',
          checklist: [
            ChecklistItem(
              id: 'c6',
              text: 'Verify offline recovery backup',
              done: true,
            ),
          ],
        ),
        const NoteItem(
          id: 'note-4',
          title: 'Personal Bank PINs & Emergency Contacts',
          body:
              'Primary Debit Card PIN: 4920\nLocker Key Combination: 18 - 42 - 09\nEmergency Family Contact: +91 98390 11224\nMedical Policy Number: STAR-HLTH-774129',
          tag: 'Personal',
          tint: NoteTint.rose,
          pinned: false,
          locked: true,
          archived: false,
          trashed: false,
          dueLabel: '',
          updatedAt: 'Nov 24, 2026',
          checklist: [],
        ),
      ];

  static const List<QuickTemplate> quickTemplates = [
    QuickTemplate(
      id: 'tpl-study',
      name: 'Study Formula Sheet',
      desc: 'Equations, unit conversions & revision tasks',
      tag: 'Study',
      tint: NoteTint.sky,
      title: 'Formula & Concept Sheet',
      body:
          '# Core Principle\nWrite the governing law or theorem clearly.\n\n• Formula 1:\n• Unit check: 25 km in miles =\n\nLinked: [[JEE Physics Quick Formulas]]',
      checklist: [
        ChecklistItem(
          id: 't1',
          text: 'Derive formula from first principles',
          done: false,
        ),
        ChecklistItem(
          id: 't2',
          text: 'Practice 5 numerical problems',
          done: false,
        ),
      ],
    ),
    QuickTemplate(
      id: 'tpl-expense',
      name: 'Expense & Budget Split',
      desc: 'Itemized ₹ list ready for Spending Pulse',
      tag: 'Personal',
      tint: NoteTint.emerald,
      title: 'Expense & Budget Breakdown',
      body:
          'Itemized expenses:\n• Groceries & Essentials — ₹450\n• Transport & Metro Pass — ₹220\n• Study Printouts — ₹130\n\nSum:\n450 + 220 + 130 =',
      checklist: [
        ChecklistItem(
          id: 't3',
          text: 'Verify UPI receipt',
          done: false,
        ),
        ChecklistItem(
          id: 't4',
          text: 'Sync total to Spending Pulse',
          done: false,
        ),
      ],
    ),
    QuickTemplate(
      id: 'tpl-sprint',
      name: 'Sprint Checklist',
      desc: 'Deliverables, blockers & action items',
      tag: 'Work',
      tint: NoteTint.amber,
      title: 'Weekly Sprint Deliverables',
      body:
          '# Sprint Goals\nFocus on shipping core tasks with zero regressions.\n\n• Key milestone notes:',
      checklist: [
        ChecklistItem(
          id: 't5',
          text: 'Finalize UI layout & QA checks',
          done: false,
        ),
        ChecklistItem(
          id: 't6',
          text: 'Review edge cases & push build',
          done: false,
        ),
      ],
    ),
  ];
}
