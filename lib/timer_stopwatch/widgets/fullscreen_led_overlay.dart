import 'package:flutter/material.dart';
import '../models/timer_models.dart';
import '../state/app_controller.dart';
import '../theme/sutradhaar_tokens.dart';
import 'app_icons.dart';
import 'scale_tap_button.dart';
import 'seven_segment_led.dart';

class FullscreenLedOverlay extends StatelessWidget {
  final AppController ctrl;

  const FullscreenLedOverlay({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPortraitViewport = size.height > size.width;
    final rotatePortraitToLandscape = ctrl.autoLandscape && isPortraitViewport;

    final ledDigits = _computeLedDigits();
    final activeLedColor =
        (ctrl.mode == AppMode.timer && ctrl.timerDoneAlert)
            ? const Color(0xFFF43F5E)
            : SutradhaarTokens.parseHexColor(ctrl.ledColorHex);

    final content = Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: SevenSegmentLedDisplay(
              hh: ledDigits.hh,
              mm: ledDigits.mm,
              ss: ledDigits.ss,
              cs: ledDigits.cs,
              showHours: ledDigits.showHours,
              activeColor: activeLedColor,
              brightness: ctrl.ledBrightness,
              pixelShift: ctrl.pixelShift,
              pulse: ctrl.mode == AppMode.timer && ctrl.timerDoneAlert,
              onSingleTap: ctrl.toggleFsControlsVisible,
              onDoubleTap: () {
                if (ctrl.mode == AppMode.timer) {
                  ctrl.toggleTimer();
                } else {
                  ctrl.toggleStopwatch();
                }
              },
              onSwipeHorizontal: (dir) {
                final next =
                    dir == 'left' ? AppMode.stopwatch : AppMode.timer;
                ctrl.setMode(next);
                ctrl.showToast(
                  next == AppMode.timer ? 'Timer LED' : 'Stopwatch LED',
                );
              },
              onBrightnessChange: ctrl.adjustLedBrightness,
            ),
          ),
          Positioned(
            top: 16,
            left: 20,
            right: 20,
            child: IgnorePointer(
              ignoring: !ctrl.fsControlsVisible,
              child: AnimatedOpacity(
                opacity: ctrl.fsControlsVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            (ctrl.mode == AppMode.timer
                                    ? ctrl.activeHeading
                                    : 'STOPWATCH')
                                .toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                          if (ctrl.mode == AppMode.timer && ctrl.timerRunning)
                            _DarkChip(
                              text:
                                  'Ends ${TimeFormatters.formatEndClock(ctrl.remainingMs)}',
                            ),
                          if (ctrl.mode == AppMode.stopwatch &&
                              ctrl.laps.isNotEmpty)
                            _DarkChip(
                              text:
                                  'Lap #${ctrl.laps.length}: ${TimeFormatters.formatStopwatch(ctrl.laps.first.lapMs).full}',
                            ),
                          if (ctrl.mode == AppMode.timer && ctrl.timerDoneAlert)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4C0519),
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: const Color(0xFF9F1239)),
                              ),
                              child: const Text(
                                'TIME UP',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFB7185),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (ctrl.showAmbientClock) ...[
                          _DarkChip(
                            text: TimeFormatters.formatClockTime(
                              DateTime.fromMillisecondsSinceEpoch(
                                ctrl.tickNowMs,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        ScaleTapButton(
                          onTap: () =>
                              Navigator.of(context, rootNavigator: true).pop(),
                          child: Container(
                            width: 36,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A0A),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF262626),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              AppGlyph.close,
                              size: 14,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: IgnorePointer(
              ignoring: !ctrl.fsControlsVisible,
              child: AnimatedOpacity(
                opacity: ctrl.fsControlsVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (ctrl.fsSettingsOpen) _buildSettingsPopover(context),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _LedControlButton(
                          glyph: (ctrl.mode == AppMode.timer
                                  ? ctrl.timerRunning
                                  : ctrl.swRunning)
                              ? AppGlyph.pause
                              : AppGlyph.play,
                          onTap: () {
                            if (ctrl.mode == AppMode.timer) {
                              ctrl.toggleTimer();
                            } else {
                              ctrl.toggleStopwatch();
                            }
                          },
                        ),
                        _LedControlButton(
                          glyph: AppGlyph.reset,
                          onTap: () {
                            if (ctrl.mode == AppMode.timer) {
                              ctrl.resetTimer();
                            } else {
                              ctrl.resetStopwatch();
                            }
                          },
                        ),
                        _LedControlButton(
                          glyph: AppGlyph.settings,
                          onTap: ctrl.toggleFsSettingsOpen,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.black,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        removeLeft: true,
        removeRight: true,
        child: SizedBox.expand(
          child: rotatePortraitToLandscape
              ? RotatedBox(quarterTurns: 1, child: content)
              : content,
        ),
      ),
    );
  }

  Widget _buildSettingsPopover(BuildContext context) {
    const swatches = [
      (hex: '#FFFFFF', label: 'Pure White'),
      (hex: '#10B981', label: 'Emerald'),
      (hex: '#F59E0B', label: 'Amber'),
      (hex: '#38BDF8', label: 'Cyan'),
      (hex: '#EF4444', label: 'Night Red'),
    ];

    return Container(
      width: 280,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF262626)),
        boxShadow: const [
          BoxShadow(color: Colors.black87, blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LED Display Options',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              InkWell(
                onTap: ctrl.toggleFsSettingsOpen,
                child: const AppIcon(
                  AppGlyph.close,
                  size: 14,
                  color: Color(0xFFA3A3A3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF262626)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _PopoverSegment(
                    label: 'Stopwatch',
                    active: ctrl.mode == AppMode.stopwatch,
                    onTap: () => ctrl.setMode(AppMode.stopwatch),
                  ),
                ),
                Expanded(
                  child: _PopoverSegment(
                    label: 'Timer',
                    active: ctrl.mode == AppMode.timer,
                    onTap: () => ctrl.setMode(AppMode.timer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (ctrl.mode == AppMode.timer)
            Row(
              children: [
                Expanded(
                  child: _DarkActionTile(
                    label: '-1m',
                    onTap: () => ctrl.adjustMinutes(-1),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _DarkActionTile(
                    label: '+1m',
                    onTap: () => ctrl.adjustMinutes(1),
                  ),
                ),
              ],
            )
          else
            _DarkActionTile(
              label: 'Record Lap (${ctrl.laps.length})',
              icon: AppGlyph.flag,
              iconColor: const Color(0xFF34D399),
              enabled: ctrl.swRunning || ctrl.elapsedMs > 0,
              onTap: () {
                ctrl.recordLap();
                ctrl.showToast('Lap #${ctrl.laps.length} recorded');
              },
            ),
          const SizedBox(height: 8),
          _DarkToggleRow(
            label: 'Auto-Landscape',
            icon: AppGlyph.rotate,
            enabled: ctrl.autoLandscape,
            onTap: ctrl.toggleAutoLandscape,
          ),
          const SizedBox(height: 6),
          _DarkToggleRow(
            label: 'Keep Screen Awake',
            enabled: ctrl.wakeLockActive,
            onTap: ctrl.toggleWakeLock,
          ),
          const SizedBox(height: 6),
          _DarkToggleRow(
            label: 'Ambient Wall Clock',
            enabled: ctrl.showAmbientClock,
            onTap: ctrl.toggleShowAmbientClock,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Brightness',
                style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3)),
              ),
              Row(
                children: [0.3, 0.65, 1.0].map((lvl) {
                  final selected = (ctrl.ledBrightness - lvl).abs() < 0.05;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: InkWell(
                      onTap: () => ctrl.setLedBrightness(lvl),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF262626)
                              : Colors.black,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF262626),
                          ),
                        ),
                        child: Text(
                          '${(lvl * 100).round()}%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : const Color(0xFFA3A3A3),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LED / Night Color',
                style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3)),
              ),
              Row(
                children: swatches.map((s) {
                  final active = ctrl.ledColorHex == s.hex;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: GestureDetector(
                      onTap: () => ctrl.setLedColorHex(s.hex),
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: SutradhaarTokens.parseHexColor(s.hex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active ? Colors.white : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ScaleTapButton(
            onTap: () => Navigator.of(context, rootNavigator: true).pop(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF171717),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(AppGlyph.minimize, size: 13, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Exit Fullscreen',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ({bool showHours, String hh, String mm, String ss, String cs})
      _computeLedDigits() {
    if (ctrl.mode == AppMode.timer) {
      final safeSec = ctrl.remainingWholeSec.clamp(0, 359999);
      final hrs = safeSec ~/ 3600;
      final mins = (safeSec % 3600) ~/ 60;
      final secs = safeSec % 60;
      final csVal = (ctrl.remainingMs % 1000) ~/ 10;
      return (
        showHours: hrs > 0 || safeSec >= 3600,
        hh: hrs.toString().padLeft(2, '0'),
        mm: mins.toString().padLeft(2, '0'),
        ss: secs.toString().padLeft(2, '0'),
        cs: csVal.toString().padLeft(2, '0'),
      );
    }

    final totalSec = ctrl.elapsedMs ~/ 1000;
    final hrs = totalSec ~/ 3600;
    final mins = (totalSec % 3600) ~/ 60;
    final secs = totalSec % 60;
    final csVal = (ctrl.elapsedMs % 1000) ~/ 10;
    return (
      showHours: hrs > 0,
      hh: hrs.toString().padLeft(2, '0'),
      mm: mins.toString().padLeft(2, '0'),
      ss: secs.toString().padLeft(2, '0'),
      cs: csVal.toString().padLeft(2, '0'),
    );
  }
}

class _DarkChip extends StatelessWidget {
  final String text;
  const _DarkChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF262626)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFFD4D4D4),
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _LedControlButton extends StatelessWidget {
  final AppGlyph glyph;
  final VoidCallback onTap;

  const _LedControlButton({required this.glyph, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ScaleTapButton(
      onTap: onTap,
      child: Container(
        width: 96,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF080808),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        alignment: Alignment.center,
        child: AppIcon(glyph, size: 16, color: Colors.white),
      ),
    );
  }
}

class _PopoverSegment extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PopoverSegment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF262626) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF737373),
          ),
        ),
      ),
    );
  }
}

class _DarkActionTile extends StatelessWidget {
  final String label;
  final AppGlyph? icon;
  final Color iconColor;
  final bool enabled;
  final VoidCallback onTap;

  const _DarkActionTile({
    required this.label,
    this.icon,
    this.iconColor = Colors.white,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF262626)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AppIcon(icon!, size: 13, color: iconColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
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
}

class _DarkToggleRow extends StatelessWidget {
  final String label;
  final AppGlyph? icon;
  final bool enabled;
  final VoidCallback onTap;

  const _DarkToggleRow({
    required this.label,
    this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  AppIcon(icon!, size: 13, color: const Color(0xFFA3A3A3)),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Text(
              enabled ? 'ON' : 'OFF',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: enabled
                    ? const Color(0xFF34D399)
                    : const Color(0xFF737373),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
