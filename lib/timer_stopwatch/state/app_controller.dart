import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/timer_models.dart';
import '../services/feedback_service.dart';
import '../background/background_service_manager.dart';

class AppController extends ChangeNotifier {
  static const String storageKey = 'sutradhaar_timer_stopwatch_v2';

  final FeedbackService feedback = FeedbackService();
  final BackgroundServiceManager bgManager = BackgroundServiceManager();
  SharedPreferences? _prefs;
  Timer? _ticker;
  Timer? _toastTimer;
  Timer? _pixelShiftTimer;
  Timer? _preStartTimer;

  bool darkMode = false;
  AppMode mode;
  bool muted = false;
  ChimeTone chimeTone = ChimeTone.bell;
  bool voiceAnnounce = false;
  String toastMsg = '';
  int tickNowMs = DateTime.now().millisecondsSinceEpoch;

  bool isFullscreen = false;
  bool fsControlsVisible = true;
  bool autoLandscape = true;
  bool wakeLockActive = true;
  bool showAmbientClock = false;
  double ledBrightness = 1.0;
  Offset pixelShift = Offset.zero;
  bool fsSettingsOpen = false;
  String ledColorHex = '#FFFFFF';
  int _pixelShiftIdx = 0;

  TimerStyle timerStyle = TimerStyle.single;
  String timerLabel = 'Focus Sprint';
  int baseDurationSec = 1500;
  List<TimerStage> stages = List.of(PersistedAppSettings.defaultStages);
  int stageIndex = 0;
  bool editingStages = false;
  int sequenceRounds = 1;
  int currentRound = 1;

  bool timerRunning = false;
  int? timerEndTsMs;
  int pausedRemainingMs = 1500 * 1000;
  bool repeatLoop = false;
  bool timerDoneAlert = false;
  List<SavedTimerItem> savedTimers =
      List.of(PersistedAppSettings.defaultSavedTimers);

  bool swRunning = false;
  int? swStartTsMs;
  int swAccumulatedMs = 0;
  List<StopwatchLap> laps = [];
  LapViewMode lapView = LapViewMode.both;
  int targetPaceSec = 0;
  bool editingPace = false;
  bool preStartEnabled = false;
  int preStartCount = 0;
  String? editingLapId;

  int? _lastTickSec;
  bool _initialized = false;

  static AppController? _instance;
  static AppController get instance {
    _instance ??= AppController();
    return _instance!;
  }

  AppController({this.mode = AppMode.timer});

