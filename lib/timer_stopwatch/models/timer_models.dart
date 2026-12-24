import 'dart:convert';

enum AppMode { timer, stopwatch }

enum TimerStyle { single, sequence }

enum ChimeTone { bell, digital, marimba }

enum LapViewMode { both, lap, split }

class TimerStage {
  final String id;
  final String name;
  final int durationSec;

  const TimerStage({
    required this.id,
    required this.name,
    required this.durationSec,
  });

  TimerStage copyWith({String? id, String? name, int? durationSec}) {
    return TimerStage(
      id: id ?? this.id,
      name: name ?? this.name,
      durationSec: durationSec ?? this.durationSec,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationSec': durationSec,
      };

  factory TimerStage.fromJson(Map<String, dynamic> json) {
    return TimerStage(
      id: json['id'] as String? ?? 's_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Phase',
      durationSec: (json['durationSec'] as num?)?.toInt() ?? 60,
    );
  }
}

class SavedTimerItem {
  final String id;
  final String label;
  final int durationSec;

  const SavedTimerItem({
    required this.id,
    required this.label,
    required this.durationSec,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'durationSec': durationSec,
      };

  factory SavedTimerItem.fromJson(Map<String, dynamic> json) {
    return SavedTimerItem(
      id: json['id'] as String? ?? 't_${DateTime.now().millisecondsSinceEpoch}',
      label: json['label'] as String? ?? 'Custom Timer',
      durationSec: (json['durationSec'] as num?)?.toInt() ?? 60,
    );
  }
}

class StopwatchLap {
  final String id;
  final int num;
  final int lapMs;
  final int splitMs;
  final int deltaMs;
  final String note;

  const StopwatchLap({
    required this.id,
    required this.num,
    required this.lapMs,
    required this.splitMs,
    required this.deltaMs,
    this.note = '',
  });

  StopwatchLap copyWith({
    String? id,
    int? num,
    int? lapMs,
    int? splitMs,
    int? deltaMs,
    String? note,
  }) {
    return StopwatchLap(
      id: id ?? this.id,
      num: num ?? this.num,
      lapMs: lapMs ?? this.lapMs,
      splitMs: splitMs ?? this.splitMs,
      deltaMs: deltaMs ?? this.deltaMs,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'num': num,
        'lapMs': lapMs,
        'splitMs': splitMs,
        'deltaMs': deltaMs,
        'note': note,
      };

  factory StopwatchLap.fromJson(Map<String, dynamic> json) => StopwatchLap(
        id: (json['id'] ?? '').toString(),
        num: int.tryParse(json['num']?.toString() ?? '') ?? 0,
        lapMs: int.tryParse(json['lapMs']?.toString() ?? '') ?? 0,
        splitMs: int.tryParse(json['splitMs']?.toString() ?? '') ?? 0,
        deltaMs: int.tryParse(json['deltaMs']?.toString() ?? '') ?? 0,
        note: (json['note'] ?? '').toString(),
      );
}

class PersistedAppSettings {
  final bool darkMode;
  final AppMode mode;
  final bool muted;
  final ChimeTone chimeTone;
  final bool voiceAnnounce;
  final String ledColorHex;
  final TimerStyle timerStyle;
  final String timerLabel;
  final int baseDurationSec;
  final List<TimerStage> stages;
  final int sequenceRounds;
  final List<SavedTimerItem> savedTimers;
  final int targetPaceSec;

  const PersistedAppSettings({
    required this.darkMode,
    required this.mode,
    required this.muted,
    required this.chimeTone,
    required this.voiceAnnounce,
    required this.ledColorHex,
    required this.timerStyle,
    required this.timerLabel,
    required this.baseDurationSec,
    required this.stages,
    required this.sequenceRounds,
    required this.savedTimers,
    required this.targetPaceSec,
  });

  static const List<TimerStage> defaultStages = [
    TimerStage(id: 's1', name: 'Warmup', durationSec: 60),
    TimerStage(id: 's2', name: 'Deep Work', durationSec: 1500),
    TimerStage(id: 's3', name: 'Rest', durationSec: 300),
  ];

