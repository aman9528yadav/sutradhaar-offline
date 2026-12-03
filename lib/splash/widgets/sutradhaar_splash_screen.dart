import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import '../theme/sutradhaar_tokens.dart';
import '../utils/feedback_helper.dart';
import 'sutradhaar_painters.dart';

/// Custom piecewise curve matching `initProgressFill`:
/// 0% -> 0.0, 45% -> 0.68, 100% -> 1.0 with smooth cubic easing.
class _InitProgressCurve extends Curve {
  const _InitProgressCurve();

  @override
  double transformInternal(double t) {
    if (t <= 0.45) {
      final double local = Curves.easeOutCubic.transform(t / 0.45);
      return local * 0.68;
    }
    final double local = Curves.easeInOutCubic.transform((t - 0.45) / 0.55);
    return 0.68 + local * 0.32;
  }
}

/// Custom piecewise curve matching `logoPieceCenterSnap`:
/// 0% -> 0.0, 75% -> 1.05, 100% -> 1.0.
class _CenterSnapCurve extends Curve {
  const _CenterSnapCurve();

  @override
  double transformInternal(double t) {
    if (t <= 0.75) {
      final double local = const Cubic(0.2, 0.9, 0.3, 1.0).transform(t / 0.75);
      return local * 1.05;
    }
    final double local = Curves.easeInOut.transform((t - 0.75) / 0.25);
    return 1.05 - local * 0.05;
  }
}

/// Custom piecewise curve matching `caliperDetentIn`:
/// 0% -> 0.0 (start offset), 75% -> 1.08 (slight overshoot), 100% -> 1.0 (settled).
class _CaliperDetentCurve extends Curve {
  const _CaliperDetentCurve();

  @override
  double transformInternal(double t) {
    if (t <= 0.75) {
      final double local = const Cubic(0.2, 0.9, 0.3, 1.0).transform(t / 0.75);
      return local * 1.08;
    }
    final double local = Curves.easeOut.transform((t - 0.75) / 0.25);
    return 1.08 - local * 0.08;
  }
}

/// Exact 1:1 Flutter implementation of the Sutradhaar Splash Screen.
class SutradhaarSplashScreen extends StatefulWidget {
  const SutradhaarSplashScreen({
    super.key,
    this.speedMultiplier = SutradhaarTokens.defaultSpeedMultiplier,
    this.onReplay,
    this.isDark = false,
    this.nextBuilder,
  });

  final double speedMultiplier;
  final VoidCallback? onReplay;
  final bool isDark;
  final WidgetBuilder? nextBuilder;

  @override
  State<SutradhaarSplashScreen> createState() => _SutradhaarSplashScreenState();
}

