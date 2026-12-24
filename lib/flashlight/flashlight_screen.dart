import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'flashlight_theme.dart';

class FlashlightScreen extends StatefulWidget {
  final bool darkMode;
  const FlashlightScreen({super.key, this.darkMode = false});

  @override
  State<FlashlightScreen> createState() => _FlashlightScreenState();
}

class _FlashlightScreenState extends State<FlashlightScreen> {
  CameraController? _camera;
  FlashMode _flashMode = FlashMode.off;
  bool _isInitialized = false;
  bool _pressed = false;
  bool _overlayOpen = false;
  String? _statusMessage;
  bool _isError = false;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.darkMode;
    _initCamera();
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _isInitialized = false;
          _statusMessage = 'No camera found on this device';
          _isError = true;
        });
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _camera = CameraController(
        backCamera,
        ResolutionPreset.low,
        enableAudio: false,
      );
      await _camera!.initialize();

      setState(() {
        _isInitialized = true;
        _flashMode = _camera!.value.flashMode;
        _statusMessage = null;
        _isError = false;
      });
    } on CameraException catch (e) {
      final code = e.code.toLowerCase();
      final denied = code == 'cameraaccessdenied' ||
          code == 'camerapermissiondenied' ||
          code == 'permanentdenied';
      setState(() {
        _isInitialized = false;
        _statusMessage = denied
            ? 'Camera permission is required to use the flashlight'
            : 'Camera error: ${e.description ?? e.code}';
        _isError = true;
      });
    } catch (e) {
      setState(() {
        _isInitialized = false;
        _statusMessage = 'Failed to initialize camera: $e';
        _isError = true;
      });
    }
  }

  Future<void> _toggleTorch() async {
    if (_camera == null || !_isInitialized) {
      _openOverlay();
      return;
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    try {
      try {
        await HapticFeedback.lightImpact();
      } catch (_) {}
    } catch (_) {}
    setState(() => _pressed = true);
    try {
      final next = _flashMode == FlashMode.torch ? FlashMode.off : FlashMode.torch;
      await _camera!.setFlashMode(next);
      setState(() {
        _flashMode = next;
        _statusMessage = null;
        _isError = false;
      });
      try {
        if (reduced) {
          await HapticFeedback.selectionClick();
        } else {
          await HapticFeedback.mediumImpact();
        }
      } catch (_) {}
    } on CameraException catch (e) {
      setState(() {
        _statusMessage = 'Torch failed: ${e.description ?? e.code}';
        _isError = true;
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Torch failed: $e';
        _isError = true;
      });
    } finally {
      setState(() => _pressed = false);
    }
  }

  void _openOverlay() {
    setState(() => _overlayOpen = true);
  }

  void _closeOverlay() {
    setState(() => _overlayOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final t = context.tokens;
    final isOn = _flashMode == FlashMode.torch;

    return Theme(
      data: FlashlightTheme.buildThemeData(_darkMode),
      child: Scaffold(
        backgroundColor: t.scaffoldBg,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, t, reduced),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 10),
                          _buildStatusCard(context, t, isOn),
                          const SizedBox(height: 24),
                          _buildPowerButton(context, t, reduced, isOn),
                          const SizedBox(height: 16),
                          _buildHintText(context, t, isOn),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_overlayOpen) _buildOverlay(context, t, reduced),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FlashlightTheme t, bool reduced) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(
          bottom: BorderSide(color: t.border, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          _FlashPressable(
            onTap: () => Navigator.of(context).pop(),
            pressed: _pressed,
            reduced: reduced,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: t.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: t.border, width: 1.0),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.arrowLeft,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flashlight',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isInitialized ? 'Device torch control' : 'Torch unavailable',
                  style: TextStyle(
                    fontSize: 11,
                    color: t.textMuted,
                  ),
                ),
              ],
            ),
          ),
          _FlashPressable(
            onTap: () {
              setState(() => _darkMode = !_darkMode);
              SutradhaarHaptics.tap();
            },
            pressed: _pressed,
            reduced: reduced,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: t.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: t.border, width: 1.0),
              ),
              alignment: Alignment.center,
              child: Icon(
                _darkMode ? LucideIcons.sun : LucideIcons.moon,
                size: 16,
                color: t.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, FlashlightTheme t, bool isOn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOn ? t.torchOnBg : t.torchOffBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOn ? t.torchOnBorder : t.torchOffBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isOn ? t.torchOnText : t.torchOffText,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isOn ? 'TORCH ON' : 'TORCH OFF',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: isOn ? t.torchOnText : t.torchOffText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerButton(
      BuildContext context, FlashlightTheme t, bool reduced, bool isOn) {
    return Center(
      child: _FlashPressable(
        onTap: _toggleTorch,
        pressed: _pressed,
        reduced: reduced,
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isOn
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [t.torchOnBorder, t.torchOnBg],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [t.torchOffBorder, t.torchOffBg],
                  ),
            border: Border.all(
              color: isOn ? t.torchOnBorder : t.torchOffBorder,
              width: isOn ? 3.0 : 1.5,
            ),
            boxShadow: isOn
                ? [
                    BoxShadow(
                      color: t.torchOnBorder.withValues(alpha: 0.55),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: t.shadow,
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.flashlight,
                size: 42,
              ),
              const SizedBox(height: 8),
              Text(
                isOn ? 'ON' : 'OFF',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: isOn ? t.torchOnText : t.torchOffText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHintText(BuildContext context, FlashlightTheme t, bool isOn) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: t.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border, width: 1.0),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.info,
            size: 14,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _statusMessage ??
                  (isOn
                      ? 'Tap the button to turn the torch off'
                      : 'Tap the button to turn the torch on'),
              style: TextStyle(
                fontSize: 11,
                color: _isError ? t.dangerSoftText : t.textSecondary,
                fontWeight: _isError ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay(BuildContext context, FlashlightTheme t, bool reduced) {
    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: Container(
          color: t.scrim,
          child: Center(
            child: AnimatedScale(
              scale: 1.0,
              duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: t.borderStrong, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: t.shadow,
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _isError ? t.dangerSoftBg : t.accentSoftBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _isError ? t.danger : t.accentSoftBorder,
                              width: 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            _isError ? LucideIcons.alertCircle : LucideIcons.info,
                            size: 16,
                            color: _isError ? t.danger : t.accentSoftText,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isError ? 'Torch Unavailable' : 'Notice',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _isError ? t.danger : t.accentSoftText,
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _closeOverlay,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              LucideIcons.x,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _statusMessage ??
                          'The flashlight cannot be used on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: t.textPrimary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _FlashPressable(
                            onTap: _closeOverlay,
                            pressed: _pressed,
                            reduced: reduced,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: t.surfaceMuted,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border, width: 1.0),
                              ),
                              child: Text(
                                'Dismiss',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.textPrimary,
                                ),
                              ),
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
        ),
      ),
    );
  }
}

class _FlashPressable extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  final bool pressed;
  final bool reduced;

  const _FlashPressable({
    required this.onTap,
    required this.child,
    required this.pressed,
    required this.reduced,
  });

  @override
  State<_FlashPressable> createState() => _FlashPressableState();
}

class _FlashPressableState extends State<_FlashPressable> {
  bool _localPressed = false;

  @override
  Widget build(BuildContext context) {
    final effectivePressed = widget.pressed || _localPressed;
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) {
              if (!widget.reduced) {
                setState(() => _localPressed = true);
              }
            },
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _localPressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _localPressed = false),
      child: AnimatedScale(
        scale: effectivePressed ? 0.94 : 1.0,
        duration: widget.reduced ? Duration.zero : const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

class SutradhaarHaptics {
  SutradhaarHaptics._();

  static Future<void> tap() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }
}