  static const List<SavedTimerItem> defaultSavedTimers = [
    SavedTimerItem(id: 't1', label: 'Pomodoro Focus', durationSec: 1500),
    SavedTimerItem(id: 't2', label: 'Green Tea Steep', durationSec: 180),
    SavedTimerItem(id: 't3', label: 'HIIT Plank Hold', durationSec: 60),
  ];

  factory PersistedAppSettings.defaults() {
    return const PersistedAppSettings(
      darkMode: false,
      mode: AppMode.timer,
      muted: false,
      chimeTone: ChimeTone.bell,
      voiceAnnounce: false,
      ledColorHex: '#FFFFFF',
      timerStyle: TimerStyle.single,
      timerLabel: 'Focus Sprint',
      baseDurationSec: 1500,
      stages: defaultStages,
      sequenceRounds: 1,
      savedTimers: defaultSavedTimers,
      targetPaceSec: 0,
    );
  }

  String encode() => jsonEncode({
        'darkMode': darkMode,
        'mode': mode.name,
        'muted': muted,
        'chimeTone': chimeTone.name,
        'voiceAnnounce': voiceAnnounce,
        'ledColor': ledColorHex,
        'timerStyle': timerStyle.name,
        'timerLabel': timerLabel,
        'baseDurationSec': baseDurationSec,
        'stages': stages.map((e) => e.toJson()).toList(),
        'sequenceRounds': sequenceRounds,
        'savedTimers': savedTimers.map((e) => e.toJson()).toList(),
        'targetPaceSec': targetPaceSec,
      });

  factory PersistedAppSettings.decode(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final parsedStages = (map['stages'] as List<dynamic>?)
              ?.map((e) => TimerStage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          defaultStages;
      final parsedSaved = (map['savedTimers'] as List<dynamic>?)
              ?.map((e) => SavedTimerItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          defaultSavedTimers;

      return PersistedAppSettings(
        darkMode: map['darkMode'] as bool? ?? false,
        mode: AppMode.values.firstWhere(
          (e) => e.name == map['mode'],
          orElse: () => AppMode.timer,
        ),
        muted: map['muted'] as bool? ?? false,
        chimeTone: ChimeTone.values.firstWhere(
          (e) => e.name == map['chimeTone'],
          orElse: () => ChimeTone.bell,
        ),
        voiceAnnounce: map['voiceAnnounce'] as bool? ?? false,
        ledColorHex: map['ledColor'] as String? ?? '#FFFFFF',
        timerStyle: TimerStyle.values.firstWhere(
          (e) => e.name == map['timerStyle'],
          orElse: () => TimerStyle.single,
        ),
        timerLabel: map['timerLabel'] as String? ?? 'Focus Sprint',
        baseDurationSec: (map['baseDurationSec'] as num?)?.toInt() ?? 1500,
        stages: parsedStages.isEmpty ? defaultStages : parsedStages,
        sequenceRounds: (map['sequenceRounds'] as num?)?.toInt() ?? 1,
        savedTimers: parsedSaved,
        targetPaceSec: (map['targetPaceSec'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return PersistedAppSettings.defaults();
    }
  }
}

class TimeFormatters {
  static String formatCountdown(int totalSec) {
    final safe = totalSec < 0 ? 0 : totalSec;
    final hrs = safe ~/ 3600;
    final mins = (safe % 3600) ~/ 60;
    final secs = safe % 60;
    return '${hrs.toString().padLeft(2, '0')}:'
        '${mins.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  static ({String main, String centis, String full}) formatStopwatch(int ms) {
    final safe = ms < 0 ? 0 : ms;
    final totalSec = safe ~/ 1000;
    final mins = totalSec ~/ 60;
    final secs = totalSec % 60;
    final cs = (safe % 1000) ~/ 10;
    final main =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final centis = cs.toString().padLeft(2, '0');
    return (main: main, centis: centis, full: '$main.$centis');
  }

  static String formatClockTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:$min $period';
  }

  static String formatEndClock(int remainingMs) {
    final target = DateTime.now()
        .add(Duration(milliseconds: remainingMs < 0 ? 0 : remainingMs));
    return formatClockTime(target);
  }
}