  Future<void> init({AppMode? initialMode}) async {
    if (initialMode != null) mode = initialMode;
    if (_initialized) {
      _ensureTicker();
      notifyListeners();
      return;
    }
    await feedback.init();
    bgManager.init(onSync: _syncFromNativeBackground);
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs?.getString(storageKey);
      if (raw != null && raw.isNotEmpty) {
        final loaded = PersistedAppSettings.decode(raw);
        final globalRaw = _prefs?.getString('sutradhaar_settings_v1');
        if (globalRaw != null && globalRaw.isNotEmpty) {
          final g = jsonDecode(globalRaw);
          if (g is Map && g['colorMode'] != null) {
            darkMode = g['colorMode'] == 'dark';
          } else {
            darkMode = loaded.darkMode;
          }
        } else {
          darkMode = loaded.darkMode;
        }
        mode = initialMode ?? loaded.mode;
        muted = loaded.muted;
        chimeTone = loaded.chimeTone;
        voiceAnnounce = loaded.voiceAnnounce;
        ledColorHex = loaded.ledColorHex;
        timerStyle = loaded.timerStyle;
        timerLabel = loaded.timerLabel;
        baseDurationSec = loaded.baseDurationSec;
        stages = List.of(loaded.stages);
        sequenceRounds = loaded.sequenceRounds;
        savedTimers = List.of(loaded.savedTimers);
        targetPaceSec = loaded.targetPaceSec;

        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        timerRunning = decoded['timerRunning'] == true;
        timerEndTsMs = (decoded['timerEndTsMs'] as num?)?.toInt();
        pausedRemainingMs = (decoded['pausedRemainingMs'] as num?)?.toInt() ??
            (timerStyle == TimerStyle.sequence
                ? (stages.isNotEmpty ? stages[0].durationSec : 60)
                : baseDurationSec) *
            1000;

        swRunning = decoded['swRunning'] == true;
        swStartTsMs = (decoded['swStartTsMs'] as num?)?.toInt();
        swAccumulatedMs = (decoded['swAccumulatedMs'] as num?)?.toInt() ?? 0;
        final lapsRaw = decoded['laps'] as List<dynamic>?;
        if (lapsRaw != null) {
          laps = lapsRaw
              .whereType<Map<String, dynamic>>()
              .map((e) => StopwatchLap.fromJson(e))
              .toList();
        }

        final now = DateTime.now().millisecondsSinceEpoch;
        tickNowMs = now;

        if (timerRunning && timerEndTsMs != null) {
          if (timerEndTsMs! <= now) {
            _handleTimerCompleted();
          } else {
            _ensureTicker();
          }
        }

        if (swRunning) {
          _ensureTicker();
        }
      }
      _initialized = true;
    } catch (_) {}
    _ensureTicker();
    notifyListeners();
  }

  void _persist() {
    try {
      final settings = PersistedAppSettings(
        darkMode: darkMode,
        mode: mode,
        muted: muted,
        chimeTone: chimeTone,
        voiceAnnounce: voiceAnnounce,
        ledColorHex: ledColorHex,
        timerStyle: timerStyle,
        timerLabel: timerLabel,
        baseDurationSec: baseDurationSec,
        stages: stages,
        sequenceRounds: sequenceRounds,
        savedTimers: savedTimers,
        targetPaceSec: targetPaceSec,
      );
      final map = jsonDecode(settings.encode()) as Map<String, dynamic>;
      map['timerRunning'] = timerRunning;
      map['timerEndTsMs'] = timerEndTsMs;
      map['pausedRemainingMs'] = pausedRemainingMs;
      map['swRunning'] = swRunning;
      map['swStartTsMs'] = swStartTsMs;
      map['swAccumulatedMs'] = swAccumulatedMs;
      map['laps'] = laps.map((l) => l.toJson()).toList();

      _prefs?.setString(storageKey, jsonEncode(map));
    } catch (_) {}
  }

  void showToast(String msg) {
    toastMsg = msg;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2300), () {
      toastMsg = '';
      notifyListeners();
    });
    notifyListeners();
  }

  void _ensureTicker() {
    final shouldRun = timerRunning || swRunning || isFullscreen;
    if (!shouldRun) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(const Duration(milliseconds: 35), (_) {
      tickNowMs = DateTime.now().millisecondsSinceEpoch;
      _onTickEvaluate();
      notifyListeners();
    });
  }

  void _onTickEvaluate() {
    if (!timerRunning || timerEndTsMs == null) return;
    final remMs = (timerEndTsMs! - tickNowMs).clamp(0, 999999999);
    final remSec = (remMs / 1000.0).ceil();

    if (remSec <= 3 && remSec >= 1 && _lastTickSec != remSec) {
      _lastTickSec = remSec;
      feedback.playCountdownTick(muted);
    }

    if (tickNowMs >= timerEndTsMs!) {
      _handleTimerCompleted();
    }
  }

  void _handleTimerCompleted() {
    feedback.playChime(muted, chimeTone);
    feedback.hapticCompletion();
    _lastTickSec = null;

    if (timerStyle == TimerStyle.sequence && stageIndex + 1 < stages.length) {
      final nextIdx = stageIndex + 1;
      final nextSec = stages[nextIdx].durationSec;
      final now = DateTime.now().millisecondsSinceEpoch;
      stageIndex = nextIdx;
      pausedRemainingMs = nextSec * 1000;
      timerEndTsMs = now + nextSec * 1000;
      tickNowMs = now;
      feedback.speakCue(
        '${stages[nextIdx].name}, ${TimeFormatters.formatCountdown(nextSec)}',
        voiceAnnounce,
      );
      showToast('Stage ${nextIdx + 1}: ${stages[nextIdx].name}');
      return;
    }

    if (timerStyle == TimerStyle.sequence && currentRound < sequenceRounds) {
      final nextRound = currentRound + 1;
      final firstSec = stages.isNotEmpty ? stages[0].durationSec : 60;
      final now = DateTime.now().millisecondsSinceEpoch;
      currentRound = nextRound;
      stageIndex = 0;
      pausedRemainingMs = firstSec * 1000;
      timerEndTsMs = now + firstSec * 1000;
      tickNowMs = now;
      final firstName = stages.isNotEmpty ? stages[0].name : 'Start';
      feedback.speakCue(
        'Round $nextRound of $sequenceRounds. $firstName',
        voiceAnnounce,
      );
      showToast('Round $nextRound of $sequenceRounds');
      return;
    }

    if (repeatLoop) {
      final resetSec = timerStyle == TimerStyle.sequence
          ? (stages.isNotEmpty ? stages[0].durationSec : 60)
          : baseDurationSec;
      final now = DateTime.now().millisecondsSinceEpoch;
      stageIndex = 0;
      currentRound = 1;
      pausedRemainingMs = resetSec * 1000;
      timerEndTsMs = now + resetSec * 1000;
      tickNowMs = now;
      feedback.speakCue('Repeating cycle', voiceAnnounce);
      showToast('Repeating timer');
      return;
    }

    timerRunning = false;
    timerEndTsMs = null;
    pausedRemainingMs = 0;
    timerDoneAlert = true;
    feedback.speakCue('Time is up', voiceAnnounce);
    showToast('Time is up!');
    _ensureTicker();
  }

  TimerStage get activeStage => stages.isNotEmpty
      ? stages[stageIndex.clamp(0, stages.length - 1)]
      : const TimerStage(id: 's1', name: 'Timer', durationSec: 60);

  int get activeStageDurationSec =>
      timerStyle == TimerStyle.sequence ? activeStage.durationSec : baseDurationSec;

  String get activeHeading => timerStyle == TimerStyle.sequence
      ? '${sequenceRounds > 1 ? 'R$currentRound/$sequenceRounds • ' : ''}${activeStage.name} (${stageIndex + 1}/${stages.length})'
      : timerLabel;

  int get remainingMs => timerRunning && timerEndTsMs != null
      ? (timerEndTsMs! - tickNowMs).clamp(0, 999999999)
      : pausedRemainingMs;

  int get remainingWholeSec => (remainingMs / 1000.0).ceil();

  double get progressFraction {
    final totalMs = (activeStageDurationSec * 1000).clamp(1000, 999999999);
    return (remainingMs / totalMs).clamp(0.0, 1.0);
  }

  bool get isLowTime =>
      timerRunning &&
      remainingWholeSec > 0 &&
      remainingWholeSec <= (activeStageDurationSec * 0.1).ceil();

  int get elapsedMs => swRunning && swStartTsMs != null
      ? swAccumulatedMs + (tickNowMs - swStartTsMs!).clamp(0, 999999999)
      : swAccumulatedMs;

  int get lastSplitMs => laps.isNotEmpty ? laps.first.splitMs : 0;

  int get liveLapMs => (elapsedMs - lastSplitMs).clamp(0, 999999999);

  ({String? bestId, String? worstId, int avgLapMs}) get lapStats {
    if (laps.isEmpty) return (bestId: null, worstId: null, avgLapMs: 0);
    final sum = laps.fold<int>(0, (acc, l) => acc + l.lapMs);
    final avg = (sum / laps.length).round();
    if (laps.length < 2) {
      return (bestId: laps.first.id, worstId: null, avgLapMs: avg);
    }
    var best = laps.first;
    var worst = laps.first;
    for (final l in laps) {
      if (l.lapMs < best.lapMs) best = l;
      if (l.lapMs > worst.lapMs) worst = l;
    }
    return (bestId: best.id, worstId: worst.id, avgLapMs: avg);
  }

  void toggleDarkMode() {
    darkMode = !darkMode;
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  void toggleMuted() {
    muted = !muted;
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  void setMode(AppMode next) {
    if (mode == next) return;
    mode = next;
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  void setChimeTone(ChimeTone tone) {
    chimeTone = tone;
    feedback.playChime(false, tone);
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  void toggleVoiceAnnounce() {
    voiceAnnounce = !voiceAnnounce;
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  Future<void> setFullscreen(bool value) async {
    isFullscreen = value;
    fsSettingsOpen = false;
    if (value) {
      fsControlsVisible = true;
      await _applyFullscreenSystemState();
      _startPixelShiftLoop();
    } else {
      _pixelShiftTimer?.cancel();
      pixelShift = Offset.zero;
      await _restoreSystemState();
    }
    _ensureTicker();
    notifyListeners();
  }

  void toggleFsControlsVisible() {
    if (fsSettingsOpen) {
      fsSettingsOpen = false;
    } else {
      fsControlsVisible = !fsControlsVisible;
    }
    notifyListeners();
  }

  void toggleFsSettingsOpen() {
    fsSettingsOpen = !fsSettingsOpen;
    if (fsSettingsOpen) fsControlsVisible = true;
    notifyListeners();
  }

  Future<void> toggleAutoLandscape() async {
    autoLandscape = !autoLandscape;
    if (isFullscreen) {
      await _applyFullscreenSystemState();
    }
    notifyListeners();
  }

  Future<void> toggleWakeLock() async {
    wakeLockActive = !wakeLockActive;
    if (isFullscreen) {
      try {
        await WakelockPlus.toggle(enable: wakeLockActive);
      } catch (_) {}
      if (wakeLockActive) {
        _startPixelShiftLoop();
      } else {
        _pixelShiftTimer?.cancel();
        pixelShift = Offset.zero;
      }
    }
    notifyListeners();
  }

  void toggleShowAmbientClock() {
    showAmbientClock = !showAmbientClock;
    notifyListeners();
  }

  void setLedBrightness(double value) {
    ledBrightness = value.clamp(0.25, 1.0);
    notifyListeners();
  }

  void adjustLedBrightness(double delta) {
    ledBrightness = (ledBrightness + delta).clamp(0.25, 1.0);
    showToast('Brightness ${(ledBrightness * 100).round()}%');
    notifyListeners();
  }

  void setLedColorHex(String hex) {
    ledColorHex = hex;
    _persist();
    notifyListeners();
  }

  Future<void> _applyFullscreenSystemState() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      if (autoLandscape) {
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      }
      await WakelockPlus.toggle(enable: wakeLockActive);
    } catch (_) {}
  }

  Future<void> _restoreSystemState() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await WakelockPlus.disable();
    } catch (_) {}
  }

  void _startPixelShiftLoop() {
    _pixelShiftTimer?.cancel();
    if (!isFullscreen || !wakeLockActive) return;
    const shifts = [
      Offset.zero,
      Offset(2, 1),
      Offset(-2, 2),
      Offset(1, -2),
      Offset(-1, -1),
    ];
    _pixelShiftTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _pixelShiftIdx = (_pixelShiftIdx + 1) % shifts.length;
      pixelShift = shifts[_pixelShiftIdx];
      notifyListeners();
    });
  }

  void setTimerStyle(TimerStyle style) {
    timerStyle = style;
    timerRunning = false;
    timerEndTsMs = null;
    timerDoneAlert = false;
    unawaited(bgManager.timer.stop());
    stageIndex = 0;
    currentRound = 1;
    pausedRemainingMs = (style == TimerStyle.sequence
            ? (stages.isNotEmpty ? stages[0].durationSec : 60)
            : baseDurationSec) *
        1000;
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void setTimerLabel(String value) {
    timerLabel = value;
    _persist();
    notifyListeners();
  }

  void toggleTimer() {
    feedback.hapticLight();
    if (timerRunning) {
      final now = DateTime.now().millisecondsSinceEpoch;
      pausedRemainingMs = timerEndTsMs != null
          ? (timerEndTsMs! - now).clamp(0, 999999999)
          : pausedRemainingMs;
      timerRunning = false;
      timerEndTsMs = null;
      _lastTickSec = null;
      unawaited(bgManager.timer.pause(pausedRemainingMs));
    } else {
      var startMs = pausedRemainingMs;
      if (startMs <= 0) {
        stageIndex = 0;
        currentRound = 1;
        startMs = (timerStyle == TimerStyle.sequence
                ? (stages.isNotEmpty ? stages[0].durationSec : 60)
                : baseDurationSec) *
            1000;
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      timerDoneAlert = false;
      pausedRemainingMs = startMs;
      timerEndTsMs = now + startMs;
      tickNowMs = now;
      timerRunning = true;
      unawaited(bgManager.notifications.ensurePermission());
      unawaited(bgManager.timer.start(endTsMs: timerEndTsMs!, label: timerLabel));
      if (startMs == activeStageDurationSec * 1000 &&
          timerStyle == TimerStyle.sequence) {
        feedback.speakCue(
          '${sequenceRounds > 1 ? 'Round $currentRound. ' : ''}${activeStage.name}',
          voiceAnnounce,
        );
      }
    }
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void resetTimer() {
    feedback.hapticSelection();
    timerRunning = false;
    timerEndTsMs = null;
    timerDoneAlert = false;
    unawaited(bgManager.timer.stop());
    stageIndex = 0;
    currentRound = 1;
    _lastTickSec = null;
    final resetSec = timerStyle == TimerStyle.sequence
        ? (stages.isNotEmpty ? stages[0].durationSec : 60)
        : baseDurationSec;
    pausedRemainingMs = resetSec * 1000;
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void selectPreset(int sec, [String? label]) {
    feedback.hapticSelection();
    timerStyle = TimerStyle.single;
    timerRunning = false;
    timerEndTsMs = null;
    timerDoneAlert = false;
    unawaited(bgManager.timer.stop());
    baseDurationSec = sec;
    pausedRemainingMs = sec * 1000;
    if (label != null) timerLabel = label;
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void adjustMinutes(int deltaMin) {
    feedback.hapticSelection();
    final deltaMs = deltaMin * 60 * 1000;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (timerRunning && timerEndTsMs != null) {
      final nextEnd = (timerEndTsMs! + deltaMs).clamp(now + 1000, now + 359999000);
      timerEndTsMs = nextEnd;
      tickNowMs = now;
    } else {
      final nextMs = (pausedRemainingMs + deltaMs).clamp(5000, 359999000);
      pausedRemainingMs = nextMs;
      if (timerStyle == TimerStyle.single) {
        baseDurationSec = (nextMs / 1000.0).round();
        _persist();
      }
    }
    timerDoneAlert = false;
    notifyListeners();
  }

  void toggleRepeatLoop() {
    repeatLoop = !repeatLoop;
    feedback.hapticSelection();
    notifyListeners();
  }

  void snoozeFiveMin() {
    final now = DateTime.now().millisecondsSinceEpoch;
    const snoozeMs = 300 * 1000;
    timerDoneAlert = false;
    pausedRemainingMs = snoozeMs;
    timerEndTsMs = now + snoozeMs;
    tickNowMs = now;
    timerRunning = true;
    _ensureTicker();
    showToast('Snoozed +5m');
  }

  void dismissDoneAndLogHabit() {
    timerDoneAlert = false;
    feedback.hapticLight();
    showToast('Logged "$timerLabel" to Sutradhaar Habits');
  }

  void saveCurrentTimer() {
    final activeMs = timerRunning ? remainingMs : pausedRemainingMs;
    final sec = (activeMs / 1000.0).round() > 0
        ? (activeMs / 1000.0).round().clamp(5, 359999)
        : baseDurationSec;
    final cleanLabel =
        timerLabel.trim().isEmpty ? 'Custom Timer' : timerLabel.trim();
    final item = SavedTimerItem(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      label: cleanLabel,
      durationSec: sec,
    );
    savedTimers = [item, ...savedTimers.take(7)];
    _persist();
    showToast('Saved "$cleanLabel"');
  }

  void deleteSavedTimer(String id) {
    savedTimers = savedTimers.where((x) => x.id != id).toList();
    _persist();
    notifyListeners();
  }

  void selectStageIndex(int idx) {
    if (idx < 0 || idx >= stages.length) return;
    timerRunning = false;
    timerEndTsMs = null;
    stageIndex = idx;
    pausedRemainingMs = stages[idx].durationSec * 1000;
    _ensureTicker();
    notifyListeners();
  }

  void cycleSequenceRounds() {
    sequenceRounds = sequenceRounds >= 10 ? 1 : sequenceRounds + 1;
    feedback.hapticSelection();
    _persist();
    notifyListeners();
  }

  void toggleEditingStages() {
    editingStages = !editingStages;
    notifyListeners();
  }

  void addStage(String rawName, String rawMinutes) {
    final parsedMin = double.tryParse(rawMinutes) ?? 1.0;
    final mins = parsedMin < 0.25 ? 0.25 : parsedMin;
    final sec = (mins * 60).round();
    final name =
        rawName.trim().isEmpty ? 'Phase ${stages.length + 1}' : rawName.trim();
    stages = [
      ...stages,
      TimerStage(
        id: 'st_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        durationSec: sec,
      ),
    ];
    if (!timerRunning && timerStyle == TimerStyle.sequence) {
      stageIndex = 0;
      pausedRemainingMs = stages[0].durationSec * 1000;
    }
    _persist();
    notifyListeners();
  }

  void updateStageDuration(String id, int deltaSec) {
    stages = stages
        .map((st) => st.id == id
            ? st.copyWith(durationSec: (st.durationSec + deltaSec).clamp(15, 36000))
            : st)
        .toList();
    if (!timerRunning && timerStyle == TimerStyle.sequence && stages.isNotEmpty) {
      final cur = stages[stageIndex.clamp(0, stages.length - 1)];
      pausedRemainingMs = cur.durationSec * 1000;
    }
    _persist();
    notifyListeners();
  }

  void removeStage(String id) {
    if (stages.length <= 1) return;
    stages = stages.where((st) => st.id != id).toList();
    stageIndex = 0;
    if (!timerRunning && timerStyle == TimerStyle.sequence) {
      pausedRemainingMs = stages[0].durationSec * 1000;
    }
    _persist();
    notifyListeners();
  }

  void toggleStopwatch() {
    if (preStartCount > 0) {
      _preStartTimer?.cancel();
      preStartCount = 0;
      notifyListeners();
      return;
    }
    if (swRunning) {
      final now = DateTime.now().millisecondsSinceEpoch;
      swAccumulatedMs = swStartTsMs != null
          ? swAccumulatedMs + (now - swStartTsMs!).clamp(0, 999999999)
          : swAccumulatedMs;
      swStartTsMs = null;
      swRunning = false;
      unawaited(bgManager.stopwatch.pause(swAccumulatedMs));
      feedback.hapticLight();
      _ensureTicker();
      _persist();
      notifyListeners();
    } else if (preStartEnabled && elapsedMs == 0) {
      _startPreStartCountdown();
    } else {
      final now = DateTime.now().millisecondsSinceEpoch;
      swStartTsMs = now;
      tickNowMs = now;
      swRunning = true;
      unawaited(bgManager.notifications.ensurePermission());
      unawaited(bgManager.stopwatch.start(
        startTsMs: swStartTsMs!,
        accumulatedMs: swAccumulatedMs,
      ));
      feedback.hapticLight();
      _ensureTicker();
      _persist();
      notifyListeners();
    }
  }

  void _startPreStartCountdown() {
    _preStartTimer?.cancel();
    preStartCount = 3;
    feedback.playCountdownTick(muted);
    notifyListeners();

    _preStartTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (preStartCount <= 1) {
        t.cancel();
        preStartCount = 0;
        final now = DateTime.now().millisecondsSinceEpoch;
        swStartTsMs = now;
        tickNowMs = now;
        swRunning = true;
        feedback.playChime(muted, ChimeTone.digital);
        feedback.hapticMedium();
        _ensureTicker();
        notifyListeners();
      } else {
        preStartCount -= 1;
        feedback.playCountdownTick(muted);
        notifyListeners();
      }
    });
  }

  void recordLap() {
    if (!swRunning && elapsedMs == 0) return;
    final splitMs = elapsedMs;
    final lapMs = (splitMs - lastSplitMs).clamp(1, 999999999);
    final prevLapMs = laps.isNotEmpty ? laps.first.lapMs : lapMs;
    final deltaMs = lapMs - prevLapMs;
    final newLap = StopwatchLap(
      id: 'lap_${DateTime.now().millisecondsSinceEpoch}_${laps.length}',
      num: laps.length + 1,
      lapMs: lapMs,
      splitMs: splitMs,
      deltaMs: deltaMs,
    );
    laps = [newLap, ...laps];
    feedback.hapticLight();
    _persist();
    notifyListeners();
  }

  void updateLapNote(String id, String note) {
    laps = laps.map((l) => l.id == id ? l.copyWith(note: note) : l).toList();
    _persist();
    notifyListeners();
  }

  void setEditingLapId(String? id) {
    editingLapId = id;
    notifyListeners();
  }

  void resetStopwatch() {
    _preStartTimer?.cancel();
    preStartCount = 0;
    swRunning = false;
    swAccumulatedMs = 0;
    swStartTsMs = null;
    unawaited(bgManager.stopwatch.stop());
    laps = [];
    editingLapId = null;
    feedback.hapticSelection();
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void setLapView(LapViewMode view) {
    lapView = view;
    notifyListeners();
  }

  void togglePreStartEnabled() {
    preStartEnabled = !preStartEnabled;
    feedback.hapticSelection();
    notifyListeners();
  }

  void toggleEditingPace() {
    editingPace = !editingPace;
    notifyListeners();
  }

  void setTargetPaceSec(int sec) {
    targetPaceSec = sec;
    editingPace = false;
    _persist();
    notifyListeners();
  }

  String buildLapSummaryText({bool includeSplit = true}) {
    final ordered = laps.reversed.toList();
    final totalFormatted = TimeFormatters.formatStopwatch(elapsedMs).full;
    final lines = <String>[
      'Sutradhaar Stopwatch — Total $totalFormatted',
      ...ordered.map((l) {
        final numStr = l.num.toString().padLeft(2, '0');
        final noteStr = l.note.isNotEmpty ? ' [${l.note}]' : '';
        final lapStr = TimeFormatters.formatStopwatch(l.lapMs).full;
        if (!includeSplit) return 'Lap $numStr$noteStr: $lapStr';
        final splitStr = TimeFormatters.formatStopwatch(l.splitMs).full;
        return 'Lap $numStr$noteStr: $lapStr (Split $splitStr)';
      }),
    ];
    return lines.join('\n');
  }

  String buildLapCsvText() {
    final ordered = laps.reversed.toList();
    final rows = <String>[
      'Lap,Label,LapTime,SplitTime,DeltaMs',
      ...ordered.map((l) {
        final escaped = l.note.replaceAll('"', '""');
        final lapStr = TimeFormatters.formatStopwatch(l.lapMs).full;
        final splitStr = TimeFormatters.formatStopwatch(l.splitMs).full;
        return '${l.num},"$escaped",$lapStr,$splitStr,${l.deltaMs}';
      }),
    ];
    return rows.join('\n');
  }

  void _syncFromNativeBackground(Map<String, dynamic> bg) {
    final bgMode = bg['mode'] as String? ?? 'none';
    final bgRunning = bg['running'] as bool? ?? false;
    final now = DateTime.now().millisecondsSinceEpoch;
    tickNowMs = now;

    if (bgMode == 'timer') {
      timerRunning = bgRunning;
      if (bgRunning) {
        final endMs = (bg['timerEndMs'] as num?)?.toInt() ?? 0;
        if (endMs > now) {
          timerEndTsMs = endMs;
          pausedRemainingMs = endMs - now;
        } else {
          timerRunning = false;
          timerEndTsMs = null;
          pausedRemainingMs = 0;
          timerDoneAlert = true;
        }
      } else {
        timerEndTsMs = null;
        pausedRemainingMs = (bg['timerPausedRemMs'] as num?)?.toInt() ?? pausedRemainingMs;
      }
    } else if (bgMode == 'stopwatch') {
      swRunning = bgRunning;
      swAccumulatedMs = (bg['swAccumMs'] as num?)?.toInt() ?? swAccumulatedMs;
      swStartTsMs = bgRunning ? ((bg['swStartMs'] as num?)?.toInt() ?? now) : null;
    }
    _ensureTicker();
    notifyListeners();
  }

  @override
  void dispose() {
    bgManager.dispose();
    _ticker?.cancel();
    _toastTimer?.cancel();
    _pixelShiftTimer?.cancel();
    _preStartTimer?.cancel();
    feedback.dispose();
    super.dispose();
  }
}
