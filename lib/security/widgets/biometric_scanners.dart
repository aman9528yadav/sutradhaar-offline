import 'package:flutter/material.dart';
import '../services/local_biometric_service.dart';
import '../services/feedback_service.dart';
import '../theme/sutradhaar_theme.dart';
import 'safe_lucide_icon.dart';

class TouchIdScannerWidget extends StatefulWidget {
  final String idleLabel;
  final String scanningLabel;
  final String? errorText;
  final Future<BiometricAuthResult> Function() onAuthenticate;

  const TouchIdScannerWidget({
    super.key,
    required this.idleLabel,
    required this.scanningLabel,
    required this.onAuthenticate,
    this.errorText,
  });

  @override
  State<TouchIdScannerWidget> createState() => _TouchIdScannerWidgetState();
}

class _TouchIdScannerWidgetState extends State<TouchIdScannerWidget>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _scanController;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  Future<void> _startScan() async {
    if (_isScanning) return;
    final disableMotion = MediaQuery.of(context).disableAnimations;
    FeedbackService.medium();
    setState(() => _isScanning = true);
    if (!disableMotion) {
      _scanController.repeat();
    } else {
      _scanController.value = 1.0;
    }

    try {
      if (!disableMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      if (!mounted) return;
      await widget.onAuthenticate();
    } finally {
      if (mounted) {
        _scanController.stop();
        _scanController.value = 0.0;
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final disableMotion = MediaQuery.of(context).disableAnimations;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _startScan,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([_pulseController, _scanController]),
                builder: (context, child) {
                  final pulseScale = disableMotion
                      ? 1.0
                      : 1.0 + (_pulseController.value * 0.08);
                  final progress = CurvedAnimation(
                    parent: _scanController,
                    curve: Curves.easeInOutCubic,
                  ).value;

                  return SizedBox(
                    width: 112,
                    height: 112,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: pulseScale,
                          child: Container(
                            width: 102,
                            height: 102,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isScanning
                                  ? tokens.accentSaffron.withValues(alpha: 0.14)
                                  : tokens.surfaceElevated,
                              border: Border.all(
                                color: _isScanning
                                    ? tokens.accentGold
                                    : (widget.errorText != null
                                        ? tokens.danger.withValues(alpha: 0.7)
                                        : tokens.borderAccent),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        if (_isScanning)
                          SizedBox(
                            width: 104,
                            height: 104,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 3.2,
                              backgroundColor: tokens.borderSubtle,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                tokens.accentGold,
                              ),
                            ),
                          ),
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tokens.surfaceCard,
                            border: Border.all(color: tokens.borderSubtle),
                          ),
                          child: Center(
                            child: AppIcons.fingerprint(
                              _isScanning ? tokens.accentGold : tokens.accentSaffron,
                              size: 38,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  _isScanning ? widget.scanningLabel : widget.idleLabel,
                  key: ValueKey<bool>(_isScanning),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _isScanning ? tokens.accentGold : tokens.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!_isScanning && widget.errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tokens.danger,
            ),
          ),
        ],
      ],
    );
  }
}

class FaceIdScannerWidget extends StatefulWidget {
  final String idleLabel;
  final String scanningLabel;
  final String? errorText;
  final Future<BiometricAuthResult> Function() onAuthenticate;

  const FaceIdScannerWidget({
    super.key,
    required this.idleLabel,
    required this.scanningLabel,
    required this.onAuthenticate,
    this.errorText,
  });

  @override
  State<FaceIdScannerWidget> createState() => _FaceIdScannerWidgetState();
}

class _FaceIdScannerWidgetState extends State<FaceIdScannerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  Future<void> _startScan() async {
    if (_isScanning) return;
    final disableMotion = MediaQuery.of(context).disableAnimations;
    FeedbackService.medium();
    setState(() => _isScanning = true);
    if (!disableMotion) {
      _controller.repeat(reverse: true);
    } else {
      _controller.value = 0.5;
    }

    try {
      if (!disableMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      if (!mounted) return;
      await widget.onAuthenticate();
    } finally {
      if (mounted) {
        _controller.stop();
        _controller.value = 0.0;
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final disableMotion = MediaQuery.of(context).disableAnimations;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _startScan,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = CurvedAnimation(
                    parent: _controller,
                    curve: Curves.easeInOut,
                  ).value;
                  final sweepY = disableMotion ? 48.0 : (14.0 + (t * 74.0));

                  return Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: tokens.surfaceCard,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _isScanning
                            ? tokens.accentGold
                            : (widget.errorText != null
                                ? tokens.danger.withValues(alpha: 0.7)
                                : tokens.borderAccent),
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AppIcons.scanFace(
                          _isScanning ? tokens.accentGold : tokens.accentSaffron,
                          size: 46,
                        ),
                        if (_isScanning)
                          Positioned(
                            top: sweepY,
                            left: 12,
                            right: 12,
                            child: Container(
                              height: 2.5,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                gradient: LinearGradient(
                                  colors: [
                                    tokens.accentSaffron.withValues(alpha: 0.0),
                                    tokens.accentGold,
                                    tokens.accentSaffron.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text(
                _isScanning ? widget.scanningLabel : widget.idleLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _isScanning ? tokens.accentGold : tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (!_isScanning && widget.errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tokens.danger,
            ),
          ),
        ],
      ],
    );
  }
}
