import 'package:flutter/material.dart';

enum SutradhaarThemeId {
  emeraldLight,
  sageMist,
  royalDark,
}

class SutradhaarPaletteTokens {
  final SutradhaarThemeId id;
  final String badgeLabel;
  final Color outer;
  final Color canvas;
  final Color card;
  final Color tonal;
  final Color text;
  final Color textSub;
  final Color textMuted;
  final Color headerBg;
  final Color badgeBg;
  final Color badgeText;
  final Color badgeBorder;
  final List<Color> heroGradient;
  final Color panchangBgStart;
  final Color panchangBgEnd;
  final Color panchangBorder;
  final Color panchangText;
  final Color navBg;
  final Brightness brightness;

  const SutradhaarPaletteTokens({
    required this.id,
    required this.badgeLabel,
    required this.outer,
    required this.canvas,
    required this.card,
    required this.tonal,
    required this.text,
    required this.textSub,
    required this.textMuted,
    required this.headerBg,
    required this.badgeBg,
    required this.badgeText,
    required this.badgeBorder,
    required this.heroGradient,
    required this.panchangBgStart,
    required this.panchangBgEnd,
    required this.panchangBorder,
    required this.panchangText,
    required this.navBg,
    required this.brightness,
  });

  static const Map<SutradhaarThemeId, SutradhaarPaletteTokens> all = {
    SutradhaarThemeId.emeraldLight: SutradhaarPaletteTokens(
      id: SutradhaarThemeId.emeraldLight,
      badgeLabel: 'Emerald Light',
      outer: Color(0xFFDCE8E2),
      canvas: Color(0xFFF4F8F6),
      card: Color(0xFFFFFFFF),
      tonal: Color(0xFFEBF4F0),
      text: Color(0xFF0F241D),
      textSub: Color(0xFF426358),
      textMuted: Color(0xFF6B8B80),
      headerBg: Color(0xE6F4F8F6),
      badgeBg: Color(0xFFECFDF5),
      badgeText: Color(0xFF047857),
      badgeBorder: Color(0xFFA7F3D0),
      heroGradient: [Color(0xFF064E3B), Color(0xFF054332), Color(0xFF022C22)],
      panchangBgStart: Color(0xFFFFFBEB),
      panchangBgEnd: Color(0xFFFEF3C7),
      panchangBorder: Color(0xFFFDE68A),
      panchangText: Color(0xFF78350F),
      navBg: Color(0xE6FFFFFF),
      brightness: Brightness.light,
    ),
    SutradhaarThemeId.sageMist: SutradhaarPaletteTokens(
      id: SutradhaarThemeId.sageMist,
      badgeLabel: 'Sage Mist',
      outer: Color(0xFFCEE0D7),
      canvas: Color(0xFFECF5F0),
      card: Color(0xFFF9FCFA),
      tonal: Color(0xFFDFEFE6),
      text: Color(0xFF0C241C),
      textSub: Color(0xFF355A4E),
      textMuted: Color(0xFF5C8074),
      headerBg: Color(0xE6ECF5F0),
      badgeBg: Color(0xFFD1FAE5),
      badgeText: Color(0xFF065F46),
      badgeBorder: Color(0xFF6EE7B7),
      heroGradient: [Color(0xFF047857), Color(0xFF065F46), Color(0xFF064E3B)],
      panchangBgStart: Color(0xFFFEF9E7),
      panchangBgEnd: Color(0xFFFDEBD0),
      panchangBorder: Color(0xFFF9E79F),
      panchangText: Color(0xFF7E5109),
      navBg: Color(0xE6F9FCFA),
      brightness: Brightness.light,
    ),
    SutradhaarThemeId.royalDark: SutradhaarPaletteTokens(
      id: SutradhaarThemeId.royalDark,
      badgeLabel: 'Royal Emerald Dark',
      outer: Color(0xFF030A08),
      canvas: Color(0xFF071511),
      card: Color(0xFF0E241E),
      tonal: Color(0xFF132E27),
      text: Color(0xFFECFDF5),
      textSub: Color(0xFFA7F3D0),
      textMuted: Color(0xA66EE7B7),
      headerBg: Color(0xE6071511),
      badgeBg: Color(0xBF064E3B),
      badgeText: Color(0xFF6EE7B7),
      badgeBorder: Color(0x80059669),
      heroGradient: [Color(0xFF065F46), Color(0xFF064E3B), Color(0xFF022C22)],
      panchangBgStart: Color(0xFF291D08),
      panchangBgEnd: Color(0xFF1F1606),
      panchangBorder: Color(0xFF523A12),
      panchangText: Color(0xFFFDE68A),
      navBg: Color(0xE60B1E19),
      brightness: Brightness.dark,
    ),
  };

