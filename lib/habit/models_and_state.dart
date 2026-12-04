import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notifications/app_notification_hub.dart';
import 'theme_and_primitives.dart';

const String kStorageKey = 'habit_hub_mobile_state_v3';

const List<String> kHabitCategories = [
  'Health',
  'Fitness',
  'Mindfulness',
  'Study',
  'Productivity',
  'Personal Growth',
  'Finance',
  'Lifestyle',
];

class RoutinePackHabitTemplate {
  final String title;
  final String category;
  final String routine;
  final String icon;
  final String trackingType;
  final double targetValue;
  final String unit;
  final List<double> quickIncrements;
  final String reminderMode;
  final List<String> reminderTimes;

  const RoutinePackHabitTemplate({
    required this.title,
    required this.category,
    required this.routine,
    required this.icon,
    required this.trackingType,
    required this.targetValue,
    required this.unit,
    required this.quickIncrements,
    required this.reminderMode,
    required this.reminderTimes,
  });
}

class RoutinePack {
  final String id;
  final String title;
  final String subtitle;
  final List<RoutinePackHabitTemplate> habits;

  const RoutinePack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.habits,
  });
}

const List<RoutinePack> kRoutinePacks = [
  RoutinePack(
    id: 'morning-reset',
    title: 'Morning Reset',
    subtitle: 'Hydrate, stretch & focus early',
    habits: [
      RoutinePackHabitTemplate(
        title: 'Drink Water',
        category: 'Health',
        routine: 'morning',
        icon: 'droplets',
        trackingType: 'counter',
        targetValue: 10.0,
        unit: 'glasses',
        quickIncrements: [1.0, 2.0],
        reminderMode: 'off',
        reminderTimes: [],
      ),
      RoutinePackHabitTemplate(
        title: 'Morning Yoga',
        category: 'Mindfulness',
        routine: 'morning',
        icon: 'yoga',
        trackingType: 'timer',
        targetValue: 10.0,
        unit: 'mins',
        quickIncrements: [5.0, 10.0],
        reminderMode: 'off',
        reminderTimes: [],
      ),
    ],
  ),
];

class HabitItem {
  final String id;
  final String title;
  final String category;
  final String routine;
  final String icon;
  final String trackingType; // 'counter' | 'timer' | 'checkmark'
  final double targetValue;
  final String unit;
  final List<double> quickIncrements;
  final String scheduleType; // 'daily' | 'weekdays' | 'interval'
  final List<int> weekdays; // 0 = Sun ... 6 = Sat
  final int intervalDays;
  final String startDate;
  final String status; // 'active' | 'paused' | 'archived'
  final String notes;
  final List<String> subSteps;
  final String reminderMode; // 'off' | 'notification' | 'alarm'
  final List<String> reminderTimes;
  final bool isStarterPackHabit;

  const HabitItem({
    required this.id,
    required this.title,
    required this.category,
    required this.routine,
    required this.icon,
    required this.trackingType,
    required this.targetValue,
    required this.unit,
    required this.quickIncrements,
    required this.scheduleType,
    required this.weekdays,
    required this.intervalDays,
    required this.startDate,
    required this.status,
    required this.notes,
    required this.subSteps,
    required this.reminderMode,
    required this.reminderTimes,
    this.isStarterPackHabit = false,
  });