class _SutradhaarSplashScreenState extends State<SutradhaarSplashScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _vernierLoopController;
  late final AnimationController _auraLoopController;
  late final AnimationController _introController;

  late final Animation<double> _vernierSine;
  late final Animation<double> _auraSine;

  late final Animation<double> _needleX;
  late final Animation<double> _needleOpacity;

  late final Animation<double> _logoTopOpacity;
  late final Animation<Offset> _logoTopOffset;
  late final Animation<double> _logoTopScale;

  late final Animation<double> _logoBottomOpacity;
  late final Animation<Offset> _logoBottomOffset;
  late final Animation<double> _logoBottomScale;

  late final Animation<double> _logoCenterOpacity;
  late final Animation<double> _logoCenterScaleX;

  late final Animation<double> _titleDetent;
  late final Animation<double> _delayedDetent;
  late final Animation<double> _progressScaleX;

  final FocusNode _keyboardFocusNode = FocusNode(
    debugLabel: 'SutradhaarSplashFocus',
  );

  double get _effectiveScale =>
      widget.speedMultiplier <= 0 ? SutradhaarTokens.defaultSpeedMultiplier : widget.speedMultiplier;

  Duration _scaledMs(int baseMs) =>
      Duration(milliseconds: (baseMs / _effectiveScale).round());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (widget.nextBuilder != null) {
      _navTimer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: widget.nextBuilder!),
        );
      });
    }

    // Continuous repeating animations:
    // vernierSweep: 3400ms base -> 6800ms at 0.5x
    _vernierLoopController = AnimationController(
      vsync: this,
      duration: _scaledMs(3400),
    )..repeat();
    _vernierSine = CurvedAnimation(
      parent: _vernierLoopController,
      curve: Curves.easeInOut,
    );

    // ambientAuraPulse: 3600ms base -> 7200ms at 0.5x
    _auraLoopController = AnimationController(
      vsync: this,
      duration: _scaledMs(3600),
    )..repeat();
    _auraSine = CurvedAnimation(
      parent: _auraLoopController,
      curve: Curves.easeInOut,
    );

    // Master one-shot entrance timeline spanning total delay + duration:
    // Latest finish is progress bar: 200ms delay + 1600ms duration = 1800ms base (3600ms @ 0.5x).
    const int totalBaseMs = 1800;
    _introController = AnimationController(
      vsync: this,
      duration: _scaledMs(totalBaseMs),
    );

    // 1. laserNeedleZero: 1100ms duration, 0ms delay
    final double needleEnd = (1100 / totalBaseMs).clamp(0.0, 1.0);
    _needleOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 80,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(0.0, needleEnd),
      ),
    );

    _needleX = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: -84.0, end: 10.0)
            .chain(CurveTween(curve: const Cubic(0.22, 1.0, 0.36, 1.0))),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 10.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(0.0, needleEnd),
      ),
    );

    // 2. logoPieceTopIn: delay 80ms, duration 620ms
    final double topBegin = (80 / totalBaseMs).clamp(0.0, 1.0);
    final double topEnd = ((80 + 620) / totalBaseMs).clamp(topBegin, 1.0);
    final CurvedAnimation topInterval = CurvedAnimation(
      parent: _introController,
      curve: Interval(topBegin, topEnd, curve: const Cubic(0.2, 0.9, 0.3, 1.0)),
    );
    _logoTopOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(topInterval);
    _logoTopOffset = Tween<Offset>(
      begin: const Offset(16.0, -14.0),
      end: Offset.zero,
    ).animate(topInterval);
    _logoTopScale = Tween<double>(begin: 0.92, end: 1.0).animate(topInterval);

    // 3. logoPieceBottomIn: delay 140ms, duration 620ms
    final double bottomBegin = (140 / totalBaseMs).clamp(0.0, 1.0);
    final double bottomEnd = ((140 + 620) / totalBaseMs).clamp(bottomBegin, 1.0);
    final CurvedAnimation bottomInterval = CurvedAnimation(
      parent: _introController,
      curve: Interval(
        bottomBegin,
        bottomEnd,
        curve: const Cubic(0.2, 0.9, 0.3, 1.0),
      ),
    );
    _logoBottomOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(bottomInterval);
    _logoBottomOffset = Tween<Offset>(
      begin: const Offset(-16.0, 14.0),
      end: Offset.zero,
    ).animate(bottomInterval);
    _logoBottomScale = Tween<double>(begin: 0.92, end: 1.0).animate(bottomInterval);

    // 4. logoPieceCenterSnap: delay 280ms, duration 500ms
    final double centerBegin = (280 / totalBaseMs).clamp(0.0, 1.0);
    final double centerEnd = ((280 + 500) / totalBaseMs).clamp(centerBegin, 1.0);
    final CurvedAnimation centerInterval = CurvedAnimation(
      parent: _introController,
      curve: Interval(centerBegin, centerEnd, curve: const _CenterSnapCurve()),
    );
    _logoCenterOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(centerBegin, centerEnd, curve: Curves.easeOut),
      ),
    );
    _logoCenterScaleX = Tween<double>(begin: 0.35, end: 1.0).animate(centerInterval);

    // 5. caliperDetentIn (Title): delay 0ms, duration 680ms
    final double titleEnd = (680 / totalBaseMs).clamp(0.0, 1.0);
    _titleDetent = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(0.0, titleEnd, curve: const _CaliperDetentCurve()),
      ),
    );

    // 6. caliperDetentInDelay (Tagline & Bottom Credits): delay 220ms, duration 800ms
    final double delayBegin = (220 / totalBaseMs).clamp(0.0, 1.0);
    final double delayEnd = ((220 + 800) / totalBaseMs).clamp(delayBegin, 1.0);
    _delayedDetent = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(delayBegin, delayEnd, curve: const _CaliperDetentCurve()),
      ),
    );

    // 7. initProgressFill: delay 200ms, duration 1600ms
    final double progBegin = (200 / totalBaseMs).clamp(0.0, 1.0);
    final double progEnd = 1.0;
    _progressScaleX = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Interval(progBegin, progEnd, curve: const _InitProgressCurve()),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      FlutterNativeSplash.remove();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        _introController.forward(from: 0.0);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _introController.forward(from: 0.0);
      if (!_vernierLoopController.isAnimating) {
        _vernierLoopController.repeat();
      }
      if (!_auraLoopController.isAnimating) {
        _auraLoopController.repeat();
      }
    }
  }

  @override
  void didUpdateWidget(covariant SutradhaarSplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speedMultiplier != widget.speedMultiplier) {
      _vernierLoopController.duration = _scaledMs(3400);
      _auraLoopController.duration = _scaledMs(3600);
      _introController.duration = _scaledMs(1800);
      _vernierLoopController.repeat();
      _auraLoopController.repeat();
      _replayIntro();
    }
  }

  void _replayIntro() {
    FeedbackHelper.triggerReplayFeedback();
    _introController.forward(from: 0.0);
    widget.onReplay?.call();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.keyR ||
          event.logicalKey == LogicalKeyboardKey.enter) {
        _replayIntro();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Timer? _navTimer;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _navTimer?.cancel();
    _vernierLoopController.dispose();
    _auraLoopController.dispose();
    _introController.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Widget _buildDetentWrapper({
    required Animation<double> progress,
    required Widget child,
  }) {
    final double dy =
        14.0 * (1.0 - progress.value) - 2.0 * math.max(0.0, progress.value - 1.0) * 12.5;
    final double scale =
        0.97 + 0.03 * progress.value + 0.01 * math.max(0.0, progress.value - 1.0) * 12.5;
    final double opacity = (progress.value / 0.75).clamp(0.0, 1.0);

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Transform.scale(
          scale: scale,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _replayIntro,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: widget.isDark
                  ? const <Color>[
                      Color(0xFF0F0E0D),
                      Color(0xFF171513),
                      Color(0xFF211C17),
                    ]
                  : const <Color>[
                      SutradhaarTokens.surfaceTop,
                      SutradhaarTokens.surfaceMid,
                      SutradhaarTokens.surfaceBottom,
                    ],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: <Widget>[
              // 1. Subtle Precision Blueprint Dot Matrix
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: BlueprintDotGridPainter(),
                  ),
                ),
              ),

              // 2. Ambient Warm Radial Spotlight Behind Logo
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _auraSine,
                      builder: (BuildContext context, Widget? child) {
                        if (disableAnimations) {
                          return Opacity(
                            opacity: 0.75,
                            child: child,
                          );
                        }
                        final double wave = 0.5 - 0.5 * math.cos(_auraSine.value * math.pi * 2);
                        final double opacity = 0.55 + wave * 0.35; // 0.55 to 0.90
                        final double scale = 0.96 + wave * 0.10; // 0.96 to 1.06

                        return Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: scale,
                            child: child,
                          ),
                        );
                      },
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 48.0, sigmaY: 48.0),
                        child: Container(
                          width: 320,
                          height: 320,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: SutradhaarTokens.ambientAmberGlow,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Foreground Content (Vernier Ruler, Centerpiece Logo/Title, Bottom Credits)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      // Top Vernier Calibration Ruler (2026 & 2027 centered under laser needle)
                      SizedBox(
                        width: 384,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            SizedBox(
                              height: 36,
                              width: double.infinity,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: <Widget>[
                                  // Sweeping Caliper Ticks (-16px .. +16px .. -16px)
                                  AnimatedBuilder(
                                    animation: _vernierSine,
                                    builder: (BuildContext context, Widget? child) {
                                      if (disableAnimations) {
                                        return Opacity(opacity: 1.0, child: child);
                                      }
                                      final double pingPong =
                                          0.5 - 0.5 * math.cos(_vernierSine.value * math.pi * 2);
                                      final double dx = -16.0 + pingPong * 32.0;
                                      final double tickOpacity = 0.45 + pingPong * 0.55;

                                      return Opacity(
                                        opacity: tickOpacity.clamp(0.0, 1.0),
                                        child: Transform.translate(
                                          offset: Offset(dx, 0),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: List<Widget>.generate(37, (int idx) {
                                        final bool isMajor = idx % 6 == 0;
                                        final bool isMid = idx % 3 == 0 && !isMajor;
                                        final double height = isMajor
                                            ? 20.0
                                            : (isMid ? 14.0 : 8.0);
                                        final Color color = isMajor
                                            ? SutradhaarTokens.tickMajor
                                            : (isMid
                                                ? SutradhaarTokens.tickMid
                                                : SutradhaarTokens.tickMinor);

                                        return Container(
                                          width: 1.5,
                                          height: height,
                                          margin: EdgeInsets.only(
                                            right: idx == 36 ? 0 : 6.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),

                                  // Glowing Precision Laser Needle
                                  AnimatedBuilder(
                                    animation: _introController,
                                    builder: (BuildContext context, Widget? child) {
                                      if (disableAnimations) {
                                        return child!;
                                      }
                                      return Opacity(
                                        opacity: _needleOpacity.value.clamp(0.0, 1.0),
                                        child: Transform.translate(
                                          offset: Offset(_needleX.value, 0),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 2.0,
                                      height: 36.0,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: <Color>[
                                            SutradhaarTokens.laserTop,
                                            SutradhaarTokens.laserMid,
                                            Color(0x00F59E0B),
                                          ],
                                        ),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: SutradhaarTokens.laserGlow,
                                            blurRadius: 8.0,
                                            spreadRadius: 0.5,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Year Scale Markers (2026 & 2027 highlighted in center)
                            Container(
                              width: 290,
                              margin: const EdgeInsets.only(top: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: SutradhaarTokens.yearMarkers.map((int yr) {
                                  final bool isCenter = yr == 2026 || yr == 2027;
                                  return Container(
                                    padding: isCenter
                                        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 1)
                                        : EdgeInsets.zero,
                                    decoration: isCenter
                                        ? BoxDecoration(
                                            color: SutradhaarTokens.yearHighlightBg,
                                            borderRadius: BorderRadius.circular(4),
                                          )
                                        : null,
                                    child: Text(
                                      '$yr',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 9,
                                        letterSpacing: -0.2,
                                        fontWeight: isCenter
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isCenter
                                            ? SutradhaarTokens.accentOrange
                                            : SutradhaarTokens.yearMuted,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Centerpiece: 3-Piece Assembling Logo, Title, Tagline & Progress Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // 124x124 Logo with drop shadow
                            Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: const BoxDecoration(
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x2418181B),
                                    blurRadius: 20,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: AnimatedBuilder(
                                animation: _introController,
                                builder: (BuildContext context, Widget? _) {
                                  if (disableAnimations) {
                                    return const SizedBox(
                                      width: 124,
                                      height: 124,
                                      child: CustomPaint(
                                        painter: SutradhaarLogoPainter(
                                          topOpacity: 1.0,
                                          topOffset: Offset.zero,
                                          topScale: 1.0,
                                          bottomOpacity: 1.0,
                                          bottomOffset: Offset.zero,
                                          bottomScale: 1.0,
                                          centerOpacity: 1.0,
                                          centerScaleX: 1.0,
                                        ),
                                      ),
                                    );
                                  }

                                  return SizedBox(
                                    width: 124,
                                    height: 124,
                                    child: CustomPaint(
                                      painter: SutradhaarLogoPainter(
                                        topOpacity: _logoTopOpacity.value,
                                        topOffset: _logoTopOffset.value,
                                        topScale: _logoTopScale.value,
                                        bottomOpacity: _logoBottomOpacity.value,
                                        bottomOffset: _logoBottomOffset.value,
                                        bottomScale: _logoBottomScale.value,
                                        centerOpacity: _logoCenterOpacity.value,
                                        centerScaleX: _logoCenterScaleX.value,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            // Title: Sutradhaar
                            AnimatedBuilder(
                              animation: _introController,
                              builder: (BuildContext context, Widget? child) {
                                if (disableAnimations) return child!;
                                return _buildDetentWrapper(
                                  progress: _titleDetent,
                                  child: child!,
                                );
                              },
                              child: Text(
                                'Sutradhaar',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 36,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.7,
                                  color: widget.isDark
                                      ? const Color(0xFFF4F4F5)
                                      : SutradhaarTokens.inkPrimary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Tagline
                            AnimatedBuilder(
                              animation: _introController,
                              builder: (BuildContext context, Widget? child) {
                                if (disableAnimations) return child!;
                                return _buildDetentWrapper(
                                  progress: _delayedDetent,
                                  child: child!,
                                );
                              },
                              child: Text(
                                'Every essential pocket tool in one place',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: widget.isDark
                                      ? const Color(0xFFA1A1AA)
                                      : SutradhaarTokens.inkSecondary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Razor-Thin Initialization Progress Bar (176px x 2.5px)
                            Container(
                              width: 176,
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: SutradhaarTokens.progressTrack,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: AnimatedBuilder(
                                animation: _introController,
                                builder: (BuildContext context, Widget? child) {
                                  final double scaleX = disableAnimations
                                      ? 1.0
                                      : _progressScaleX.value.clamp(0.0, 1.0);
                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: scaleX == 0 ? 0.001 : scaleX,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 2.5,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(
                                      colors: <Color>[
                                        SutradhaarTokens.logoTopOrange,
                                        SutradhaarTokens.logoBottomGold,
                                        SutradhaarTokens.logoTopOrange,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom Credits: Elevated Creator Badge + Made in India
                      AnimatedBuilder(
                        animation: _introController,
                        builder: (BuildContext context, Widget? child) {
                          if (disableAnimations) return child!;
                          return _buildDetentWrapper(
                            progress: _delayedDetent,
                            child: child!,
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    SutradhaarTokens.badgeAmberTint,
                                    SutradhaarTokens.badgeOrangeTint,
                                    SutradhaarTokens.badgeAmberTint,
                                  ],
                                ),
                                border: Border.all(
                                  color: SutradhaarTokens.badgeBorder,
                                  width: 1,
                                ),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                    color: widget.isDark
                                      ? const Color(0xFFF4F4F5)
                                      : SutradhaarTokens.inkPrimary,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(text: 'Made by '),
                                    TextSpan(
                                      text: 'Aman Yadav',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: SutradhaarTokens.accentOrange,
                                        decoration: TextDecoration.underline,
                                        decorationColor: SutradhaarTokens.underlineOrange,
                                        decorationThickness: 2.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                SizedBox(
                                  width: 16,
                                  height: 11,
                                  child: CustomPaint(
                                    painter: IndianFlagPainter(),
                                  ),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'MADE IN INDIA',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.42, // ~0.22em at 11px
                                    color: SutradhaarTokens.madeInIndiaInk,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