  static SutradhaarPaletteTokens of(SutradhaarThemeId id) {
    return all[id] ?? all[SutradhaarThemeId.emeraldLight]!;
  }
}

class UtilitySlotItem {
  final String id;
  final String label;
  final String cat;
  final bool pinned;
  final Color tintBg;
  final Color tintFg;

  const UtilitySlotItem({
    required this.id,
    required this.label,
    required this.cat,
    required this.pinned,
    required this.tintBg,
    required this.tintFg,
  });

  UtilitySlotItem copyWith({
    String? id,
    String? label,
    String? cat,
    bool? pinned,
    Color? tintBg,
    Color? tintFg,
  }) {
    return UtilitySlotItem(
      id: id ?? this.id,
      label: label ?? this.label,
      cat: cat ?? this.cat,
      pinned: pinned ?? this.pinned,
      tintBg: tintBg ?? this.tintBg,
      tintFg: tintFg ?? this.tintFg,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'cat': cat,
        'pinned': pinned,
        'tintBg': tintBg.value,
        'tintFg': tintFg.value,
      };

  factory UtilitySlotItem.fromJson(Map<String, dynamic> json) {
    return UtilitySlotItem(
      id: json['id']?.toString() ?? 'calc',
      label: json['label']?.toString() ?? 'Tool',
      cat: json['cat']?.toString() ?? 'Utility',
      pinned: json['pinned'] == true,
      tintBg: Color((json['tintBg'] as int?) ?? 0x2610B981),
      tintFg: Color((json['tintFg'] as int?) ?? 0xFF047857),
    );
  }
}

class MandiRateEntry {
  final String variety;
  final String rate;
  final int numRate;
  final String unit;
  final String delta;

  const MandiRateEntry({
    required this.variety,
    required this.rate,
    required this.numRate,
    required this.unit,
    required this.delta,
  });

  bool get isGainer => delta.startsWith('+');
}

class HistoryLogEntry {
  final String id;
  final String tag;
  final String label;
  final String time;

  const HistoryLogEntry({
    required this.id,
    required this.tag,
    required this.label,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tag': tag,
        'label': label,
        'time': time,
      };

  factory HistoryLogEntry.fromJson(Map<String, dynamic> json) {
    return HistoryLogEntry(
      id: json['id']?.toString() ?? 'h',
      tag: json['tag']?.toString() ?? 'Log',
      label: json['label']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
    );
  }
}

class ScratchNoteEntry {
  final String id;
  final String text;

  const ScratchNoteEntry({
    required this.id,
    required this.text,
  });

  Map<String, dynamic> toJson() => {'id': id, 'text': text};

  factory ScratchNoteEntry.fromJson(Map<String, dynamic> json) {
    return ScratchNoteEntry(
      id: json['id']?.toString() ?? 'n',
      text: json['text']?.toString() ?? '',
    );
  }
}

class PriorityTaskItem {
  final String id;
  final String title;
  final bool done;

  const PriorityTaskItem({
    required this.id,
    required this.title,
    required this.done,
  });

  PriorityTaskItem copyWith({String? id, String? title, bool? done}) {
    return PriorityTaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory PriorityTaskItem.fromJson(Map<String, dynamic> json) {
    return PriorityTaskItem(
      id: json['id']?.toString() ?? 't',
      title: json['title']?.toString() ?? '',
      done: json['done'] == true,
    );
  }
}

class KhaataLedgerEntry {
  final String id;
  final String person;
  final double amount;
  final String type;
  final String note;