  HabitItem copyWith({
    String? id,
    String? title,
    String? category,
    String? routine,
    String? icon,
    String? trackingType,
    double? targetValue,
    String? unit,
    List<double>? quickIncrements,
    String? scheduleType,
    List<int>? weekdays,
    int? intervalDays,
    String? startDate,
    String? status,
    String? notes,
    List<String>? subSteps,
    String? reminderMode,
    List<String>? reminderTimes,
    bool? isStarterPackHabit,
  }) {
    return HabitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      routine: routine ?? this.routine,
      icon: icon ?? this.icon,
      trackingType: trackingType ?? this.trackingType,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      quickIncrements: quickIncrements ?? this.quickIncrements,
      scheduleType: scheduleType ?? this.scheduleType,
      weekdays: weekdays ?? this.weekdays,
      intervalDays: intervalDays ?? this.intervalDays,
      startDate: startDate ?? this.startDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      subSteps: subSteps ?? this.subSteps,
      reminderMode: reminderMode ?? this.reminderMode,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      isStarterPackHabit: isStarterPackHabit ?? this.isStarterPackHabit,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'routine': routine,
        'icon': icon,
        'trackingType': trackingType,
        'targetValue': targetValue,
        'unit': unit,
        'quickIncrements': quickIncrements,
        'scheduleType': scheduleType,
        'weekdays': weekdays,
        'intervalDays': intervalDays,
        'startDate': startDate,
        'status': status,
        'notes': notes,
        'subSteps': subSteps,
        'reminderMode': reminderMode,
        'reminderTimes': reminderTimes,
        'isStarterPackHabit': isStarterPackHabit,
      };

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    return HabitItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Health').toString(),
      routine: (json['routine'] ?? 'morning').toString(),
      icon: (json['icon'] ?? 'target').toString(),
      trackingType: (json['trackingType'] ?? 'counter').toString(),
      targetValue: ((json['targetValue'] as num?)?.toDouble() ?? 1.0),
      unit: (json['unit'] ?? '').toString(),
      quickIncrements: (json['quickIncrements'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [1.0],
      scheduleType: (json['scheduleType'] ?? 'daily').toString(),
      weekdays: (json['weekdays'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [0, 1, 2, 3, 4, 5, 6],
      intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 1,
      startDate: (json['startDate'] ?? toDateKey(DateTime.now())).toString(),
      status: (json['status'] ?? 'active').toString(),
      notes: (json['notes'] ?? '').toString(),
      subSteps: (json['subSteps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reminderMode: (json['reminderMode'] ?? 'off').toString(),
      reminderTimes: (json['reminderTimes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isStarterPackHabit: json['isStarterPackHabit'] == true,
    );
  }
}

class HabitLogEntry {
  final String id;
  final double amount;
  final String time; // HH:mm
  final String note;

  const HabitLogEntry({
    required this.id,
    required this.amount,
    required this.time,
    required this.note,
  });

  HabitLogEntry copyWith({
    String? id,
    double? amount,
    String? time,
    String? note,
  }) {
    return HabitLogEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      time: time ?? this.time,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'time': time,
        'note': note,
      };

  factory HabitLogEntry.fromJson(Map<String, dynamic> json) {
    return HabitLogEntry(
      id: (json['id'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      time: (json['time'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
    );
  }
}

class JournalEntry {
  final String mood;
  final String reflection;
  final String updatedAt;

  const JournalEntry({
    required this.mood,
    required this.reflection,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'mood': mood,
        'reflection': reflection,
        'updatedAt': updatedAt,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      mood: (json['mood'] ?? 'Focused').toString(),
      reflection: (json['reflection'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }
}

class AppSettings {
  final bool darkMode;
  final String themeId;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool use24h;

  const AppSettings({
    this.darkMode = false,
    this.themeId = 'emerald',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.use24h = false,
  });

  AppSettings copyWith({
    bool? darkMode,
    String? themeId,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? use24h,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      themeId: themeId ?? this.themeId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      use24h: use24h ?? this.use24h,
    );
  }

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'themeId': themeId,
        'notificationsEnabled': notificationsEnabled,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'use24h': use24h,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      darkMode: json['darkMode'] == true,
      themeId: (json['themeId'] ?? 'emerald').toString(),
      notificationsEnabled: json['notificationsEnabled'] != false,
      soundEnabled: json['soundEnabled'] != false,
      hapticsEnabled: json['hapticsEnabled'] != false,
      use24h: json['use24h'] == true,
    );
  }
}

class ActiveAlarmInfo {
  final HabitItem habit;
  final String time24;
  final String mode;

  const ActiveAlarmInfo({
    required this.habit,
    required this.time24,
    required this.mode,
  });
}

class UndoSnapshot {
  final String label;
  final Map<String, Map<String, List<HabitLogEntry>>> prevLogs;

  const UndoSnapshot({
    required this.label,
    required this.prevLogs,
  });
}

// ---------------------------------------------------------------------------
// Date, Time & Formatting Helpers
// ---------------------------------------------------------------------------

String toDateKey([DateTime? dateObj]) {
  final dt = dateObj ?? DateTime.now();
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  final y = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 2026;
  final m = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 1;
  final d = int.tryParse(parts.length > 2 ? parts[2] : '') ?? 1;
  return DateTime(y, m, d);
}

String addDaysToKey(String key, int deltaDays) {
  final dt = parseDateKey(key);
  final shifted = DateTime(dt.year, dt.month, dt.day + deltaDays);
  return toDateKey(shifted);
}

int weekdaySunZero(DateTime dt) => dt.weekday % 7;

String getCurrentTime24([DateTime? dateObj]) {
  final dt = dateObj ?? DateTime.now();
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

String formatTimeDisplay(String time24, [bool use24h = false]) {
  if (time24.isEmpty) return '';
  final parts = time24.split(':');
  if (parts.length < 2) return time24;
  final rawH = int.tryParse(parts[0]);
  final rawM = int.tryParse(parts[1]);
  if (rawH == null || rawM == null) return time24;
  if (use24h) {
    return '${rawH.toString().padLeft(2, '0')}:${rawM.toString().padLeft(2, '0')}';
  }
  final period = rawH >= 12 ? 'PM' : 'AM';
  final hour12 = rawH % 12 == 0 ? 12 : rawH % 12;
  return '${hour12.toString().padLeft(2, '0')}:${rawM.toString().padLeft(2, '0')} $period';
}

String formatRelativeTime(String dateKey, String time24, String todayKey) {
  if (time24.isEmpty) return '';
  final parts = time24.split(':');
  final h = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0;
  final m = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
  final base = parseDateKey(dateKey);
  final entryDate = DateTime(base.year, base.month, base.day, h, m);
  final diffSec = DateTime.now().difference(entryDate).inSeconds;

  if (dateKey == todayKey) {
    if (diffSec < 0) {
      final minsAhead = math.max(1, (diffSec.abs() / 60.0).ceil());
      if (minsAhead < 60) return 'in ${minsAhead}m';
      return 'in ${minsAhead ~/ 60}h';
    }
    if (diffSec < 45) return 'just now';
    final minsAgo = diffSec ~/ 60;
    if (minsAgo < 1) return '${diffSec}s ago';
    if (minsAgo < 60) return '${minsAgo}m ago';
    final hrsAgo = minsAgo ~/ 60;
    return '${hrsAgo}h ago';
  }
  return dateKey;
}

String formatSecondsCompact(num totalSeconds) {
  final sec = math.max(0, totalSeconds.round());
  if (sec < 60) return '${sec}s';
  final mins = sec ~/ 60;
  final remSec = sec % 60;
  if (remSec == 0) return '${mins}m';
  return '${mins}m ${remSec}s';
}

String formatCompactNumber(double value) {
  if ((value - value.roundToDouble()).abs() < 1e-9) {
    return NumberFormat.decimalPattern().format(value.round());
  }
  final twoDec = double.parse(value.toStringAsFixed(2));
  if ((twoDec - twoDec.roundToDouble()).abs() < 1e-9) {
    return NumberFormat.decimalPattern().format(twoDec.round());
  }
  return NumberFormat('#,##0.##').format(twoDec);
}

String formatHabitValue(HabitItem habit, num amount) {
  final numVal = amount.toDouble();
  if (habit.trackingType == 'timer') {
    if (numVal > 0 && numVal < 1) {
      return formatSecondsCompact(numVal * 60.0);
    }
    final wholeMins = numVal.floor();
    final remSec = ((numVal - wholeMins) * 60.0).round();
    if (remSec > 0 && wholeMins < 120) {
      return wholeMins > 0 ? '${wholeMins}m ${remSec}s' : '${remSec}s';
    }
    final oneDec = double.parse(numVal.toStringAsFixed(1));
    final clean = (oneDec - oneDec.roundToDouble()).abs() < 1e-9
        ? oneDec.round().toString()
        : oneDec.toString();
    return '${clean}m';
  }
  final formattedNum = formatCompactNumber(numVal);
  return habit.unit.isNotEmpty ? '$formattedNum ${habit.unit}' : formattedNum;
}

String formatTimerClock(int seconds) {
  final safe = math.max(0, seconds);
  final mins = safe ~/ 60;
  final secs = safe % 60;
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Safe Recursive-Descent Math Expression Parser (+, -, *, /, ^, parentheses)
// ---------------------------------------------------------------------------

class SafeMathParser {
  static double? tryEvaluate(String expression) {
    final cleaned = expression.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return null;
    try {
      final parser = _Parser(cleaned);
      final result = parser.parseExpression();
      if (!parser.isAtEnd || result.isNaN || result.isInfinite) {
        return null;
      }
      return result;
    } catch (_) {
      return null;
    }
  }
}

class _Parser {
  final String _src;
  int _pos = 0;

  _Parser(this._src);

  bool get isAtEnd => _pos >= _src.length;

  String get _peek => _src[_pos];

  double parseExpression() {
    var left = parseTerm();
    while (!isAtEnd && (_peek == '+' || _peek == '-')) {
      final op = _src[_pos++];
      final right = parseTerm();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  double parseTerm() {
    var left = parsePower();
    while (!isAtEnd && (_peek == '*' || _peek == '/')) {
      final op = _src[_pos++];
      final right = parsePower();
      if (op == '/') {
        if (right == 0) throw const FormatException('Division by zero');
        left /= right;
      } else {
        left *= right;
      }
    }
    return left;
  }

  double parsePower() {
    final base = parseUnary();
    if (!isAtEnd && _peek == '^') {
      _pos++;
      final exp = parsePower();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double parseUnary() {
    if (!isAtEnd && _peek == '+') {
      _pos++;
      return parseUnary();
    }
    if (!isAtEnd && _peek == '-') {
      _pos++;
      return -parseUnary();
    }
    return parsePrimary();
  }

  double parsePrimary() {
    if (isAtEnd) throw const FormatException('Unexpected end');
    if (_peek == '(') {
      _pos++;
      final inner = parseExpression();
      if (isAtEnd || _peek != ')') {
        throw const FormatException('Missing closing parenthesis');
      }
      _pos++;
      return inner;
    }
    final start = _pos;
    var hasDot = false;
    while (!isAtEnd) {
      final code = _src.codeUnitAt(_pos);
      final isDigit = code >= 48 && code <= 57;
      if (isDigit) {
        _pos++;
      } else if (_peek == '.' && !hasDot) {
        hasDot = true;
        _pos++;
      } else {
        break;
      }
    }
    if (start == _pos) {
      throw const FormatException('Expected number');
    }
    return double.parse(_src.substring(start, _pos));
  }
}

// ---------------------------------------------------------------------------
// Habit Calculations & Streak Analytics
// ---------------------------------------------------------------------------

bool isHabitScheduledOnDate(HabitItem habit, String dateKey) {
  if (habit.status == 'archived') return false;
  if (habit.startDate.isNotEmpty && dateKey.compareTo(habit.startDate) < 0) {
    return false;
  }

  final dt = parseDateKey(dateKey);
  final dayOfWeek = weekdaySunZero(dt);

  if (habit.scheduleType == 'weekdays') {
    return habit.weekdays.contains(dayOfWeek);
  }
  if (habit.scheduleType == 'interval') {
    final step = math.max(1, habit.intervalDays);
    final startDt = parseDateKey(
      habit.startDate.isNotEmpty ? habit.startDate : dateKey,
    );
    final diffDays = DateTime(dt.year, dt.month, dt.day)
        .difference(DateTime(startDt.year, startDt.month, startDt.day))
        .inDays;
    return diffDays >= 0 && diffDays % step == 0;
  }
  return true;
}

double getHabitDayAmount(
  Map<String, Map<String, List<HabitLogEntry>>> logs,
  String dateKey,
  String habitId,
) {
  final entries = logs[dateKey]?[habitId] ?? const [];
  var sum = 0.0;
  for (final item in entries) {
    sum += item.amount;
  }
  return sum;
}

double getHabitDayCompletionRatio(
  HabitItem habit,
  Map<String, Map<String, List<HabitLogEntry>>> logs,
  String dateKey,
) {
  final target = math.max(0.01, habit.targetValue);
  final amt = getHabitDayAmount(logs, dateKey, habit.id);
  if (habit.trackingType == 'checkmark') {
    return amt >= 1.0 ? 1.0 : 0.0;
  }
  return (amt / target).clamp(0.0, 1.0);
}

({int currentStreak, int longestStreak}) computeHabitStreak(
  HabitItem habit,
  Map<String, Map<String, List<HabitLogEntry>>> logs,
  Map<String, Map<String, bool>> restDays,
  String todayKey,
) {
  var longestStreak = 0;
  var running = 0;

  for (var offset = -90; offset <= 0; offset += 1) {
    final k = addDaysToKey(todayKey, offset);
    if (!isHabitScheduledOnDate(habit, k)) continue;

    final ratio = getHabitDayCompletionRatio(habit, logs, k);
    final isRest = restDays[k]?[habit.id] == true;

    if (ratio >= 1.0) {
      running += 1;
      if (running > longestStreak) longestStreak = running;
    } else if (isRest) {
      // Rest day freezes streak without incrementing or breaking
    } else {
      running = 0;
    }
  }

  var streak = 0;
  for (var offset = 0; offset >= -90; offset -= 1) {
    final k = addDaysToKey(todayKey, offset);
    if (!isHabitScheduledOnDate(habit, k)) continue;

    final ratio = getHabitDayCompletionRatio(habit, logs, k);
    final isRest = restDays[k]?[habit.id] == true;

    if (ratio >= 1.0) {
      streak += 1;
    } else if (isRest || offset == 0) {
      if (isRest) continue;
      if (offset == 0) continue;
    } else {
      break;
    }
  }

  if (streak > longestStreak) longestStreak = streak;
  return (currentStreak: streak, longestStreak: longestStreak);
}

// ---------------------------------------------------------------------------
// Native Haptics & Feedback
// ---------------------------------------------------------------------------

Future<void> triggerFeedback(AppSettings settings, [String kind = 'tap']) async {
  try {
    if (settings.hapticsEnabled) {
      if (kind == 'complete') {
        await HapticFeedback.mediumImpact();
      } else if (kind == 'alarm') {
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.selectionClick();
      }
    }
    if (settings.soundEnabled) {
      await SystemSound.play(
        kind == 'alarm' ? SystemSoundType.alert : SystemSoundType.click,
      );
    }
  } catch (_) {
    // Ignore platform feedback errors
  }
}

// ---------------------------------------------------------------------------
// Central State Controller (ChangeNotifier + SharedPreferences)
// ---------------------------------------------------------------------------

class HabitHubController extends ChangeNotifier {
  late final String todayKey;
  List<HabitItem> _habits = [];
  Map<String, Map<String, List<HabitLogEntry>>> _logs = {};
  Map<String, Map<String, bool>> _restDays = {};
  Map<String, Map<String, List<int>>> _checkedSubSteps = {};
  Map<String, JournalEntry> _journals = {};
  AppSettings _settings = const AppSettings();

  String _activeTab = 'today'; // 'today' | 'habits' | 'calendar' | 'insights'
  String? _subScreen; // null | 'journal' | 'packs' | 'settings' | 'details'
  String? _selectedHabitId;
  UndoSnapshot? _undoSnapshot;
  String _toastMsg = '';
  ActiveAlarmInfo? _activeAlarm;

  final Set<String> _firedAlertKeys = {};
  Timer? _clockTimer;
  Timer? _alertTimer;
  Timer? _toastTimer;

  HabitHubController() {
    todayKey = toDateKey(DateTime.now());
    _seedInitialData();
    _loadFromPrefs();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      notifyListeners();
    });
    _alertTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _checkScheduledAlerts();
    });
  }

  List<HabitItem> get habits => _habits;
  Map<String, Map<String, List<HabitLogEntry>>> get logs => _logs;
  Map<String, Map<String, bool>> get restDays => _restDays;
  Map<String, Map<String, List<int>>> get checkedSubSteps => _checkedSubSteps;
  Map<String, JournalEntry> get journals => _journals;
  AppSettings get settings => _settings;
  AppThemeSpec get accent => AppThemes.byId(_settings.themeId);
  bool get isDark => _settings.darkMode;

  String get activeTab => _activeTab;
  String? get subScreen => _subScreen;
  String? get selectedHabitId => _selectedHabitId;
  UndoSnapshot? get undoSnapshot => _undoSnapshot;
  String get toastMsg => _toastMsg;
  ActiveAlarmInfo? get activeAlarm => _activeAlarm;

  HabitItem? get selectedHabit {
    if (_selectedHabitId == null) return null;
    for (final h in _habits) {
      if (h.id == _selectedHabitId) return h;
    }
    return null;
  }

  HabitItem? findHabitById(String? id) {
    if (id == null) return null;
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  void _seedInitialData() {
    final pack = kRoutinePacks.first;
    _habits = [
      for (int idx = 0; idx < pack.habits.length; idx++)
        HabitItem(
          id: 'starter-morning-${idx + 1}',
          title: pack.habits[idx].title,
          category: pack.habits[idx].category,
          routine: pack.habits[idx].routine,
          icon: pack.habits[idx].icon,
          trackingType: pack.habits[idx].trackingType,
          targetValue: pack.habits[idx].targetValue,
          unit: pack.habits[idx].unit,
          quickIncrements: List<double>.from(pack.habits[idx].quickIncrements),
          scheduleType: 'daily',
          weekdays: const [0, 1, 2, 3, 4, 5, 6],
          intervalDays: 1,
          startDate: todayKey,
          status: 'active',
          notes: pack.subtitle,
          subSteps: const [],
          reminderMode: pack.habits[idx].reminderMode,
          reminderTimes: List<String>.from(pack.habits[idx].reminderTimes),
          isStarterPackHabit: true,
        ),
    ];
    _logs = {};
    _restDays = {};
    _checkedSubSteps = {};
    _journals = {};
    _settings = const AppSettings();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kStorageKey);
      if (raw == null || raw.isEmpty) {
        _checkScheduledAlerts();
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      if (decoded['habits'] is List) {
        _habits = (decoded['habits'] as List)
            .whereType<Map<String, dynamic>>()
            .map(HabitItem.fromJson)
            .toList();
      }
      if (decoded['logs'] is Map) {
        final parsedLogs = <String, Map<String, List<HabitLogEntry>>>{};
        (decoded['logs'] as Map).forEach((dateK, habitMap) {
          if (habitMap is Map) {
            final inner = <String, List<HabitLogEntry>>{};
            habitMap.forEach((hId, listVal) {
              if (listVal is List) {
                inner[hId.toString()] = listVal
                    .whereType<Map<String, dynamic>>()
                    .map(HabitLogEntry.fromJson)
                    .toList();
              }
            });
            parsedLogs[dateK.toString()] = inner;
          }
        });
        _logs = parsedLogs;
      }
      if (decoded['restDays'] is Map) {
        final parsedRest = <String, Map<String, bool>>{};
        (decoded['restDays'] as Map).forEach((dateK, habitMap) {
          if (habitMap is Map) {
            final inner = <String, bool>{};
            habitMap.forEach((hId, flag) {
              if (flag == true) inner[hId.toString()] = true;
            });
            parsedRest[dateK.toString()] = inner;
          }
        });
        _restDays = parsedRest;
      }
      if (decoded['checkedSubSteps'] is Map) {
        final parsedSteps = <String, Map<String, List<int>>>{};
        (decoded['checkedSubSteps'] as Map).forEach((dateK, habitMap) {
          if (habitMap is Map) {
            final inner = <String, List<int>>{};
            habitMap.forEach((hId, idxList) {
              if (idxList is List) {
                inner[hId.toString()] =
                    idxList.whereType<num>().map((n) => n.toInt()).toList();
              }
            });
            parsedSteps[dateK.toString()] = inner;
          }
        });
        _checkedSubSteps = parsedSteps;
      }
      if (decoded['journals'] is Map) {
        final parsedJournals = <String, JournalEntry>{};
        (decoded['journals'] as Map).forEach((dateK, entryMap) {
          if (entryMap is Map<String, dynamic>) {
            parsedJournals[dateK.toString()] = JournalEntry.fromJson(entryMap);
          }
        });
        _journals = parsedJournals;
      }
      if (decoded['settings'] is Map<String, dynamic>) {
        _settings = AppSettings.fromJson(
          decoded['settings'] as Map<String, dynamic>,
        );
      }
      notifyListeners();
      _checkScheduledAlerts();
    } catch (_) {
      // Retain seeded defaults if storage fails
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'habits': _habits.map((h) => h.toJson()).toList(),
        'logs': _logs.map(
          (dateK, habitMap) => MapEntry(
            dateK,
            habitMap.map(
              (hId, entries) =>
                  MapEntry(hId, entries.map((e) => e.toJson()).toList()),
            ),
          ),
        ),
        'restDays': _restDays,
        'checkedSubSteps': _checkedSubSteps,
        'journals': _journals.map((k, v) => MapEntry(k, v.toJson())),
        'settings': _settings.toJson(),
      };
      await prefs.setString(kStorageKey, jsonEncode(payload));
      unawaited(_rescheduleHabitNotifications());
    } catch (_) {
      // Ignore storage write issues
    }
  }

  Future<void> _rescheduleHabitNotifications() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleHabit);
    if (!enabled) return;
    for (final h in _habits) {
      for (var i = 0; i < h.reminderTimes.length; i++) {
        final nid = 200000 + ((h.id.hashCode.abs() + i) % 80000);
        if (h.status != 'active' || h.reminderMode == 'off') {
          await AppNotificationHub.instance.cancel(nid);
          continue;
        }
        final parts = h.reminderTimes[i].split(':');
        if (parts.length < 2) continue;
        final hh = int.tryParse(parts[0]);
        final mm = int.tryParse(parts[1]);
        if (hh == null || mm == null) continue;
        await AppNotificationHub.instance.scheduleDailyExact(
          id: nid,
          title: 'Habit: ${h.title}',
          body: 'Time for your daily habit!',
          hour: hh,
          minute: mm,
          channelId: AppNotificationHub.channelHabit,
          channelName: 'Habit Reminders',
          mode: h.reminderMode == 'alarm' ? AlertMode.alarm : AlertMode.notification,
          payload: 'habit:${h.id}',
        );
      }
    }
  }

  void showToast(String msg) {
    _toastMsg = msg;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      _toastMsg = '';
      notifyListeners();
    });
    notifyListeners();
  }

  void _checkScheduledAlerts() {
    if (!_settings.notificationsEnabled) return;
    final nowTime = getCurrentTime24(DateTime.now());
    final scheduledToday = _habits
        .where((h) => h.status == 'active' && isHabitScheduledOnDate(h, todayKey))
        .toList();

    for (final h in scheduledToday) {
      if (h.reminderMode == 'off' || h.reminderMode.isEmpty) continue;
      for (final rt in h.reminderTimes) {
        final alertKey = '$todayKey:${h.id}:$rt';
        if (rt == nowTime && !_firedAlertKeys.contains(alertKey)) {
          _firedAlertKeys.add(alertKey);
          triggerFeedback(
            _settings,
            h.reminderMode == 'alarm' ? 'alarm' : 'complete',
          );
          if (h.reminderMode == 'alarm') {
            _activeAlarm = ActiveAlarmInfo(
              habit: h,
              time24: rt,
              mode: 'alarm',
            );
            notifyListeners();
          } else {
            showToast('On time: ${h.title}');
          }
        }
      }
    }
  }

  void setActiveTab(String tab) {
    _subScreen = null;
    _activeTab = tab;
    triggerFeedback(_settings, 'tap');
    notifyListeners();
  }

  void setSubScreen(String? screen) {
    _subScreen = screen;
    notifyListeners();
  }

  void openHabitDetails(String habitId) {
    _selectedHabitId = habitId;
    _subScreen = 'details';
    notifyListeners();
  }

  void handleTopBack() {
    if (_subScreen != null) {
      _subScreen = null;
      notifyListeners();
    } else if (_activeTab != 'today') {
      _activeTab = 'today';
      notifyListeners();
    }
  }

  void updateSettings({
    bool? darkMode,
    String? themeId,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? use24h,
  }) {
    triggerFeedback(_settings, 'tap');
    _settings = _settings.copyWith(
      darkMode: darkMode,
      themeId: themeId,
      notificationsEnabled: notificationsEnabled,
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      use24h: use24h,
    );
    _persist();
    notifyListeners();
  }

  void cycleTheme() {
    final idx = AppThemes.order.indexOf(accent.id);
    final nextId = AppThemes.order[(idx + 1) % AppThemes.order.length];
    updateSettings(themeId: nextId);
    showToast('Theme: ${AppThemes.byId(nextId).label}');
  }

  Map<String, Map<String, List<HabitLogEntry>>> _cloneLogs() {
    final copy = <String, Map<String, List<HabitLogEntry>>>{};
    _logs.forEach((dateK, habitMap) {
      final inner = <String, List<HabitLogEntry>>{};
      habitMap.forEach((hId, entries) {
        inner[hId] = List<HabitLogEntry>.from(entries);
      });
      copy[dateK] = inner;
    });
    return copy;
  }

  void addHabitLogEntry(
    HabitItem habit,
    double amount, [
    String? time24,
    String note = '',
  ]) {
    if (amount.isNaN || amount <= 0) return;
    final safeTime = (time24 == null || time24.isEmpty)
        ? getCurrentTime24()
        : time24;
    final prevLogs = _cloneLogs();

    final dayMap = Map<String, List<HabitLogEntry>>.from(_logs[todayKey] ?? {});
    final existing = List<HabitLogEntry>.from(dayMap[habit.id] ?? const []);
    final newEntry = HabitLogEntry(
      id: 'log-${DateTime.now().millisecondsSinceEpoch}-${math.Random().nextInt(9999)}',
      amount: amount,
      time: safeTime,
      note: note.trim(),
    );
    existing.add(newEntry);
    dayMap[habit.id] = existing;
    _logs = {..._logs, todayKey: dayMap};

    _undoSnapshot = UndoSnapshot(
      label: '${habit.title} (+${formatHabitValue(habit, amount)})',
      prevLogs: prevLogs,
    );
    triggerFeedback(_settings, 'complete');
    _persist();
    showToast('Logged +${formatHabitValue(habit, amount)}');
  }

  void updateHabitLogEntry(
    String habitId,
    String entryId,
    double amount,
    String time24,
    String note,
  ) {
    if (amount.isNaN || amount <= 0) return;
    final dayMap = Map<String, List<HabitLogEntry>>.from(_logs[todayKey] ?? {});
    final existing = dayMap[habitId] ?? const [];
    dayMap[habitId] = existing
        .map(
          (item) => item.id == entryId
              ? item.copyWith(
                  amount: amount,
                  time: time24.isNotEmpty ? time24 : item.time,
                  note: note.trim(),
                )
              : item,
        )
        .toList();
    _logs = {..._logs, todayKey: dayMap};
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Updated entry');
  }

  void deleteHabitLogEntry(String habitId, String entryId) {
    final dayMap = Map<String, List<HabitLogEntry>>.from(_logs[todayKey] ?? {});
    final existing = dayMap[habitId] ?? const [];
    dayMap[habitId] = existing.where((item) => item.id != entryId).toList();
    _logs = {..._logs, todayKey: dayMap};
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Removed entry');
  }

  void undoLastLog() {
    final snap = _undoSnapshot;
    if (snap == null) return;
    _logs = snap.prevLogs;
    _undoSnapshot = null;
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Undid last log');
  }

  void toggleCheckmark(HabitItem habit) {
    final currentAmt = getHabitDayAmount(_logs, todayKey, habit.id);
    if (currentAmt >= 1.0) {
      final dayMap = Map<String, List<HabitLogEntry>>.from(_logs[todayKey] ?? {});
      dayMap.remove(habit.id);
      _logs = {..._logs, todayKey: dayMap};
      triggerFeedback(_settings, 'tap');
      _persist();
      showToast('Unchecked ${habit.title}');
    } else {
      addHabitLogEntry(habit, 1.0, getCurrentTime24(), '');
    }
  }

  void saveHabit(HabitItem payload, {String? editingId}) {
    if (editingId != null) {
      _habits = _habits
          .map(
            (h) => h.id == editingId
                ? payload.copyWith(
                    id: editingId,
                    startDate: h.startDate,
                    status: h.status,
                    notes: h.notes,
                    subSteps: h.subSteps,
                  )
                : h,
          )
          .toList();
      _persist();
      showToast('Habit updated');
    } else {
      final newHabit = payload.copyWith(
        id: 'h-${DateTime.now().millisecondsSinceEpoch}-${math.Random().nextInt(9999)}',
        startDate: todayKey,
        status: 'active',
      );
      final remaining = _habits.where((h) => !h.isStarterPackHabit).toList();
      _habits = [newHabit, ...remaining];
      _persist();
      showToast('Habit added');
    }
    triggerFeedback(_settings, 'complete');
  }

  void addPackHabits(RoutinePack pack) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final created = [
      for (int idx = 0; idx < pack.habits.length; idx++)
        HabitItem(
          id: 'h-$nowMs-$idx-${math.Random().nextInt(999)}',
          title: pack.habits[idx].title,
          category: pack.habits[idx].category,
          routine: pack.habits[idx].routine,
          icon: pack.habits[idx].icon,
          trackingType: pack.habits[idx].trackingType,
          targetValue: pack.habits[idx].targetValue,
          unit: pack.habits[idx].unit,
          quickIncrements: List<double>.from(pack.habits[idx].quickIncrements),
          scheduleType: 'daily',
          weekdays: const [0, 1, 2, 3, 4, 5, 6],
          intervalDays: 1,
          startDate: todayKey,
          status: 'active',
          notes: pack.subtitle,
          subSteps: const [],
          reminderMode: pack.habits[idx].reminderMode,
          reminderTimes: List<String>.from(pack.habits[idx].reminderTimes),
        ),
    ];
    _habits = [...created, ..._habits];
    _subScreen = null;
    _activeTab = 'today';
    triggerFeedback(_settings, 'complete');
    _persist();
    showToast('Added ${pack.title}');
  }

  void deleteHabit(String habitId) {
    _habits = _habits.where((h) => h.id != habitId).toList();
    if (_selectedHabitId == habitId) {
      _selectedHabitId = null;
      _subScreen = null;
    }
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Habit deleted');
  }

  void duplicateHabit(HabitItem habit) {
    final copy = habit.copyWith(
      id: 'h-${DateTime.now().millisecondsSinceEpoch}-${math.Random().nextInt(9999)}',
      title: '${habit.title} (Copy)',
      startDate: todayKey,
      status: 'active',
      isStarterPackHabit: false,
    );
    _habits = [copy, ..._habits];
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Habit duplicated');
  }

  void toggleHabitStatus(String habitId, String nextStatus) {
    _habits = _habits
        .map((h) => h.id == habitId ? h.copyWith(status: nextStatus) : h)
        .toList();
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast(
      nextStatus == 'paused'
          ? 'Habit paused'
          : nextStatus == 'archived'
              ? 'Habit archived'
              : 'Habit active',
    );
  }

  void toggleRestDayToday(String habitId) {
    final dayRest = Map<String, bool>.from(_restDays[todayKey] ?? {});
    if (dayRest[habitId] == true) {
      dayRest.remove(habitId);
    } else {
      dayRest[habitId] = true;
    }
    _restDays = {..._restDays, todayKey: dayRest};
    triggerFeedback(_settings, 'tap');
    _persist();
    showToast('Updated today rest day');
  }

  void toggleSubStep(String habitId, int stepIdx) {
    final daySteps =
        Map<String, List<int>>.from(_checkedSubSteps[todayKey] ?? {});
    final currentList = List<int>.from(daySteps[habitId] ?? const []);
    if (currentList.contains(stepIdx)) {
      currentList.remove(stepIdx);
    } else {
      currentList.add(stepIdx);
    }
    daySteps[habitId] = currentList;
    _checkedSubSteps = {..._checkedSubSteps, todayKey: daySteps};
    triggerFeedback(_settings, 'tap');
    _persist();
    notifyListeners();
  }

  void addSubStep(String habitId, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _habits = _habits
        .map(
          (h) => h.id == habitId
              ? h.copyWith(subSteps: [...h.subSteps, clean])
              : h,
        )
        .toList();
    _persist();
    showToast('Added sub-step');
  }

  void updateHabitNotes(String habitId, String text) {
    _habits = _habits
        .map((h) => h.id == habitId ? h.copyWith(notes: text) : h)
        .toList();
    _persist();
    notifyListeners();
  }

  void saveTodayJournal(String mood, String reflection) {
    _journals = {
      ..._journals,
      todayKey: JournalEntry(
        mood: mood,
        reflection: reflection,
        updatedAt: getCurrentTime24(),
      ),
    };
    triggerFeedback(_settings, 'complete');
    _persist();
    showToast('Saved today journal');
  }

  void snoozeAlarm(int mins) {
    final alarm = _activeAlarm;
    if (alarm == null) return;
    final snoozeDt = DateTime.now().add(Duration(minutes: mins));
    final snoozeTime = getCurrentTime24(snoozeDt);
    final targetHabitId = alarm.habit.id;

    _habits = _habits.map((h) {
      if (h.id != targetHabitId) return h;
      final existing = List<String>.from(h.reminderTimes);
      if (!existing.contains(snoozeTime)) existing.add(snoozeTime);
      return h.copyWith(reminderTimes: existing);
    }).toList();

    _activeAlarm = null;
    _persist();
    showToast(
      'Snoozed for ${mins}m (${formatTimeDisplay(snoozeTime, _settings.use24h)})',
    );
  }

  void dismissAlarm() {
    _activeAlarm = null;
    notifyListeners();
  }

  void resetAllData() {
    _seedInitialData();
    _subScreen = null;
    _activeTab = 'today';
    _selectedHabitId = null;
    _undoSnapshot = null;
    _activeAlarm = null;
    _firedAlertKeys.clear();
    _persist();
    showToast('Cleared all data');
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _alertTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
