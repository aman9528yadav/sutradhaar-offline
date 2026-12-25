import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/timer_models.dart';
import '../state/app_controller.dart';
import '../theme/sutradhaar_tokens.dart';
import '../widgets/app_icons.dart';
import '../widgets/countdown_ring_painter.dart';
import '../widgets/fullscreen_led_overlay.dart';
import '../widgets/keypad_modal.dart';
import '../widgets/scale_tap_button.dart';

class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final TextEditingController _labelController;
  late final TextEditingController _stageNameController;
  late final TextEditingController _stageMinController;
  final Map<String, TextEditingController> _lapNoteControllers = {};
  late final AnimationController _pulseController;

  String _activeSheet = 'none';

  AppController get ctrl => widget.controller;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: ctrl.timerLabel);
    _stageNameController = TextEditingController();
    _stageMinController = TextEditingController(text: '5');
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.45,
      upperBound: 1.0,
      value: 1.0,
    )..repeat(reverse: true);
    ctrl.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (_labelController.text != ctrl.timerLabel &&
        !_labelController.selection.isValid) {
      _labelController.text = ctrl.timerLabel;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ctrl.removeListener(_handleControllerChanged);
    _labelController.dispose();
    _stageNameController.dispose();
    _stageMinController.dispose();
    for (final c in _lapNoteControllers.values) {
      c.dispose();
    }
    _pulseController.dispose();
    super.dispose();
  }

  TextEditingController _noteCtrlFor(StopwatchLap lap) {
    final existing = _lapNoteControllers[lap.id];
    if (existing != null) return existing;
    final created = TextEditingController(text: lap.note);
    _lapNoteControllers[lap.id] = created;
    return created;
  }

  Future<void> _openFullscreenLed() async {
    await ctrl.setFullscreen(true);
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => AnimatedBuilder(
          animation: ctrl,
          builder: (_, __) => FullscreenLedOverlay(ctrl: ctrl),
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
    if (ctrl.isFullscreen) {
      await ctrl.setFullscreen(false);
    }
  }

  Future<void> _openKeypad() async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => NumericTimerKeypadModal(
        tokens: SutradhaarTokens.fromBrightness(ctrl.darkMode),
        onApplySeconds: (sec) => ctrl.selectPreset(sec, ctrl.timerLabel),
      ),
    );
  }

  Future<void> _copyLaps() async {
    if (ctrl.laps.isEmpty && ctrl.elapsedMs == 0) return;
    final text = ctrl.buildLapSummaryText(includeSplit: true);
    try {
      await Clipboard.setData(ClipboardData(text: text));
      ctrl.showToast('Lap summary copied');
    } catch (_) {
      ctrl.showToast('Clipboard unavailable');
    }
  }

  Future<void> _exportCsv() async {
    if (ctrl.laps.isEmpty && ctrl.elapsedMs == 0) return;
    final csv = ctrl.buildLapCsvText();
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/sutradhaar-laps-${DateTime.now().millisecondsSinceEpoch}.csv',
      );
      await file.writeAsString(csv);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Sutradhaar Stopwatch Laps CSV',
      );
      ctrl.showToast('CSV exported');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: csv));
      ctrl.showToast('CSV copied to clipboard');
    }
  }

  Future<void> _shareLaps() async {
    if (ctrl.laps.isEmpty && ctrl.elapsedMs == 0) return;
    final text = ctrl.buildLapSummaryText(includeSplit: false);
    try {
      await Share.share(text, subject: 'Sutradhaar Stopwatch Laps');
    } catch (_) {
      await _copyLaps();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SutradhaarTokens.fromBrightness(ctrl.darkMode);

    return Scaffold(
      backgroundColor: t.pageBg,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Column(
                  children: [
                    _buildTopHeader(t),
                    if ((ctrl.mode == AppMode.stopwatch && ctrl.timerRunning) ||
                        (ctrl.mode == AppMode.timer && ctrl.swRunning))
                      _buildBackgroundIslandPill(t),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: ctrl.mode == AppMode.timer
                            ? _buildTimerModeView(t)
                            : _buildStopwatchModeView(t),
                      ),
                    ),
                    _buildBottomDock(t),
                  ],
                ),
              ),
            ),
          ),
          if (ctrl.toastMsg.isNotEmpty)
            Positioned(
              top: MediaQuery.of(context).padding.top + 56,
              left: 24,
              right: 24,
              child: Center(
                child: AnimatedOpacity(
                  opacity: ctrl.toastMsg.isNotEmpty ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: SutradhaarTokens.slate900,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Text(
                      ctrl.toastMsg,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          _buildActiveBottomSheet(t),
        ],
      ),
    );
  }

  Widget _buildTopHeader(SutradhaarTokens t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ScaleTapButton(
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                ctrl.showToast('Returning to Sutradhaar Hub');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: t.cardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(AppGlyph.arrowLeft, size: 14, color: t.accent),
                  const SizedBox(width: 6),
                  Text(
                    'Hub',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: t.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Timer & Stopwatch',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: t.textPrimary,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HeaderCircleButton(
                tokens: t,
                glyph: AppGlyph.expand,
                iconColor: t.accent,
                tooltip: 'LED Fullscreen',
                onTap: _openFullscreenLed,
              ),
              const SizedBox(width: 6),
              _HeaderCircleButton(
                tokens: t,
                glyph: ctrl.muted ? AppGlyph.volumeOff : AppGlyph.volumeOn,
                iconColor: ctrl.muted ? t.danger : t.accent,
                tooltip: ctrl.muted ? 'Unmute Chimes' : 'Mute Chimes',
                onTap: ctrl.toggleMuted,
              ),
              const SizedBox(width: 6),
              if (false)
                _HeaderCircleButton(
                  tokens: t,
                  glyph: ctrl.darkMode ? AppGlyph.sun : AppGlyph.moon,
                iconColor: ctrl.darkMode
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFF475569),
                tooltip: 'Toggle Theme',
                onTap: ctrl.toggleDarkMode,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundIslandPill(SutradhaarTokens t) {
    final swFmt = TimeFormatters.formatStopwatch(ctrl.elapsedMs);
    final label = ctrl.mode == AppMode.stopwatch
        ? '${ctrl.activeHeading}: ${TimeFormatters.formatCountdown(ctrl.remainingWholeSec)}'
        : 'Stopwatch: ${swFmt.full}';

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ScaleTapButton(
        onTap: () => ctrl.setMode(
          ctrl.mode == AppMode.timer ? AppMode.stopwatch : AppMode.timer,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: SutradhaarTokens.slate900,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _pulseController,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF34D399),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerModeView(SutradhaarTokens t) {
    final ringColor = ctrl.timerDoneAlert
        ? t.danger
        : ctrl.isLowTime
            ? const Color(0xFFF59E0B)
            : t.accent;

    return ListView(
      key: const ValueKey('timer_view'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: t.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactPill(
                    label: 'Single',
                    active: ctrl.timerStyle == TimerStyle.single,
                    accent: t.accent,
                    onAccent: t.onAccent,
                    inactiveColor: t.textSecondary,
                    onTap: () => ctrl.setTimerStyle(TimerStyle.single),
                  ),
                  _CompactPill(
                    label: 'Multi-Stage',
                    active: ctrl.timerStyle == TimerStyle.sequence,
                    accent: t.accent,
                    onAccent: t.onAccent,
                    inactiveColor: t.textSecondary,
                    onTap: () => ctrl.setTimerStyle(TimerStyle.sequence),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (ctrl.timerStyle == TimerStyle.sequence) ...[
              _UtilityChipButton(
                tokens: t,
                glyph: AppGlyph.layers,
                label:
                    'Stages (${ctrl.stageIndex + 1}/${ctrl.stages.length})',
                highlighted: true,
                onTap: () => setState(() => _activeSheet = 'stages'),
              ),
              const SizedBox(width: 6),
            ],
            _UtilityChipButton(
              tokens: t,
              glyph: AppGlyph.bookmark,
              label: 'Saved',
              onTap: () => setState(() => _activeSheet = 'saved'),
            ),
            const SizedBox(width: 6),
            _UtilityChipButton(
              tokens: t,
              glyph: AppGlyph.sliders,
              label: 'Chime',
              highlighted: ctrl.voiceAnnounce,
              onTap: () => setState(() => _activeSheet = 'options'),
            ),
          ],
        ),
        ),
        if (ctrl.timerStyle == TimerStyle.sequence) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: ctrl.stages.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                if (idx == ctrl.stages.length) {
                  return ScaleTapButton(
                    onTap: ctrl.cycleSequenceRounds,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ctrl.sequenceRounds > 1 ? t.accent : t.tileBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: ctrl.sequenceRounds > 1
                              ? t.accent
                              : t.tileBorder,
                        ),
                      ),
                      child: Text(
                        '${ctrl.sequenceRounds}x Rounds',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ctrl.sequenceRounds > 1
                              ? t.onAccent
                              : t.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  );
                }
                final st = ctrl.stages[idx];
                final active = idx == ctrl.stageIndex;
                return ScaleTapButton(
                  onTap: () => ctrl.selectStageIndex(idx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? t.accent : t.tileBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? t.accent : t.tileBorder,
                      ),
                    ),
                    child: Text(
                      '${st.name} • ${TimeFormatters.formatCountdown(st.durationSec)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: active ? t.onAccent : t.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: t.cardBorder),
            boxShadow: t.isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ctrl.timerStyle == TimerStyle.single
                        ? TextField(
                            controller: _labelController,
                            onChanged: ctrl.setTimerLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              border: InputBorder.none,
                              hintText: 'Timer Label',
                              hintStyle: TextStyle(color: t.textSecondary),
                            ),
                          )
                        : Text(
                            ctrl.activeHeading,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: t.accent,
                            ),
                          ),
                  ),
                  _MiniActionIcon(
                    tokens: t,
                    glyph: AppGlyph.keypad,
                    onTap: _openKeypad,
                  ),
                  const SizedBox(width: 6),
                  _MiniActionIcon(
                    tokens: t,
                    glyph: AppGlyph.expand,
                    onTap: _openFullscreenLed,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 236,
                height: 236,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CustomPaint(
                        painter: CountdownRingPainter(
                          progress: ctrl.progressFraction,
                          trackColor: t.ringTrack,
                          progressColor: ringColor,
                          strokeWidth: 12,
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: ctrl.timerRunning ? null : _openKeypad,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeTransition(
                            opacity: ctrl.timerDoneAlert
                                ? _pulseController
                                : const AlwaysStoppedAnimation(1.0),
                            child: Text(
                              TimeFormatters.formatCountdown(
                                ctrl.remainingWholeSec,
                              ),
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: ctrl.timerDoneAlert
                                    ? t.danger
                                    : t.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ctrl.timerRunning
                                ? 'Ends at ${TimeFormatters.formatEndClock(ctrl.remainingMs)}'
                                : ctrl.timerDoneAlert
                                    ? 'Completed!'
                                    : 'Tap digits to edit',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: t.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTapButton(
                    onTap: () => ctrl.adjustMinutes(-1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: t.tileBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.tileBorder),
                      ),
                      child: Text(
                        '-1m',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ScaleTapButton(
                    onTap: () => ctrl.adjustMinutes(1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: t.tileBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.tileBorder),
                      ),
                      child: Text(
                        '+1m',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (ctrl.timerDoneAlert) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: t.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.danger.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Timer Finished!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.danger,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ScaleTapButton(
                            onTap: ctrl.dismissDoneAndLogHabit,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: t.accent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    AppGlyph.check,
                                    size: 12,
                                    color: t.onAccent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Log Habit',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: t.onAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ScaleTapButton(
                            onTap: ctrl.snoozeFiveMin,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: t.danger,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Snooze +5m',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ScaleTapButton(
                onTap: ctrl.toggleTimer,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: ctrl.timerRunning
                        ? const Color(0xFFD97706)
                        : t.accent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        ctrl.timerRunning ? AppGlyph.pause : AppGlyph.play,
                        size: 16,
                        color: t.onAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ctrl.timerRunning
                            ? 'Pause'
                            : ctrl.pausedRemainingMs == 0
                                ? 'Restart'
                                : 'Start',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: t.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ScaleTapButton(
                onTap: ctrl.resetTimer,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: t.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        AppGlyph.reset,
                        size: 15,
                        color: t.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ScaleTapButton(
                onTap: ctrl.toggleRepeatLoop,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: ctrl.repeatLoop ? t.accent : t.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ctrl.repeatLoop ? t.accent : t.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        AppGlyph.repeat,
                        size: 15,
                        color: ctrl.repeatLoop ? t.onAccent : t.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Loop',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ctrl.repeatLoop ? t.onAccent : t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              for (final p in const [
                (sec: 60, chip: '1m', name: '1 Min Sprint'),
                (sec: 180, chip: '3m', name: 'Tea Steep'),
                (sec: 300, chip: '5m', name: 'Short Break'),
                (sec: 900, chip: '15m', name: 'Quick Review'),
                (sec: 1500, chip: '25m', name: 'Pomodoro Focus'),
                (sec: 3600, chip: '1h', name: 'Deep Session'),
              ]) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ScaleTapButton(
                    onTap: () => ctrl.selectPreset(p.sec, p.name),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: (ctrl.timerStyle == TimerStyle.single &&
                                ctrl.baseDurationSec == p.sec)
                            ? t.accent
                            : t.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (ctrl.timerStyle == TimerStyle.single &&
                                  ctrl.baseDurationSec == p.sec)
                              ? t.accent
                              : t.cardBorder,
                        ),
                      ),
                      child: Text(
                        p.chip,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: (ctrl.timerStyle == TimerStyle.single &&
                                  ctrl.baseDurationSec == p.sec)
                              ? t.onAccent
                              : t.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStopwatchModeView(SutradhaarTokens t) {
    final swFmt = TimeFormatters.formatStopwatch(ctrl.elapsedMs);
    final targetPaceMs = ctrl.targetPaceSec * 1000;
    final isBehindTarget = targetPaceMs > 0 && ctrl.liveLapMs > targetPaceMs;
    final stats = ctrl.lapStats;

    return ListView(
      key: const ValueKey('stopwatch_view'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SutradhaarTokens.slate900,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: SutradhaarTokens.slate800),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ctrl.preStartCount > 0
                        ? 'GET READY • ${ctrl.preStartCount}'
                        : 'CENTISECOND STOPWATCH',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: Color(0xFF34D399),
                    ),
                  ),
                  Row(
                    children: [
                      if (ctrl.targetPaceSec > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isBehindTarget
                                ? const Color(0x33F59E0B)
                                : const Color(0x3310B981),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isBehindTarget ? 'Behind Pace' : 'On Pace',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isBehindTarget
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFF6EE7B7),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      ScaleTapButton(
                        onTap: _openFullscreenLed,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const AppIcon(
                            AppGlyph.expand,
                            size: 14,
                            color: Color(0xFF6EE7B7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (ctrl.preStartCount > 0)
                FadeTransition(
                  opacity: _pulseController,
                  child: Text(
                    '${ctrl.preStartCount}',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFFBBF24),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      swFmt.main,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '.${swFmt.centis}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF34D399),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Lap #${ctrl.laps.length + 1}: ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFCBD5E1),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      children: [
                        TextSpan(
                          text: TimeFormatters.formatStopwatch(ctrl.liveLapMs)
                              .full,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6EE7B7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      ScaleTapButton(
                        onTap: ctrl.togglePreStartEnabled,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ctrl.preStartEnabled
                                ? const Color(0xFF10B981)
                                : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '3-2-1 Start',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: ctrl.preStartEnabled
                                  ? SutradhaarTokens.slate950
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ScaleTapButton(
                        onTap: ctrl.toggleEditingPace,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AppIcon(
                                AppGlyph.target,
                                size: 12,
                                color: Color(0xFF6EE7B7),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ctrl.targetPaceSec > 0
                                    ? 'Goal ${TimeFormatters.formatCountdown(ctrl.targetPaceSec)}'
                                    : 'Set Goal',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6EE7B7),
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (ctrl.editingPace) ...[
                const SizedBox(height: 10),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [0, 30, 45, 60, 90, 120].map((sec) {
                      final active = ctrl.targetPaceSec == sec;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ScaleTapButton(
                          onTap: () => ctrl.setTargetPaceSec(sec),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF10B981)
                                  : Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              sec == 0
                                  ? 'Off'
                                  : TimeFormatters.formatCountdown(sec),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? SutradhaarTokens.slate950
                                    : const Color(0xFFCBD5E1),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Opacity(
                opacity: (!ctrl.swRunning && ctrl.elapsedMs == 0) ? 0.4 : 1.0,
                child: ScaleTapButton(
                  onTap: (!ctrl.swRunning && ctrl.elapsedMs == 0)
                      ? null
                      : ctrl.recordLap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(AppGlyph.flag, size: 15, color: t.accent),
                        const SizedBox(width: 6),
                        Text(
                          'Lap',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ScaleTapButton(
                onTap: ctrl.toggleStopwatch,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: ctrl.preStartCount > 0
                        ? const Color(0xFFE11D48)
                        : ctrl.swRunning
                            ? const Color(0xFFD97706)
                            : t.accent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (ctrl.preStartCount > 0)
                        Text(
                          'Cancel (${ctrl.preStartCount})',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        )
                      else ...[
                        AppIcon(
                          ctrl.swRunning ? AppGlyph.pause : AppGlyph.play,
                          size: 15,
                          color: t.onAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          ctrl.swRunning
                              ? 'Pause'
                              : ctrl.elapsedMs > 0
                                  ? 'Resume'
                                  : 'Start',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Opacity(
                opacity: (ctrl.elapsedMs == 0 && ctrl.laps.isEmpty) ? 0.4 : 1.0,
                child: ScaleTapButton(
                  onTap: (ctrl.elapsedMs == 0 && ctrl.laps.isEmpty)
                      ? null
                      : ctrl.resetStopwatch,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(
                          AppGlyph.reset,
                          size: 15,
                          color: t.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: t.tileBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.tileBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactPill(
                    label: 'Lap & Split',
                    active: ctrl.lapView == LapViewMode.both,
                    accent: t.accent,
                    onAccent: t.onAccent,
                    inactiveColor: t.textSecondary,
                    onTap: () => ctrl.setLapView(LapViewMode.both),
                  ),
                  _CompactPill(
                    label: 'Lap',
                    active: ctrl.lapView == LapViewMode.lap,
                    accent: t.accent,
                    onAccent: t.onAccent,
                    inactiveColor: t.textSecondary,
                    onTap: () => ctrl.setLapView(LapViewMode.lap),
                  ),
                  _CompactPill(
                    label: 'Split',
                    active: ctrl.lapView == LapViewMode.split,
                    accent: t.accent,
                    onAccent: t.onAccent,
                    inactiveColor: t.textSecondary,
                    onTap: () => ctrl.setLapView(LapViewMode.split),
                  ),
                ],
              ),
            ),
            _UtilityChipButton(
              tokens: t,
              glyph: AppGlyph.share,
              label: 'Export',
              onTap: () => setState(() => _activeSheet = 'export'),
            ),
          ],
        ),
        if (ctrl.laps.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.cardBorder),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCell(
                        label: 'LAPS',
                        value: '${ctrl.laps.length}',
                        labelColor: t.textSecondary,
                        valueColor: t.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: _StatCell(
                        label: 'AVERAGE',
                        value:
                            TimeFormatters.formatStopwatch(stats.avgLapMs).full,
                        labelColor: t.textSecondary,
                        valueColor: t.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: _StatCell(
                        label: 'BEST LAP',
                        value: TimeFormatters.formatStopwatch(
                          ctrl.laps
                                  .firstWhere(
                                    (l) => l.id == stats.bestId,
                                    orElse: () => ctrl.laps.first,
                                  )
                                  .lapMs,
                        ).full,
                        labelColor: t.textSecondary,
                        valueColor: t.accent,
                      ),
                    ),
                  ],
                ),
                if (ctrl.laps.length > 1) ...[
                  const SizedBox(height: 8),
                  Divider(height: 1, color: t.cardBorder),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: ctrl.laps.reversed
                          .take(16)
                          .map((l) {
                            final maxLap = ctrl.laps
                                .map((x) => x.lapMs)
                                .reduce((a, b) => a > b ? a : b);
                            final denom = maxLap > targetPaceMs
                                ? maxLap
                                : (targetPaceMs > 0 ? targetPaceMs : 1);
                            final frac =
                                (l.lapMs / denom).clamp(0.18, 1.0);
                            final overGoal =
                                targetPaceMs > 0 && l.lapMs > targetPaceMs;
                            final barColor = l.id == stats.bestId
                                ? const Color(0xFF10B981)
                                : overGoal
                                    ? const Color(0xFFF59E0B)
                                    : l.id == stats.worstId
                                        ? const Color(0xFFFB7185)
                                        : t.textSecondary.withValues(alpha: 0.55);

                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 1.5),
                                child: FractionallySizedBox(
                                  heightFactor: frac,
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          })
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.cardBorder),
          ),
          child: ctrl.laps.isEmpty
              ? Container(
                  height: 88,
                  alignment: Alignment.center,
                  child: Text(
                    'Start the stopwatch and tap Lap to record splits.',
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                )
              : Column(
                  children: ctrl.laps.map((l) {
                    final isBest = l.id == stats.bestId;
                    final isWorst = l.id == stats.worstId;
                    final deltaSign = l.deltaMs >= 0 ? '+' : '-';
                    final deltaFmt =
                        TimeFormatters.formatStopwatch(l.deltaMs.abs()).full;
                    final isEditingNote = ctrl.editingLapId == l.id;
                    final noteCtrl = _noteCtrlFor(l);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: t.tileBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.tileBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'Lap ${l.num.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: t.textPrimary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      if (isBest)
                                        _BadgeTag(
                                          text: 'Best',
                                          bg: const Color(0x2610B981),
                                          fg: t.accent,
                                        ),
                                      if (isWorst)
                                        _BadgeTag(
                                          text: 'Slowest',
                                          bg: const Color(0x26F43F5E),
                                          fg: t.danger,
                                        ),
                                      if (targetPaceMs > 0 &&
                                          l.lapMs <= targetPaceMs)
                                        _BadgeTag(
                                          text: 'Goal',
                                          bg: const Color(0x260EA5E9),
                                          fg: const Color(0xFF0284C7),
                                        ),
                                      ScaleTapButton(
                                        onTap: () => ctrl.setEditingLapId(
                                          isEditingNote ? null : l.id,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.textSecondary
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AppIcon(
                                                AppGlyph.tag,
                                                size: 10,
                                                color: t.accent,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                l.note.isNotEmpty
                                                    ? l.note
                                                    : 'Tag',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: t.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (ctrl.laps.length > 1) ...[
                                      Text(
                                        '$deltaSign$deltaFmt',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: t.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    if (ctrl.lapView == LapViewMode.both ||
                                        ctrl.lapView == LapViewMode.lap) ...[
                                      Text(
                                        TimeFormatters.formatStopwatch(l.lapMs)
                                            .full,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: t.textPrimary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    if (ctrl.lapView == LapViewMode.both ||
                                        ctrl.lapView == LapViewMode.split)
                                      Text(
                                        TimeFormatters.formatStopwatch(
                                          l.splitMs,
                                        ).full,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: t.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            if (isEditingNote) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: noteCtrl,
                                      onChanged: (v) =>
                                          ctrl.updateLapNote(l.id, v),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: t.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: 'Sprint, Warmup, Set 1',
                                        hintStyle: TextStyle(
                                          fontSize: 11,
                                          color: t.textSecondary,
                                        ),
                                        filled: true,
                                        fillColor: t.cardBg,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide:
                                              BorderSide(color: t.cardBorder),
                                        ),
                                      ),
                                    ),
                                  ),
                                  for (final quickTag in const [
                                    'Sprint',
                                    'Set',
                                    'Kick',
                                  ]) ...[
                                    const SizedBox(width: 4),
                                    ScaleTapButton(
                                      onTap: () {
                                        noteCtrl.text = quickTag;
                                        ctrl.updateLapNote(l.id, quickTag);
                                        ctrl.setEditingLapId(null);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.textSecondary
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          quickTag,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: t.accent,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildBottomDock(SutradhaarTokens t) {
    final timerBgRunning = ctrl.mode == AppMode.stopwatch && ctrl.timerRunning;
    final swBgRunning = ctrl.mode == AppMode.timer && ctrl.swRunning;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.switcherBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: ScaleTapButton(
              onTap: () => ctrl.setMode(AppMode.timer),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: ctrl.mode == AppMode.timer
                      ? t.accent
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcon(
                      AppGlyph.clock,
                      size: 15,
                      color: ctrl.mode == AppMode.timer
                          ? t.onAccent
                          : t.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Timer',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ctrl.mode == AppMode.timer
                            ? t.onAccent
                            : t.textSecondary,
                      ),
                    ),
                    if (timerBgRunning) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF34D399),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ScaleTapButton(
              onTap: () => ctrl.setMode(AppMode.stopwatch),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: ctrl.mode == AppMode.stopwatch
                      ? t.accent
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcon(
                      AppGlyph.stopwatch,
                      size: 15,
                      color: ctrl.mode == AppMode.stopwatch
                          ? t.onAccent
                          : t.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Stopwatch',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ctrl.mode == AppMode.stopwatch
                            ? t.onAccent
                            : t.textSecondary,
                      ),
                    ),
                    if (swBgRunning) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF34D399),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBottomSheet(SutradhaarTokens t) {
    if (_activeSheet == 'none') return const SizedBox.shrink();

    void closeSheet() => setState(() => _activeSheet = 'none');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: closeSheet,
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onTap: () {},
          child: Container(
            constraints: const BoxConstraints(maxWidth: 448, maxHeight: 540),
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              20 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: t.cardBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(top: BorderSide(color: t.cardBorder)),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: _sheetBody(t, closeSheet),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetBody(SutradhaarTokens t, VoidCallback closeSheet) {
    switch (_activeSheet) {
      case 'options':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(t, 'Chime & Voice Cues', closeSheet),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Voice Announcements',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                ScaleTapButton(
                  onTap: ctrl.toggleVoiceAnnounce,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: ctrl.voiceAnnounce ? t.accent : t.tileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: ctrl.voiceAnnounce ? t.accent : t.tileBorder,
                      ),
                    ),
                    child: Text(
                      ctrl.voiceAnnounce ? 'Voice ON' : 'Voice OFF',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color:
                            ctrl.voiceAnnounce ? t.onAccent : t.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Chime Tone',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: ChimeTone.values.map((tone) {
                final selected = ctrl.chimeTone == tone;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: tone == ChimeTone.marimba ? 0 : 8,
                    ),
                    child: ScaleTapButton(
                      onTap: () => ctrl.setChimeTone(tone),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? t.accent : t.tileBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? t.accent : t.tileBorder,
                          ),
                        ),
                        child: Text(
                          tone.name[0].toUpperCase() + tone.name.substring(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected ? t.onAccent : t.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 'stages':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(t, 'Multi-Stage Sequence', closeSheet),
            const SizedBox(height: 10),
            for (final st in ctrl.stages)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: t.tileBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.tileBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          st.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ),
                      ScaleTapButton(
                        onTap: () => ctrl.updateStageDuration(st.id, -30),
                        child: _StepMiniBtn(tokens: t, text: '-30s'),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 58,
                        child: Text(
                          TimeFormatters.formatCountdown(st.durationSec),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ScaleTapButton(
                        onTap: () => ctrl.updateStageDuration(st.id, 30),
                        child: _StepMiniBtn(tokens: t, text: '+30s'),
                      ),
                      if (ctrl.stages.length > 1) ...[
                        const SizedBox(width: 6),
                        ScaleTapButton(
                          onTap: () => ctrl.removeStage(st.id),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: AppIcon(
                              AppGlyph.trash,
                              size: 14,
                              color: t.danger,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stageNameController,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Phase name',
                      hintStyle:
                          TextStyle(fontSize: 12, color: t.textSecondary),
                      filled: true,
                      fillColor: t.tileBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: t.tileBorder),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 58,
                  child: TextField(
                    controller: _stageMinController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: t.tileBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 9,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: t.tileBorder),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'min',
                  style: TextStyle(fontSize: 11, color: t.textSecondary),
                ),
                const SizedBox(width: 6),
                ScaleTapButton(
                  onTap: () {
                    ctrl.addStage(
                      _stageNameController.text,
                      _stageMinController.text,
                    );
                    _stageNameController.clear();
                    _stageMinController.text = '5';
                  },
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: t.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: AppIcon(
                      AppGlyph.plus,
                      size: 14,
                      color: t.onAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case 'saved':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(t, 'Saved Timers', closeSheet),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ScaleTapButton(
                onTap: ctrl.saveCurrentTimer,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(AppGlyph.bookmark, size: 13, color: t.accent),
                    const SizedBox(width: 4),
                    Text(
                      'Save Current',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final item in ctrl.savedTimers)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: t.tileBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.tileBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            ctrl.selectPreset(item.durationSec, item.label);
                            _labelController.text = item.label;
                            closeSheet();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                TimeFormatters.formatCountdown(
                                  item.durationSec,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.accent,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ScaleTapButton(
                        onTap: () => ctrl.deleteSavedTimer(item.id),
                        child: AppIcon(
                          AppGlyph.trash,
                          size: 14,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );

      case 'export':
      default:
        final disabled = ctrl.laps.isEmpty && ctrl.elapsedMs == 0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(t, 'Export Stopwatch Laps', closeSheet),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SheetActionCard(
                    tokens: t,
                    glyph: AppGlyph.copy,
                    label: 'Copy',
                    disabled: disabled,
                    onTap: () {
                      closeSheet();
                      _copyLaps();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SheetActionCard(
                    tokens: t,
                    glyph: AppGlyph.download,
                    label: 'CSV',
                    disabled: disabled,
                    onTap: () {
                      closeSheet();
                      _exportCsv();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SheetActionCard(
                    tokens: t,
                    glyph: AppGlyph.share,
                    label: 'Share',
                    disabled: disabled,
                    onTap: () {
                      closeSheet();
                      _shareLaps();
                    },
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _sheetHeader(
    SutradhaarTokens t,
    String title,
    VoidCallback closeSheet,
  ) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: t.textSecondary.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: t.textPrimary,
              ),
            ),
            InkWell(
              onTap: closeSheet,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: AppIcon(
                  AppGlyph.close,
                  size: 16,
                  color: t.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final SutradhaarTokens tokens;
  final AppGlyph glyph;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderCircleButton({
    required this.tokens,
    required this.glyph,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokens.cardBg,
          shape: BoxShape.circle,
          border: Border.all(color: tokens.cardBorder),
        ),
        child: AppIcon(glyph, size: 14, color: iconColor),
      ),
    );
  }
}

class _CompactPill extends StatelessWidget {
  final String label;
  final bool active;
  final Color accent;
  final Color onAccent;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _CompactPill({
    required this.label,
    required this.active,
    required this.accent,
    required this.onAccent,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? onAccent : inactiveColor,
          ),
        ),
      ),
    );
  }
}

class _UtilityChipButton extends StatelessWidget {
  final SutradhaarTokens tokens;
  final AppGlyph glyph;
  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  const _UtilityChipButton({
    required this.tokens,
    required this.glyph,
    required this.label,
    this.highlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: highlighted ? tokens.accent : tokens.cardBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: highlighted ? tokens.accent : tokens.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              glyph,
              size: 12,
              color: highlighted ? tokens.onAccent : tokens.accent,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: highlighted ? tokens.onAccent : tokens.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniActionIcon extends StatelessWidget {
  final SutradhaarTokens tokens;
  final AppGlyph glyph;
  final VoidCallback onTap;

  const _MiniActionIcon({
    required this.tokens,
    required this.glyph,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: tokens.tileBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokens.tileBorder),
        ),
        child: AppIcon(glyph, size: 14, color: tokens.accent),
      ),
    );
  }
}

class _StepMiniBtn extends StatelessWidget {
  final SutradhaarTokens tokens;
  final String text;

  const _StepMiniBtn({required this.tokens, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tokens.cardBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tokens.tileBorder),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SheetActionCard extends StatelessWidget {
  final SutradhaarTokens tokens;
  final AppGlyph glyph;
  final String label;
  final bool disabled;
  final VoidCallback onTap;

  const _SheetActionCard({
    required this.tokens,
    required this.glyph,
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.4 : 1.0,
      child: ScaleTapButton(
        onTap: disabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: tokens.tileBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tokens.tileBorder),
          ),
          child: Column(
            children: [
              AppIcon(glyph, size: 16, color: tokens.accent),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  const _StatCell({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _BadgeTag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _BadgeTag({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
