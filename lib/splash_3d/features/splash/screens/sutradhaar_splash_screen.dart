import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../../core/theme/sutradhaar_tokens.dart';
import '../../../core/utils/feedback_helper.dart';
import '../models/nebula_particle_data.dart';
import '../widgets/nebula_canvas_widget.dart';
import '../widgets/safe_rotate_ccw_icon.dart';
import '../widgets/sutradhaar_logo.dart';

/// Full-bleed native mobile Sutradhaar 3D Splash Screen.
/// Renders directly edge-to-edge on the mobile screen without any dummy phone frame.
class SutradhaarSplashScreen extends StatefulWidget {
  final bool isDark;
  final WidgetBuilder? nextBuilder;

  const SutradhaarSplashScreen({
    super.key,
    this.isDark = false,
    this.nextBuilder,
  });

  @override
  State<SutradhaarSplashScreen> createState() => _SutradhaarSplashScreenState();
}

class _SutradhaarSplashScreenState extends State<SutradhaarSplashScreen>
    with TickerProviderStateMixin {
  static const Duration _totalDuration = Duration(milliseconds: 6000);

  late NebulaParticleData _particleData;
  late Ticker _simulationTicker;
  late AnimationController _pulseController;

  Duration _elapsed = Duration.zero;
  int _progress = 0;
  bool _isComplete = false;
  bool _logoRevealedHapticFired = false;
  bool _isReplayPressed = false;

  Offset _targetTilt = Offset.zero;
  Offset _currentTilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    _particleData = NebulaParticleData();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _simulationTicker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    _elapsed = elapsed;

    final double nextX =
        _currentTilt.dx + (_targetTilt.dx - _currentTilt.dx) * 0.08;
    final double nextY =
        _currentTilt.dy + (_targetTilt.dy - _currentTilt.dy) * 0.08;
    _currentTilt = Offset(nextX, nextY);

    final double pct =
        ((elapsed.inMicroseconds / _totalDuration.inMicroseconds) * 100.0)
            .clamp(0.0, 100.0);
    final int nextProgress = pct.round();

    if (nextProgress >= 80 && !_logoRevealedHapticFired) {
      _logoRevealedHapticFired = true;
      FeedbackHelper.selectionClick();
    }

    final bool nextComplete = pct >= 100.0;
    if (nextComplete && !_isComplete) {
      FeedbackHelper.selectionClick();
      if (widget.nextBuilder != null && mounted) {
        Future.delayed(const Duration(milliseconds: 350), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            PageRouteBuilder<void>(
              pageBuilder: (ctx, _, __) => widget.nextBuilder!(ctx),
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 350),
            ),
          );
        });
      }
    }

    setState(() {
      _progress = nextProgress;
      _isComplete = nextComplete;
    });
  }

  void _handlePointerUpdate(Offset localPosition, Size viewportSize) {
    if (viewportSize.width <= 0 || viewportSize.height <= 0) return;
    final double normX =
        ((localPosition.dx / viewportSize.width) * 2.0 - 1.0).clamp(-1.0, 1.0);
    final double normY =
        (-((localPosition.dy / viewportSize.height) * 2.0 - 1.0))
            .clamp(-1.0, 1.0);
    _targetTilt = Offset(normX, normY);
  }

  void _handlePointerReset() {
    _targetTilt = Offset.zero;
  }

  void _handleReplay() {
    FeedbackHelper.lightImpact();
    _particleData = NebulaParticleData();
    _simulationTicker.stop();
    setState(() {
      _elapsed = Duration.zero;
      _progress = 0;
      _isComplete = false;
      _logoRevealedHapticFired = false;
    });
    _simulationTicker.start();
  }

  @override
  void dispose() {
    _simulationTicker.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final bool isRevealed = _progress >= 80;
    final double logoSize = screenSize.width >= 600 ? 96.0 : 80.0;
    final double elapsedSeconds = _elapsed.inMicroseconds / 1000000.0;

    return Scaffold(
      backgroundColor: SutradhaarTokens.bgDeepSpace,
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) =>
            _handlePointerUpdate(event.localPosition, screenSize),
        onPointerMove: (event) =>
            _handlePointerUpdate(event.localPosition, screenSize),
        onPointerUp: (_) => _handlePointerReset(),
        onPointerCancel: (_) => _handlePointerReset(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.0, -0.20),
                  radius: 0.95,
                  colors: [
                    SutradhaarTokens.amber500Glow,
                    SutradhaarTokens.particleCyanGlow,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),

            NebulaCanvasWidget(
              data: _particleData,
              elapsedSeconds: elapsedSeconds,
              tilt: _currentTilt,
            ),

            Positioned(
              left: 0,
              right: 0,
              top: screenSize.height * 0.415 - (logoSize * 0.5),
              child: IgnorePointer(
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    opacity: isRevealed ? 1.0 : 0.0,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOut,
                      scale: isRevealed ? 1.0 : 0.55,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: isRevealed ? 0.0 : 4.0,
                          sigmaY: isRevealed ? 0.0 : 4.0,
                        ),
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0012)
                            ..rotateY(_currentTilt.dx * 12.0 * (3.14159265 / 180.0))
                            ..rotateX(-_currentTilt.dy * 12.0 * (3.14159265 / 180.0)),
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              final double glowAlpha =
                                  0.18 + (_pulseController.value * 0.16);
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: SutradhaarTokens.amber400
                                          .withOpacity(glowAlpha),
                                      blurRadius: 32,
                                      spreadRadius: 8,
                                    ),
                                    const BoxShadow(
                                      color: SutradhaarTokens.amber400Glow,
                                      blurRadius: 40,
                                      offset: Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: SutradhaarLogoWidget(size: logoSize),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14.0,
                            vertical: 5.0,
                          ),
                          decoration: BoxDecoration(
                            color: SutradhaarTokens.amberBadgeBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: SutradhaarTokens.amber300Border,
                              width: 1.0,
                            ),
                          ),
                          child: const Text(
                            'BETA EDITION',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 3.6,
                              color: SutradhaarTokens.amber300_90,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24.0, 48.0, 24.0, 20.0),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          SutradhaarTokens.bgDeepSpace,
                          SutradhaarTokens.bgDeepSpace85,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.58, 1.0],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 7.5),
                          child: Text(
                            'SUTRADHAAR',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30.0,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 7.5,
                              color: SutradhaarTokens.textPrimary,
                            ),
                          ),
                        ),

                        Container(
                          width: 48.0,
                          height: 1.0,
                          margin: const EdgeInsets.symmetric(vertical: 14.0),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                SutradhaarTokens.amber400_80,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),

                        const Text(
                          'ALL IN POCKET',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2.6,
                            color: SutradhaarTokens.amber200_90,
                          ),
                        ),

                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320.0),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 28.0),
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    width: 210.0,
                                    height: 2.0,
                                    color: SutradhaarTokens.trackBackground,
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: (_progress / 100.0).clamp(0.0, 1.0),
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              SutradhaarTokens.amber300,
                                              SutradhaarTokens.amber400,
                                              SutradhaarTokens.rose400,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                SizedBox(
                                  height: 28.0,
                                  child: Center(
                                    child: !_isComplete
                                        ? Text(
                                            'INITIALIZING · $_progress%',
                                            style: const TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 10.5,
                                              letterSpacing: 2.3,
                                              color: SutradhaarTokens.amber300_80,
                                            ),
                                          )
                                        : GestureDetector(
                                            onTapDown: (_) => setState(
                                                () => _isReplayPressed = true),
                                            onTapUp: (_) {
                                              setState(() =>
                                                  _isReplayPressed = false);
                                              _handleReplay();
                                            },
                                            onTapCancel: () => setState(
                                                () => _isReplayPressed = false),
                                            child: AnimatedScale(
                                              scale:
                                                  _isReplayPressed ? 0.95 : 1.0,
                                              duration: const Duration(
                                                  milliseconds: 100),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14.0,
                                                  vertical: 5.0,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: SutradhaarTokens
                                                      .surfaceGlass,
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                  border: Border.all(
                                                    color: SutradhaarTokens
                                                        .borderSubtle,
                                                    width: 1.0,
                                                  ),
                                                ),
                                                child: const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    SafeRotateCcwIcon(
                                                      size: 13.0,
                                                      color: SutradhaarTokens
                                                          .amber300,
                                                    ),
                                                    SizedBox(width: 6.0),
                                                    Text(
                                                      'Replay Animation',
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: SutradhaarTokens
                                                            .amber200,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320.0),
                          child: Container(
                            margin: const EdgeInsets.only(top: 20.0),
                            padding: const EdgeInsets.only(top: 14.0),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: SutradhaarTokens.borderHairline,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Made by ',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    letterSpacing: 0.4,
                                    color: SutradhaarTokens.textSlate400,
                                  ),
                                ),
                                Text(
                                  'Aman Yadav ',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.4,
                                    color: SutradhaarTokens.amber300,
                                  ),
                                ),
                                Text(
                                  '🇮🇳',
                                  style: TextStyle(fontSize: 14.0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