  const KhaataLedgerEntry({
    required this.id,
    required this.person,
    required this.amount,
    required this.type,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'person': person,
        'amount': amount,
        'type': type,
        'note': note,
      };

  factory KhaataLedgerEntry.fromJson(Map<String, dynamic> json) {
    return KhaataLedgerEntry(
      id: json['id']?.toString() ?? 'k',
      person: json['person']?.toString() ?? '',
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      type: json['type']?.toString() ?? 'receive',
      note: json['note']?.toString() ?? '',
    );
  }
}

class ExpenseEntry {
  final String id;
  final String title;
  final double amount;
  final String mode;
  final String category;
  final String time;

  const ExpenseEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.mode,
    required this.category,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'mode': mode,
        'category': category,
        'time': time,
      };

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: json['id']?.toString() ?? 'e',
      title: json['title']?.toString() ?? 'Expense',
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      mode: json['mode']?.toString() ?? 'UPI',
      category: json['category']?.toString() ?? 'Food',
      time: json['time']?.toString() ?? '',
    );
  }
}

class WarrantyItem {
  final String id;
  final String item;
  final int daysLeft;

  const WarrantyItem({
    required this.id,
    required this.item,
    required this.daysLeft,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'item': item,
        'daysLeft': daysLeft,
      };

  factory WarrantyItem.fromJson(Map<String, dynamic> json) {
    return WarrantyItem(
      id: json['id']?.toString() ?? 'w',
      item: json['item']?.toString() ?? '',
      daysLeft: (json['daysLeft'] as int?) ?? 0,
    );
  }
}

class HabitTrackerItem {
  final String id;
  final String title;
  final int current;
  final int target;
  final int step;
  final String stepLabel;
  final String color;

  const HabitTrackerItem({
    required this.id,
    required this.title,
    required this.current,
    required this.target,
    required this.step,
    required this.stepLabel,
    required this.color,
  });

  HabitTrackerItem copyWith({
    String? id,
    String? title,
    int? current,
    int? target,
    int? step,
    String? stepLabel,
    String? color,
  }) {
    return HabitTrackerItem(
      id: id ?? this.id,
      title: title ?? this.title,
      current: current ?? this.current,
      target: target ?? this.target,
      step: step ?? this.step,
      stepLabel: stepLabel ?? this.stepLabel,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'current': current,
        'target': target,
        'step': step,
        'stepLabel': stepLabel,
        'color': color,
      };

  factory HabitTrackerItem.fromJson(Map<String, dynamic> json) {
    return HabitTrackerItem(
      id: json['id']?.toString() ?? 'hab',
      title: json['title']?.toString() ?? 'Habit',
      current: (json['current'] as int?) ?? 0,
      target: (json['target'] as int?) ?? 1,
      step: (json['step'] as int?) ?? 1,
      stepLabel: json['stepLabel']?.toString() ?? '+1',
      color: json['color']?.toString() ?? 'emerald',
    );
  }
}

class ScheduledDayEvent {
  final String id;
  final String time;
  final String title;

  const ScheduledDayEvent({
    required this.id,
    required this.time,
    required this.title,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'title': title,
      };

  factory ScheduledDayEvent.fromJson(Map<String, dynamic> json) {
    return ScheduledDayEvent(
      id: json['id']?.toString() ?? 'ev',
      time: json['time']?.toString() ?? '06:00 PM',
      title: json['title']?.toString() ?? '',
    );
  }
}

class PanchangInfo {
  final String masa;
  final String paksha;
  final String pakshaHi;
  final String tithi;
  final String tithiHi;
  final String nakshatra;
  final String rahuKaal;

  const PanchangInfo({
    required this.masa,
    required this.paksha,
    required this.pakshaHi,
    required this.tithi,
    required this.tithiHi,
    required this.nakshatra,
    required this.rahuKaal,
  });
}

class ToastNotice {
  final String message;
  final VoidCallback? onUndo;

  const ToastNotice({
    required this.message,
    this.onUndo,
  });
}
