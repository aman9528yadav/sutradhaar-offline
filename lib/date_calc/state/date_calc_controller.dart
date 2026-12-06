import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../engine/date_calc_engine.dart';
import '../models/date_calc_models.dart';
import '../utils/date_calc_utils.dart';

// --- App State Controller ---
class ToastBannerState {
  final int id;
  final String message;
  final VoidCallback? undoAction;

  const ToastBannerState({
    required this.id,
    required this.message,
    this.undoAction,
  });
}

class DateCalcController extends ChangeNotifier {
  static const String todayIso = DateCalcEngine.todayIso;
  static const String _storageKey = 'sutradhaar_date_calc_v1';
  bool _initialized = false;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        if (map['colorTheme'] is int) {
          final idx = (map['colorTheme'] as int).clamp(0, ColorThemeKey.values.length - 1);
          _colorTheme = ColorThemeKey.values[idx];
        }
        if (map['dateFormat'] is int) {
          final idx = (map['dateFormat'] as int).clamp(0, DateDisplayFormat.values.length - 1);
          _dateFormat = DateDisplayFormat.values[idx];
        }
        if (map['weekendRule'] is int) {
          final idx = (map['weekendRule'] as int).clamp(0, WeekendRule.values.length - 1);
          _weekendRule = WeekendRule.values[idx];
        }
        if (map['monthEndRule'] is int) {
          final idx = (map['monthEndRule'] as int).clamp(0, MonthEndRule.values.length - 1);
          _monthEndRule = MonthEndRule.values[idx];
        }
        if (map['startDate'] is String) _startDate = map['startDate'] as String;
        if (map['diffStart'] is String) _diffStart = map['diffStart'] as String;
        if (map['diffEnd'] is String) _diffEnd = map['diffEnd'] as String;
        if (map['birthDate'] is String) _birthDate = map['birthDate'] as String;
      }
    } catch (_) {}
    _initialized = true;
    super.notifyListeners();
  }

  Future<void> _saveLocal() async {
    if (!_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode({
        'colorTheme': _colorTheme.index,
        'dateFormat': _dateFormat.index,
        'weekendRule': _weekendRule.index,
        'monthEndRule': _monthEndRule.index,
        'startDate': _startDate,
        'diffStart': _diffStart,
        'diffEnd': _diffEnd,
        'birthDate': _birthDate,
      }));
    } catch (_) {}
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    unawaited(_saveLocal());
  }

  Timer? _toastTimer;
  int _toastCounter = 0;
  ToastBannerState? _toastState;

  AppMode _activeMode = AppMode.addsub;
  ColorThemeKey _colorTheme = ColorThemeKey.emerald;
  AppearanceMode _appearanceMode = AppearanceMode.light;

  String _nlQuery = '';
  bool _showCalendarPreview = false;
  bool _showTzStrip = false;
  int _tzAnchorMinutesIST = 9 * 60;
  bool _showBatchGenerator = false;
  int _batchStepInterval = 10;
  bool _batchUseWorkDays = true;
  bool _moreActionsOpen = false;
  bool _showYearsDial = false;

  DateDisplayFormat _dateFormat = DateDisplayFormat.dmy;
  WeekendRule _weekendRule = WeekendRule.satSun;
  MonthEndRule _monthEndRule = MonthEndRule.clamp;

  String _activePresetKey = 'india';
  final Map<String, List<HolidayItem>> _savedPresetMap = {
    'india': List<HolidayItem>.from(DateCalcEngine.holidayPacks['india']!.items),
    'us': List<HolidayItem>.from(DateCalcEngine.holidayPacks['us']!.items),
    'uk': List<HolidayItem>.from(DateCalcEngine.holidayPacks['uk']!.items),
    'sprint': List<HolidayItem>.from(DateCalcEngine.holidayPacks['sprint']!.items),
  };
  List<HolidayItem> _holidays = List<HolidayItem>.from(DateCalcEngine.holidayPacks['india']!.items);
  String _newHolidayDate = '2026-12-31';
  String _newHolidayName = '';
  String _newPresetLabel = '';

  String _startDate = todayIso;
  OperationType _operation = OperationType.add;
  int _years = 0;
  int _months = 0;
  int _weeks = 11;
  int _days = 0;
  bool _excludeNonWorking = false;

  String _diffStart = todayIso;
  String _diffEnd = '2027-02-10';
  bool _includeEndDate = false;

  String _birthDate = '1996-05-14';
  String _asOfDate = todayIso;
  int _targetAgeYears = 35;
  bool _compareAgeMode = false;
  String _secondBirthDate = '1999-09-22';

  SchedulesSubTab _schedulesSubTab = SchedulesSubTab.milestones;
  String _projectStart = todayIso;
  bool _milestonesUseBizDays = true;
  List<MilestoneItem> _milestones = const [
    MilestoneItem(id: 'm-1', title: 'Initial Spec & Draft', offsetDays: 3, completed: true),
    MilestoneItem(id: 'm-2', title: 'Design & Peer Review', offsetDays: 10, completed: false),
    MilestoneItem(id: 'm-3', title: 'QA & Final Sign-off', offsetDays: 16, completed: false),
    MilestoneItem(id: 'm-4', title: 'Production Release', offsetDays: 21, completed: false),
  ];
  String _newMilestoneTitle = '';
  int _newMilestoneOffset = 28;

  RecurSubTab _recurSubTab = RecurSubTab.recurring;
  String _recurStart = todayIso;
  RecurringRuleType _recurRule = RecurringRuleType.biweekly;
  int _recurCount = 5;

  List<PinnedEventItem> _pinnedEvents = const [
    PinnedEventItem(id: 'ev-1', title: 'Target Milestone Date', date: '2027-02-10'),
    PinnedEventItem(id: 'ev-2', title: 'New Year 2027', date: '2027-01-01'),
  ];
  String _newEventTitle = '';
  String _newEventDate = '2027-03-15';

  List<HistoryEntry> _recentHistory = const [
    HistoryEntry(
      id: 'init-1',
      mode: AppMode.addsub,
      title: 'February 17th, 2027',
      subtitle: '+11w from 02-12-2026',
      payload: {
        'startDate': todayIso,
        'operation': 'add',
        'years': 0,
        'months': 0,
        'weeks': 11,
        'days': 0,
        'excludeNonWorking': false,
      },
    ),
    HistoryEntry(
      id: 'init-2',
      mode: AppMode.difference,
      title: '70 Calendar Days',
      subtitle: '02-12-2026 → 10-02-2027',
      payload: {
        'diffStart': todayIso,
        'diffEnd': '2027-02-10',
        'includeEndDate': false,
      },
    ),
  ];

  ToastBannerState? get toastState => _toastState;
  AppMode get activeMode => _activeMode;
  ColorThemeKey get colorTheme => _colorTheme;
  AppearanceMode get appearanceMode => _appearanceMode;
  DateCalcColorTokens get tokens => DateCalcTheme.resolveTokens(_colorTheme, _appearanceMode);

  String get nlQuery => _nlQuery;
  bool get showCalendarPreview => _showCalendarPreview;
  bool get showTzStrip => _showTzStrip;
  int get tzAnchorMinutesIST => _tzAnchorMinutesIST;
  bool get showBatchGenerator => _showBatchGenerator;
  int get batchStepInterval => _batchStepInterval;
  bool get batchUseWorkDays => _batchUseWorkDays;
  bool get moreActionsOpen => _moreActionsOpen;
  bool get showYearsDial => _showYearsDial;

  DateDisplayFormat get dateFormat => _dateFormat;
  WeekendRule get weekendRule => _weekendRule;
  MonthEndRule get monthEndRule => _monthEndRule;

  String get activePresetKey => _activePresetKey;
  Map<String, List<HolidayItem>> get savedPresetMap => _savedPresetMap;
  List<HolidayItem> get holidays => _holidays;
  int get enabledHolidayCount => _holidays.where((h) => h.enabled).length;
  Set<String> get activeHolidaySet => _holidays.where((h) => h.enabled).map((h) => h.date).toSet();
  String get newHolidayDate => _newHolidayDate;
  String get newHolidayName => _newHolidayName;
  String get newPresetLabel => _newPresetLabel;

  String get startDate => _startDate;
  OperationType get operation => _operation;
  int get years => _years;
  int get months => _months;
  int get weeks => _weeks;
  int get days => _days;
  bool get hasNonZeroOffset => _years > 0 || _months > 0 || _weeks > 0 || _days > 0;
  bool get excludeNonWorking => _excludeNonWorking;

  String get diffStart => _diffStart;
  String get diffEnd => _diffEnd;
  bool get includeEndDate => _includeEndDate;

  String get birthDate => _birthDate;
  String get asOfDate => _asOfDate;
  int get targetAgeYears => _targetAgeYears;
  bool get compareAgeMode => _compareAgeMode;
  String get secondBirthDate => _secondBirthDate;

  SchedulesSubTab get schedulesSubTab => _schedulesSubTab;
  String get projectStart => _projectStart;
  bool get milestonesUseBizDays => _milestonesUseBizDays;
  List<MilestoneItem> get milestones => _milestones;
  String get newMilestoneTitle => _newMilestoneTitle;
  int get newMilestoneOffset => _newMilestoneOffset;

  RecurSubTab get recurSubTab => _recurSubTab;
  String get recurStart => _recurStart;
  RecurringRuleType get recurRule => _recurRule;
  int get recurCount => _recurCount;
  List<PinnedEventItem> get pinnedEvents => _pinnedEvents;
  String get newEventTitle => _newEventTitle;
  String get newEventDate => _newEventDate;

  List<HistoryEntry> get recentHistory => _recentHistory;

  AddSubComputation get addSubResult => DateCalcEngine.computeAddSub(
        startIso: _startDate,
        operation: _operation,
        years: _years,
        months: _months,
        weeks: _weeks,
        days: _days,
        excludeNonWorking: _excludeNonWorking,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
        monthEndRule: _monthEndRule,
      );

  List<BatchStepItem> get batchSchedule => DateCalcEngine.computeBatchSteps(
        startIso: _startDate,
        operation: _operation,
        stepInterval: _batchStepInterval,
        useWorkDays: _batchUseWorkDays,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
      );

  DiffComputation get diffResult => DateCalcEngine.computeDifference(
        startIso: _diffStart,
        endIso: _diffEnd,
        includeEndDate: _includeEndDate,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
      );

  AgeComputation get ageResult => DateCalcEngine.computeAge(
        birthIso: _birthDate,
        asOfIso: _asOfDate,
        targetAgeYears: _targetAgeYears,
        secondBirthIso: _secondBirthDate,
        dateFormat: _dateFormat,
      );

  List<ComputedMilestone> get computedMilestones => DateCalcEngine.computeMilestones(
        anchorIso: _projectStart,
        milestones: _milestones,
        useBusinessDays: _milestonesUseBizDays,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
      );

  List<RecurringOccurrence> get recurringSchedule => DateCalcEngine.computeRecurringSeries(
        startIso: _recurStart,
        rule: _recurRule,
        count: _recurCount,
        dateFormat: _dateFormat,
      );

  void showToast(String message, {VoidCallback? undoAction}) {
    _toastTimer?.cancel();
    _toastCounter += 1;
    final currentId = _toastCounter;
    _toastState = ToastBannerState(id: currentId, message: message, undoAction: undoAction);
    notifyListeners();

    _toastTimer = Timer(const Duration(milliseconds: 3200), () {
      if (_toastState?.id == currentId) {
        _toastState = null;
        notifyListeners();
      }
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _toastState = null;
    notifyListeners();
  }

  void triggerUndo() {
    final cb = _toastState?.undoAction;
    dismissToast();
    if (cb != null) {
      FeedbackService.tapLight();
      cb();
    }
  }

  void setActiveMode(AppMode mode) {
    if (_activeMode == mode) return;
    FeedbackService.selection();
    _activeMode = mode;
    _moreActionsOpen = false;
    notifyListeners();
  }

  void setColorTheme(ColorThemeKey key) {
    FeedbackService.selection();
    _colorTheme = key;
    final label = DateCalcTheme.palettes[key]?.label ?? 'Theme';
    final modeLabel = _appearanceMode == AppearanceMode.dark ? 'dark' : 'light';
    showToast('Theme: $label ($modeLabel)');
    notifyListeners();
  }

  void setAppearanceMode(AppearanceMode mode) {
    if (_appearanceMode == mode) return;
    FeedbackService.selection();
    _appearanceMode = mode;
    notifyListeners();
  }

  void setNlQuery(String q) {
    _nlQuery = q;
    notifyListeners();
  }

  void submitNaturalQuery() {
    final parsed = DateCalcEngine.parseNaturalQuery(_nlQuery, todayIso);
    if (parsed == null) {
      FeedbackService.destructiveAlert();
      showToast('Try: "45 work days from today"');
      return;
    }

    FeedbackService.actionConfirm();
    _activeMode = parsed.mode;
    if (parsed.mode == AppMode.addsub) {
      if (parsed.startDate != null) _startDate = parsed.startDate!;
      if (parsed.operation != null) _operation = parsed.operation!;
      _years = parsed.years;
      if (parsed.years > 0) _showYearsDial = true;
      _months = parsed.months;
      _weeks = parsed.weeks;
      _days = parsed.days;
      _excludeNonWorking = parsed.excludeNonWorking;
    } else if (parsed.mode == AppMode.difference) {
      if (parsed.diffStart != null) _diffStart = parsed.diffStart!;
      if (parsed.diffEnd != null) _diffEnd = parsed.diffEnd!;
    } else if (parsed.mode == AppMode.age) {
      if (parsed.birthDate != null) _birthDate = parsed.birthDate!;
      if (parsed.asOfDate != null) _asOfDate = parsed.asOfDate!;
    }

    _nlQuery = '';
    showToast('Applied: ${parsed.label}');
    notifyListeners();
  }

  void toggleCalendarPreview() {
    FeedbackService.selection();
    _showCalendarPreview = !_showCalendarPreview;
    notifyListeners();
  }

  void toggleTzStrip() {
    FeedbackService.selection();
    _showTzStrip = !_showTzStrip;
    notifyListeners();
  }

  void setTzAnchorMinutesIST(int mins) {
    FeedbackService.selection();
    _tzAnchorMinutesIST = mins;
    notifyListeners();
  }

  void toggleBatchGenerator() {
    FeedbackService.selection();
    _showBatchGenerator = !_showBatchGenerator;
    notifyListeners();
  }

  void setBatchStepInterval(String raw) {
    final parsed = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 10;
    _batchStepInterval = parsed.clamp(1, 365);
    notifyListeners();
  }

  void toggleBatchUseWorkDays() {
    FeedbackService.selection();
    _batchUseWorkDays = !_batchUseWorkDays;
    notifyListeners();
  }

  void toggleMoreActions() {
    FeedbackService.selection();
    _moreActionsOpen = !_moreActionsOpen;
    notifyListeners();
  }

  void closeMoreActions() {
    if (_moreActionsOpen) {
      _moreActionsOpen = false;
      notifyListeners();
    }
  }

  void toggleYearsDial() {
    FeedbackService.selection();
    if (_showYearsDial) {
      _years = 0;
      _showYearsDial = false;
    } else {
      _showYearsDial = true;
    }
    notifyListeners();
  }

  void setDateFormat(DateDisplayFormat fmt) {
    FeedbackService.selection();
    _dateFormat = fmt;
    final label = fmt == DateDisplayFormat.mdy
        ? 'MM-DD-YYYY'
        : fmt == DateDisplayFormat.ymd
            ? 'YYYY-MM-DD'
            : 'DD-MM-YYYY';
    showToast('Format: $label');
    notifyListeners();
  }

  void setWeekendRule(WeekendRule rule) {
    FeedbackService.selection();
    _weekendRule = rule;
    notifyListeners();
  }

  void setMonthEndRule(MonthEndRule rule) {
    FeedbackService.selection();
    _monthEndRule = rule;
    notifyListeners();
  }

  void selectHolidayPack(String key) {
    final items = _savedPresetMap[key] ?? DateCalcEngine.holidayPacks[key]?.items;
    if (items == null) return;
    FeedbackService.actionConfirm();
    _activePresetKey = key;
    _holidays = List<HolidayItem>.from(items);
    final label = DateCalcEngine.holidayPacks[key]?.label ?? key;
    showToast('Loaded $label');
    notifyListeners();
  }

  void setNewHolidayDate(String iso) {
    _newHolidayDate = iso;
    notifyListeners();
  }

  void setNewHolidayName(String val) {
    _newHolidayName = val;
    notifyListeners();
  }

  void setNewPresetLabel(String val) {
    _newPresetLabel = val;
    notifyListeners();
  }

  void addCustomHoliday() {
    if (_newHolidayDate.isEmpty || _newHolidayName.trim().isEmpty) return;
    FeedbackService.actionConfirm();
    final created = HolidayItem(
      id: 'h-${DateTime.now().millisecondsSinceEpoch}',
      date: _newHolidayDate,
      name: _newHolidayName.trim(),
      region: 'Custom',
      enabled: true,
    );
    _holidays = [..._holidays, created];
    _savedPresetMap[_activePresetKey] = List<HolidayItem>.from(_holidays);
    _newHolidayName = '';
    showToast('Holiday added');
    notifyListeners();
  }

  void toggleHolidayEnabled(String id) {
    FeedbackService.selection();
    _holidays = _holidays.map((h) => h.id == id ? h.copyWith(enabled: !h.enabled) : h).toList();
    notifyListeners();
  }

  void removeHoliday(String id) {
    FeedbackService.destructiveAlert();
    _holidays = _holidays.where((h) => h.id != id).toList();
    notifyListeners();
  }

  void saveNamedPreset() {
    final clean = _newPresetLabel.trim();
    if (clean.isEmpty) return;
    FeedbackService.actionConfirm();
    final key = 'custom-${DateTime.now().millisecondsSinceEpoch}';
    _savedPresetMap[key] = List<HolidayItem>.from(_holidays);
    _activePresetKey = key;
    _newPresetLabel = '';
    showToast('Saved preset "$clean"');
    notifyListeners();
  }

  void setStartDate(String iso) {
    FeedbackService.selection();
    _startDate = iso;
    notifyListeners();
  }

  void setOperation(OperationType op) {
    FeedbackService.selection();
    _operation = op;
    notifyListeners();
  }

  void setYears(int v) {
    FeedbackService.tapLight();
    _years = v.clamp(0, 9999);
    notifyListeners();
  }

  void setMonths(int v) {
    FeedbackService.tapLight();
    _months = v.clamp(0, 9999);
    notifyListeners();
  }

  void setWeeks(int v) {
    FeedbackService.tapLight();
    _weeks = v.clamp(0, 9999);
    notifyListeners();
  }

  void setDays(int v) {
    FeedbackService.tapLight();
    _days = v.clamp(0, 9999);
    notifyListeners();
  }

  void applyPreset(OffsetPreset preset) {
    FeedbackService.actionConfirm();
    final prevOp = _operation;
    final prevY = _years;
    final prevM = _months;
    final prevW = _weeks;
    final prevD = _days;
    final prevShowY = _showYearsDial;

    _operation = OperationType.add;
    if (preset.years > 0) {
      _years = preset.years;
      _showYearsDial = true;
    } else {
      _years = 0;
    }
    _months = preset.months;
    _weeks = preset.weeks;
    _days = preset.days;

    showToast(
      'Applied ${preset.label}',
      undoAction: () {
        _operation = prevOp;
        _years = prevY;
        _months = prevM;
        _weeks = prevW;
        _days = prevD;
        _showYearsDial = prevShowY;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void resetOffsets() {
    FeedbackService.tapMedium();
    final prevY = _years;
    final prevM = _months;
    final prevW = _weeks;
    final prevD = _days;

    _years = 0;
    _months = 0;
    _weeks = 0;
    _days = 0;

    showToast(
      'Offsets cleared',
      undoAction: () {
        _years = prevY;
        _months = prevM;
        _weeks = prevW;
        _days = prevD;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void toggleExcludeNonWorking() {
    FeedbackService.selection();
    _excludeNonWorking = !_excludeNonWorking;
    notifyListeners();
  }

  void chainResultToStart() {
    FeedbackService.actionConfirm();
    _moreActionsOpen = false;
    final prevStart = _startDate;
    _startDate = addSubResult.iso;
    showToast('Chained to Start Date', undoAction: () {
      _startDate = prevStart;
      notifyListeners();
    });
    notifyListeners();
  }

  String buildChecklistSummaryText() {
    final res = addSubResult;
    return [
      '- [ ] Result Date: ${res.formatted} (${res.weekday})',
      '- [ ] Numeric: ${res.numericFormatted} · ${res.metadata.isoWeek}',
      '- [ ] Span: ${res.summaryLine}',
    ].join('\n');
  }

  String buildShareLinkText() {
    final params = <String, String>{
      'mode': _activeMode.name,
    };
    if (_activeMode == AppMode.addsub) {
      params['start'] = _startDate;
      params['op'] = _operation.name;
      if (_years > 0) params['y'] = '$_years';
      if (_months > 0) params['m'] = '$_months';
      if (_weeks > 0) params['w'] = '$_weeks';
      if (_days > 0) params['d'] = '$_days';
      if (_excludeNonWorking) params['biz'] = '1';
      if (_monthEndRule != MonthEndRule.clamp) params['eom'] = _monthEndRule.name;
    } else if (_activeMode == AppMode.difference) {
      params['dStart'] = _diffStart;
      params['dEnd'] = _diffEnd;
    } else if (_activeMode == AppMode.age) {
      params['dob'] = _birthDate;
    }
    return Uri(
      scheme: 'https',
      host: 'tools.hub',
      path: '/date-calc',
      queryParameters: params,
    ).toString();
  }

  void setDiffStart(String iso) {
    FeedbackService.selection();
    _diffStart = iso;
    notifyListeners();
  }

  void setDiffEnd(String iso) {
    FeedbackService.selection();
    _diffEnd = iso;
    notifyListeners();
  }

  void swapDiffDates() {
    FeedbackService.tapMedium();
    final tmp = _diffStart;
    _diffStart = _diffEnd;
    _diffEnd = tmp;
    notifyListeners();
  }

  void toggleIncludeEndDate() {
    FeedbackService.selection();
    _includeEndDate = !_includeEndDate;
    notifyListeners();
  }

  void setBirthDate(String iso) {
    FeedbackService.selection();
    _birthDate = iso;
    notifyListeners();
  }

  void setAsOfDate(String iso) {
    FeedbackService.selection();
    _asOfDate = iso;
    notifyListeners();
  }

  void setTargetAgeYears(String raw) {
    final parsed = int.tryParse(raw) ?? 30;
    _targetAgeYears = parsed.clamp(1, 150);
    notifyListeners();
  }

  void setCompareAgeMode(bool compare) {
    FeedbackService.selection();
    _compareAgeMode = compare;
    notifyListeners();
  }

  void setSecondBirthDate(String iso) {
    FeedbackService.selection();
    _secondBirthDate = iso;
    notifyListeners();
  }

  void setSchedulesSubTab(SchedulesSubTab tab) {
    FeedbackService.selection();
    _schedulesSubTab = tab;
    notifyListeners();
  }

  void setProjectStart(String iso) {
    FeedbackService.selection();
    _projectStart = iso;
    notifyListeners();
  }

  void toggleMilestonesUseBizDays() {
    FeedbackService.selection();
    _milestonesUseBizDays = !_milestonesUseBizDays;
    notifyListeners();
  }

  void toggleMilestoneCompleted(String id) {
    FeedbackService.selection();
    _milestones = _milestones.map((m) => m.id == id ? m.copyWith(completed: !m.completed) : m).toList();
    notifyListeners();
  }

  void setNewMilestoneTitle(String val) {
    _newMilestoneTitle = val;
    notifyListeners();
  }

  void setNewMilestoneOffset(String raw) {
    final parsed = int.tryParse(raw) ?? 0;
    _newMilestoneOffset = parsed.clamp(0, 999);
    notifyListeners();
  }

  void addMilestone() {
    if (_newMilestoneTitle.trim().isEmpty) return;
    FeedbackService.actionConfirm();
    final created = MilestoneItem(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      title: _newMilestoneTitle.trim(),
      offsetDays: _newMilestoneOffset,
      completed: false,
    );
    _milestones = [..._milestones, created];
    _newMilestoneTitle = '';
    _newMilestoneOffset = (_newMilestoneOffset + 7).clamp(0, 999);
    showToast('Milestone added');
    notifyListeners();
  }

  void deleteMilestone(MilestoneItem item) {
    FeedbackService.destructiveAlert();
    final prevList = List<MilestoneItem>.from(_milestones);
    _milestones = _milestones.where((m) => m.id != item.id).toList();
    showToast(
      'Removed "${item.title}"',
      undoAction: () {
        _milestones = prevList;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void applyMilestoneTemplate(String key) {
    final tpl = DateCalcEngine.milestoneTemplates[key];
    if (tpl == null) return;
    FeedbackService.actionConfirm();
    final prevList = List<MilestoneItem>.from(_milestones);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    _milestones = tpl.items
        .asMap()
        .entries
        .map((e) => e.value.copyWith(id: '$key-${e.key}-$stamp'))
        .toList();
    showToast(
      'Applied ${tpl.label}',
      undoAction: () {
        _milestones = prevList;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  String buildMilestonesChecklistText() {
    return computedMilestones
        .map((m) =>
            '${m.item.completed ? '- [x]' : '- [ ]'} +${m.item.offsetDays}d: ${m.item.title} → ${m.formatted} (${m.weekdayShort})')
        .join('\n');
  }

  void setRecurSubTab(RecurSubTab tab) {
    FeedbackService.selection();
    _recurSubTab = tab;
    notifyListeners();
  }

  void setRecurStart(String iso) {
    FeedbackService.selection();
    _recurStart = iso;
    notifyListeners();
  }

  void setRecurRule(RecurringRuleType rule) {
    FeedbackService.selection();
    _recurRule = rule;
    notifyListeners();
  }

  void setRecurCount(int count) {
    FeedbackService.selection();
    _recurCount = count;
    notifyListeners();
  }

  void setNewEventTitle(String val) {
    _newEventTitle = val;
    notifyListeners();
  }

  void setNewEventDate(String iso) {
    _newEventDate = iso;
    notifyListeners();
  }

  void addPinnedEvent() {
    if (_newEventTitle.trim().isEmpty || _newEventDate.isEmpty) return;
    FeedbackService.actionConfirm();
    final created = PinnedEventItem(
      id: 'ev-${DateTime.now().millisecondsSinceEpoch}',
      title: _newEventTitle.trim(),
      date: _newEventDate,
    );
    _pinnedEvents = [..._pinnedEvents, created];
    _newEventTitle = '';
    showToast('Event pinned');
    notifyListeners();
  }

  void deletePinnedEvent(String id) {
    FeedbackService.destructiveAlert();
    _pinnedEvents = _pinnedEvents.where((ev) => ev.id != id).toList();
    notifyListeners();
  }

  void saveCurrentCalculationToTape() {
    FeedbackService.actionConfirm();
    final HistoryEntry entry;
    if (_activeMode == AppMode.addsub) {
      final parts = <String>[];
      if (_years > 0) parts.add('${_years}y');
      if (_months > 0) parts.add('${_months}m');
      if (_weeks > 0) parts.add('${_weeks}w');
      if (_days > 0) parts.add('${_days}d');
      final sign = _operation == OperationType.add ? '+' : '-';
      final deltaStr = parts.isNotEmpty ? '$sign${parts.join(' ')}' : '0d';
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.addsub,
        title: addSubResult.formatted,
        subtitle: '$deltaStr from ${DateCalcEngine.formatDateByPref(_startDate, _dateFormat)}',
        payload: {
          'startDate': _startDate,
          'operation': _operation.name,
          'years': _years,
          'months': _months,
          'weeks': _weeks,
          'days': _days,
          'excludeNonWorking': _excludeNonWorking,
        },
      );
    } else if (_activeMode == AppMode.difference) {
      final d = diffResult;
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.difference,
        title: '${d.totalDays} Calendar Days',
        subtitle: '${DateCalcEngine.formatDateByPref(_diffStart, _dateFormat)} → ${DateCalcEngine.formatDateByPref(_diffEnd, _dateFormat)}',
        payload: {
          'diffStart': _diffStart,
          'diffEnd': _diffEnd,
          'includeEndDate': _includeEndDate,
        },
      );
    } else {
      final a = ageResult;
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.age,
        title: '${a.years}y ${a.months}m ${a.days}d',
        subtitle: 'DOB ${DateCalcEngine.formatDateByPref(_birthDate, _dateFormat)}',
        payload: {
          'birthDate': _birthDate,
          'asOfDate': _asOfDate,
        },
      );
    }

    _recentHistory = [entry, ..._recentHistory.take(14)];
    showToast('Logged to Calculation Tape');
    notifyListeners();
  }

  void restoreHistoryEntry(HistoryEntry item) {
    FeedbackService.actionConfirm();
    _activeMode = item.mode;
    if (item.mode == AppMode.addsub) {
      _startDate = (item.payload['startDate'] as String?) ?? _startDate;
      final opStr = item.payload['operation'] as String?;
      _operation = opStr == 'sub' ? OperationType.sub : OperationType.add;
      _years = (item.payload['years'] as int?) ?? 0;
      if (_years > 0) _showYearsDial = true;
      _months = (item.payload['months'] as int?) ?? 0;
      _weeks = (item.payload['weeks'] as int?) ?? 0;
      _days = (item.payload['days'] as int?) ?? 0;
      _excludeNonWorking = (item.payload['excludeNonWorking'] as bool?) ?? false;
    } else if (item.mode == AppMode.difference) {
      _diffStart = (item.payload['diffStart'] as String?) ?? _diffStart;
      _diffEnd = (item.payload['diffEnd'] as String?) ?? _diffEnd;
      _includeEndDate = (item.payload['includeEndDate'] as bool?) ?? false;
    } else if (item.mode == AppMode.age) {
      _birthDate = (item.payload['birthDate'] as String?) ?? _birthDate;
      _asOfDate = (item.payload['asOfDate'] as String?) ?? _asOfDate;
    }
    showToast('Restored from Tape');
    notifyListeners();
  }

  void clearHistory() {
    FeedbackService.destructiveAlert();
    _recentHistory = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}
