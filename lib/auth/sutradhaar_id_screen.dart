// ============================================================================
// SUTRADHAAR ID — LOGIN, REGISTER, 2FA, BIOMETRIC & PROFILE MODULE
// Adapted for Sutradhaar app using lucide_icons_flutter and dart:io Platform.
// ============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../settings/state/backup_controller.dart';
import 'package:flutter/services.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../security/services/local_biometric_service.dart';


part 'sutradhaar_id_models.dart';
part 'sutradhaar_id_controller.dart';

// 5. CUSTOM PAINTERS & UNIVERSAL ICON WRAPPER
// ----------------------------------------------------------------------------

class AppIcon extends StatelessWidget {
  final IconData lucide;
  final IconData fallback;
  final double size;
  final Color color;

  const AppIcon(
    this.lucide, {
    super.key,
    required this.fallback,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Icon(
          lucide.fontPackage != null ? lucide : fallback,
          size: size,
          color: color,
        ),
      ),
    );
  }
}

class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = const Color(0xFFEA4335);
    final redPath = Path()
      ..moveTo(12, 5)
      ..cubicTo(13.6, 5, 15, 5.6, 16.1, 6.6)
      ..lineTo(19.2, 3.5)
      ..cubicTo(17.3, 1.7, 14.8, 1, 12, 1)
      ..cubicTo(7.4, 1, 3.5, 3.6, 1.6, 7.4)
      ..lineTo(5.3, 10.2)
      ..cubicTo(6.2, 7.2, 8.9, 5, 12, 5)
      ..close();
    canvas.drawPath(redPath, paint);

    paint.color = const Color(0xFF4285F4);
    final bluePath = Path()
      ..moveTo(23.5, 12.3)
      ..cubicTo(23.5, 11.5, 23.4, 10.6, 23.3, 9.8)
      ..lineTo(12, 9.8)
      ..lineTo(12, 14.6)
      ..lineTo(18.5, 14.6)
      ..cubicTo(18.2, 16.1, 17.4, 17.4, 16.1, 18.2)
      ..lineTo(19.8, 21.1)
      ..cubicTo(22.0, 19.1, 23.5, 16.1, 23.5, 12.3)
      ..close();
    canvas.drawPath(bluePath, paint);

    paint.color = const Color(0xFFFBBC05);
    final yellowPath = Path()
      ..moveTo(5.3, 14.8)
      ..cubicTo(5.1, 14.1, 4.9, 13.3, 4.9, 12.5)
      ..cubicTo(4.9, 11.7, 5.1, 10.9, 5.3, 10.2)
      ..lineTo(1.6, 7.4)
      ..cubicTo(0.6, 9.4, 0, 11.6, 0, 14)
      ..cubicTo(0, 16.4, 0.6, 18.6, 1.6, 20.6)
      ..lineTo(5.3, 17.8)
      ..cubicTo(5.1, 17.0, 4.9, 15.9, 5.3, 14.8)
      ..close();
    canvas.drawPath(yellowPath, paint);

    paint.color = const Color(0xFF34A853);
    final greenPath = Path()
      ..moveTo(12, 24)
      ..cubicTo(15.2, 24, 18.0, 22.9, 20.0, 21.0)
      ..lineTo(16.3, 18.1)
      ..cubicTo(15.2, 18.8, 13.8, 19.3, 12.0, 19.3)
      ..cubicTo(8.9, 19.3, 6.2, 17.2, 5.3, 14.3)
      ..lineTo(1.6, 17.1)
      ..cubicTo(3.5, 21.4, 7.4, 24, 12, 24)
      ..close();
    canvas.drawPath(greenPath, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GoogleLogoPainter oldDelegate) => false;
}

class GitHubLogoPainter extends CustomPainter {
  final Color color;
  const GitHubLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(12, 0)
      ..cubicTo(5.37, 0, 0, 5.37, 0, 12)
      ..cubicTo(0, 17.31, 3.435, 21.795, 8.205, 23.385)
      ..cubicTo(8.805, 23.49, 9.03, 23.13, 9.03, 22.815)
      ..cubicTo(9.03, 22.53, 9.015, 21.585, 9.015, 20.58)
      ..cubicTo(6.0, 21.135, 5.22, 19.845, 4.98, 19.17)
      ..cubicTo(4.845, 18.825, 4.26, 17.76, 3.75, 17.475)
      ..cubicTo(3.33, 17.25, 2.73, 16.695, 3.735, 16.68)
      ..cubicTo(4.68, 16.665, 5.355, 17.55, 5.58, 17.91)
      ..cubicTo(6.66, 19.725, 8.385, 19.215, 9.075, 18.9)
      ..cubicTo(9.18, 18.12, 9.495, 17.595, 9.84, 17.295)
      ..cubicTo(7.17, 16.995, 4.38, 15.96, 4.38, 11.37)
      ..cubicTo(4.38, 10.065, 4.845, 8.985, 5.61, 8.145)
      ..cubicTo(5.49, 7.845, 5.07, 6.615, 5.73, 4.965)
      ..cubicTo(5.73, 4.965, 6.735, 4.65, 9.03, 6.195)
      ..cubicTo(9.99, 5.925, 11.01, 5.79, 12.03, 5.79)
      ..cubicTo(13.05, 5.79, 14.07, 5.925, 15.03, 6.195)
      ..cubicTo(17.325, 4.635, 18.33, 4.965, 18.33, 4.965)
      ..cubicTo(18.99, 6.615, 18.57, 7.845, 18.45, 8.145)
      ..cubicTo(19.215, 8.985, 19.68, 10.05, 19.68, 11.37)
      ..cubicTo(19.68, 15.975, 16.875, 16.995, 14.205, 17.295)
      ..cubicTo(14.64, 17.67, 15.015, 18.39, 15.015, 19.515)
      ..cubicTo(15.015, 21.12, 15.0, 22.41, 15.0, 22.815)
      ..cubicTo(15.0, 23.13, 15.225, 23.505, 15.825, 23.385)
      ..cubicTo(20.565, 21.795, 24.0, 17.31, 24.0, 12.0)
      ..cubicTo(24.0, 5.37, 18.63, 0, 12, 0)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GitHubLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AppleLogoPainter extends CustomPainter {
  final Color color;
  const AppleLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final bodyPath = Path()
      ..moveTo(17.05, 20.28)
      ..cubicTo(16.07, 21.23, 15.0, 21.08, 13.97, 20.63)
      ..cubicTo(12.88, 20.17, 11.88, 20.15, 10.73, 20.63)
      ..cubicTo(9.29, 21.25, 8.53, 21.07, 7.67, 20.28)
      ..cubicTo(2.79, 15.25, 3.51, 7.59, 9.05, 7.31)
      ..cubicTo(10.4, 7.38, 11.34, 8.05, 12.13, 8.11)
      ..cubicTo(13.31, 7.87, 14.44, 7.18, 15.7, 7.27)
      ..cubicTo(17.21, 7.39, 18.35, 7.99, 19.1, 9.07)
      ..cubicTo(15.98, 10.94, 16.72, 15.05, 19.58, 16.2)
      ..cubicTo(19.01, 17.7, 18.27, 19.19, 17.04, 20.29)
      ..close();

    final leafPath = Path()
      ..moveTo(12.03, 7.25)
      ..cubicTo(11.88, 5.02, 13.69, 3.18, 15.77, 3.0)
      ..cubicTo(16.06, 5.58, 13.43, 7.5, 12.03, 7.25)
      ..close();

    canvas.drawPath(bodyPath, paint);
    canvas.drawPath(leafPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AppleLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

class ConicAuroraPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final double rotationRadians;

  const ConicAuroraPainter({
    required this.primaryColor,
    required this.secondaryColor,
    required this.rotationRadians,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(size.width, size.height) * 0.72;

    final sweep = SweepGradient(
      center: Alignment.center,
      startAngle: 0.0,
      endAngle: math.pi * 2,
      colors: [
        primaryColor,
        Colors.transparent,
        secondaryColor,
        Colors.transparent,
        primaryColor,
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      transform: GradientRotation(rotationRadians),
    );

    final paint = Paint()
      ..shader = sweep.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant ConicAuroraPainter oldDelegate) =>
      oldDelegate.rotationRadians != rotationRadians ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}

// ----------------------------------------------------------------------------
// 6. SHARED UI COMPONENTS
// ----------------------------------------------------------------------------

String extractInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'U';
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

class AvatarBadge extends StatelessWidget {
  final String name;
  final int avatarIndex;
  final double size;
  final double radius;

  const AvatarBadge({
    super.key,
    required this.name,
    this.avatarIndex = 0,
    this.size = 48,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final preset = AvatarPreset.byIndex(avatarIndex);
    final fontSize = math.max(12.0, (size * 0.34).roundToDouble());

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [preset.from, preset.to],
        ),
        boxShadow: [
          BoxShadow(
            color: preset.ring,
            spreadRadius: 2,
            blurRadius: 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        extractInitials(name),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF020617),
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class TactilePressButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;

  const TactilePressButton({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.enableHaptic = false,
  });

  @override
  State<TactilePressButton> createState() => _TactilePressButtonState();
}

class _TactilePressButtonState extends State<TactilePressButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              if (widget.enableHaptic) {
                IdFeedbackService.lightImpact();
              }
              widget.onTap?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class ShakeContainer extends StatefulWidget {
  final int shakeTrigger;
  final Widget child;

  const ShakeContainer({
    super.key,
    required this.shakeTrigger,
    required this.child,
  });

  @override
  State<ShakeContainer> createState() => _ShakeContainerState();
}

class _ShakeContainerState extends State<ShakeContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _offsetAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Cubic(0.36, 0.07, 0.19, 0.97),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant ShakeContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger &&
        widget.shakeTrigger > 0) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(_offsetAnimation.value, 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class TopSnackbarBanner extends StatelessWidget {
  final AppToastMessage? toast;
  final SutradhaarIdTokens tokens;
  final VoidCallback onDismiss;

  const TopSnackbarBanner({
    super.key,
    required this.toast,
    required this.tokens,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: toast == null,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: const Cubic(0.22, 1.0, 0.36, 1.0),
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.35),
                    end: Offset.zero,
                  ).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                );
              },
              child: toast == null
                  ? const SizedBox.shrink()
                  : GestureDetector(
                      key: ValueKey(toast!.id),
                      onTap: onDismiss,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.snackbarBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: tokens.snackbarBorder),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 20,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildIcon(toast!.type),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                toast!.message,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(ToastType type) {
    switch (type) {
      case ToastType.success:
        return const AppIcon(
          LucideIcons.circleCheck,
          fallback: Icons.check_circle_outline,
          size: 16,
          color: Color(0xFF34D399),
        );
      case ToastType.info:
        return const AppIcon(
          LucideIcons.sparkles,
          fallback: Icons.auto_awesome,
          size: 16,
          color: Color(0xFF22D3EE),
        );
      case ToastType.error:
        return const AppIcon(
          LucideIcons.circleAlert,
          fallback: Icons.error_outline,
          size: 16,
          color: Color(0xFFFB7185),
        );
    }
  }
}

class ThemeToggleButton extends StatelessWidget {
  final SutradhaarIdTokens tokens;
  final VoidCallback onToggle;
  final bool compact;

  const ThemeToggleButton({
    super.key,
    required this.tokens,
    required this.onToggle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    // Global theme toggle is controlled from Dashboard Header & Settings → Appearance.
    return const SizedBox.shrink();
  }

  Widget _legacyBuildUnused(BuildContext context) {
    return TactilePressButton(
      pressedScale: 0.94,
      onTap: onToggle,
      child: Container(
        padding: EdgeInsets.all(compact ? 6.5 : 8),
        decoration: BoxDecoration(
          color: tokens.isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(compact ? 999 : 12),
          border: Border.all(
            color: tokens.isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFFE2E8F0),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: AppIcon(
          tokens.isDark ? LucideIcons.sun : LucideIcons.moon,
          fallback: tokens.isDark ? Icons.light_mode : Icons.dark_mode,
          size: compact ? 14 : 16,
          color: tokens.isDark
              ? const Color(0xFFE2E8F0)
              : const Color(0xFF334155),
        ),
      ),
    );
  }
}

class SutradhaarTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final SutradhaarIdTokens tokens;
  final String label;
  final String placeholder;
  final IconData prefixIcon;
  final IconData prefixFallback;
  final bool obscureText;
  final bool showPasswordToggle;
  final VoidCallback? onTogglePassword;
  final String? errorText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onBlur;
  final ValueChanged<String>? onSubmitted;
  final bool emeraldFocus;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;

  const SutradhaarTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.tokens,
    required this.label,
    required this.placeholder,
    required this.prefixIcon,
    required this.prefixFallback,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.onTogglePassword,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onBlur,
    this.onSubmitted,
    this.emeraldFocus = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  State<SutradhaarTextField> createState() => _SutradhaarTextFieldState();
}

class _SutradhaarTextFieldState extends State<SutradhaarTextField> {
  late final FocusNode _internalFocus;
  bool _hasFocus = false;

  FocusNode get _effectiveFocus => widget.focusNode ?? _internalFocus;

  @override
  void initState() {
    super.initState();
    _internalFocus = FocusNode();
    _effectiveFocus.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final focused = _effectiveFocus.hasFocus;
    if (_hasFocus && !focused) {
      widget.onBlur?.call();
    }
    setState(() => _hasFocus = focused);
  }

  @override
  void dispose() {
    _effectiveFocus.removeListener(_handleFocusChange);
    if (widget.focusNode == null) {
      _internalFocus.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final activeBorderColor = hasError
        ? const Color(0xFFF43F5E)
        : _hasFocus
            ? (widget.emeraldFocus ? t.emeraldPrimary : t.inputFocusBorder)
            : t.inputBorder;
    final ringColor = hasError
        ? const Color(0x33F43F5E)
        : _hasFocus
            ? (widget.emeraldFocus
                ? const Color(0x2610B981)
                : const Color(0x266366F1))
            : Colors.transparent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: t.textSecondary,
              ),
            ),
          ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: _hasFocus ? t.inputFocusBg : t.inputBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: activeBorderColor, width: 1.2),
            boxShadow: _hasFocus || hasError
                ? [
                    BoxShadow(
                      color: ringColor,
                      spreadRadius: 3.5,
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: AppIcon(
                  widget.prefixIcon,
                  fallback: widget.prefixFallback,
                  size: 16,
                  color: widget.emeraldFocus && t.isDark
                      ? t.emeraldPrimary
                      : t.textPlaceholder,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _effectiveFocus,
                  readOnly: widget.readOnly,
                  enabled: !widget.readOnly,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  maxLines: widget.maxLines,
                  maxLength: widget.maxLength,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: TextStyle(
                    fontSize: 14,
                    color: t.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.placeholder,
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: t.textPlaceholder,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 13,
                      horizontal: 2,
                    ),
                  ),
                ),
              ),
              if (widget.showPasswordToggle)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onTogglePassword,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: AppIcon(
                      widget.obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                      fallback: widget.obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 16,
                      color: t.textPlaceholder,
                    ),
                  ),
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              children: [
                const AppIcon(
                  LucideIcons.circleAlert,
                  fallback: Icons.error_outline,
                  size: 12,
                  color: Color(0xFFF43F5E),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.errorText!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFF43F5E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ----------------------------------------------------------------------------
// 7. BOTTOM SHEETS (BIOMETRIC PROMPT & LEGAL POLICY)
// ----------------------------------------------------------------------------

class BiometricPromptSheet extends StatefulWidget {
  final SutradhaarIdTokens tokens;
  final BiometricStatus status;
  final VoidCallback onScanTap;
  final VoidCallback onDismiss;

  const BiometricPromptSheet({
    super.key,
    required this.tokens,
    required this.status,
    required this.onScanTap,
    required this.onDismiss,
  });

  @override
  State<BiometricPromptSheet> createState() => _BiometricPromptSheetState();
}

class _BiometricPromptSheetState extends State<BiometricPromptSheet>
    with TickerProviderStateMixin {
  late final AnimationController _sheetController;
  late final Animation<Offset> _slideAnim;
  late final AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _sheetController,
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      ),
    );

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isScanning = widget.status == BiometricStatus.scanning;
    final isVerified = widget.status == BiometricStatus.verified;

    final sensorBg = isVerified
        ? const Color(0x2610B981)
        : isScanning
            ? const Color(0x1A06B6D4)
            : (t.isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final sensorBorder = isVerified
        ? const Color(0xFF10B981)
        : isScanning
            ? const Color(0xFF22D3EE)
            : (t.isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1));
    final iconColor = isVerified
        ? const Color(0xFF10B981)
        : isScanning
            ? const Color(0xFF34D399)
            : (t.isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569));

    return Positioned.fill(
      child: Material(
        color: const Color(0x8C000000),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onDismiss,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: SlideTransition(
                position: _slideAnim,
                child: SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 448),
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                    decoration: BoxDecoration(
                      color: t.sheetBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      border: Border(top: BorderSide(color: t.sheetBorder)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55000000),
                          blurRadius: 32,
                          offset: Offset(0, -8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: t.isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AppIcon(
                              LucideIcons.shieldCheck,
                              fallback: Icons.verified_user_outlined,
                              size: 16,
                              color: Color(0xFF10B981),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ANDROID BIOMETRICPROMPT',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: t.emeraldText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Verify your identity',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 260,
                          child: Text(
                            'Use your fingerprint or device biometrics to sign in to Sutradhaar ID',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: t.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (isScanning) ...[
                                _buildRippleRing(
                                  progress: _rippleController.value,
                                  color: const Color(0xB334D399),
                                ),
                                AnimatedBuilder(
                                  animation: _rippleController,
                                  builder: (context, _) {
                                    final delayed =
                                        (_rippleController.value + 0.33) % 1.0;
                                    return _buildRippleRing(
                                      progress: delayed,
                                      color: const Color(0x9922D3EE),
                                    );
                                  },
                                ),
                              ],
                              TactilePressButton(
                                pressedScale: 0.94,
                                onTap: widget.onScanTap,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: sensorBg,
                                    border: Border.all(
                                      color: sensorBorder,
                                      width: 2,
                                    ),
                                    boxShadow: (isVerified || isScanning)
                                        ? [
                                            BoxShadow(
                                              color: isVerified
                                                  ? const Color(0x5910B981)
                                                  : const Color(0x4D22D3EE),
                                              blurRadius: 24,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: AnimatedScale(
                                    scale: isVerified ? 1.1 : 1.0,
                                    duration: const Duration(milliseconds: 220),
                                    child: AppIcon(
                                      isVerified
                                          ? LucideIcons.circleCheck
                                          : LucideIcons.fingerprint,
                                      fallback: isVerified
                                          ? Icons.check_circle
                                          : Icons.fingerprint,
                                      size: 40,
                                      color: iconColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isVerified
                              ? 'Fingerprint recognized'
                              : isScanning
                                  ? 'Scanning in-display fingerprint sensor...'
                                  : 'Touch the fingerprint sensor',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        TactilePressButton(
                          onTap: widget.onDismiss,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: t.isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Use Password Instead',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRippleRing({required double progress, required Color color}) {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, _) {
        final scale = 0.85 + (0.70 * progress);
        final opacity = (0.75 * (1.0 - progress)).clamp(0.0, 1.0);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
            ),
          ),
        );
      },
    );
  }
}

class LegalPolicySheet extends StatefulWidget {
  final SutradhaarIdTokens tokens;
  final LegalSheetType type;
  final VoidCallback onAccept;
  final VoidCallback onClose;

  const LegalPolicySheet({
    super.key,
    required this.tokens,
    required this.type,
    required this.onAccept,
    required this.onClose,
  });

  @override
  State<LegalPolicySheet> createState() => _LegalPolicySheetState();
}

class _LegalPolicySheetState extends State<LegalPolicySheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isTerms = widget.type == LegalSheetType.terms;

    return Positioned.fill(
      child: Material(
        color: const Color(0x80000000),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onClose,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: SlideTransition(
                position: _slideAnim,
                child: SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 448),
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
                    decoration: BoxDecoration(
                      color: t.sheetBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      border: Border(top: BorderSide(color: t.sheetBorder)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x4D000000),
                          blurRadius: 30,
                          offset: Offset(0, -6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: t.isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isTerms ? 'Terms of Service' : 'Privacy Policy',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                            TactilePressButton(
                              onTap: widget.onClose,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: t.isDark
                                      ? const Color(0xFF1E293B)
                                      : const Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: AppIcon(
                                  LucideIcons.x,
                                  fallback: Icons.close,
                                  size: 16,
                                  color: t.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTerms
                              ? 'Sutradhaar ID provides zero-trust Android authentication, FIDO2 passkey storage, and encrypted session management. By continuing, you agree to responsible developer API usage.'
                              : 'Your fingerprint templates never leave the Android Keystore / StrongBox hardware module. All authentication tokens are end-to-end encrypted and compliant with SOC2 Type II and GDPR standards.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: t.textMuted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TactilePressButton(
                          onTap: widget.onAccept,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4F46E5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Accept & Continue',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// 8. SCREENS (INTERSTITIAL, AUTH FORM, FORGOT, 2FA OTP, DASHBOARD, EDIT)
// ----------------------------------------------------------------------------

class InterstitialScreen extends StatefulWidget {
  final SutradhaarIdTokens tokens;
  final bool isGoodbye;
  final bool isNewSignup;
  final String displayName;
  final int avatarIndex;
  final double progress;
  final VoidCallback onSkip;

  const InterstitialScreen({
    super.key,
    required this.tokens,
    required this.isGoodbye,
    required this.isNewSignup,
    required this.displayName,
    required this.avatarIndex,
    required this.progress,
    required this.onSkip,
  });

  @override
  State<InterstitialScreen> createState() => _InterstitialScreenState();
}

class _InterstitialScreenState extends State<InterstitialScreen>
    with TickerProviderStateMixin {
  late final AnimationController _auroraController;
  late final AnimationController _haloController;

  @override
  void initState() {
    super.initState();
    _auroraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _auroraController.dispose();
    _haloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isRed = widget.isGoodbye;

    final primaryAccent = isRed
        ? (t.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFE11D48))
        : (t.isDark ? const Color(0xFF6EE7B7) : const Color(0xFF059669));
    final barColor = isRed ? const Color(0xFFEF4444) : const Color(0xFF10B981);

    final pillBg = isRed ? const Color(0x1FF43F5E) : const Color(0x1F10B981);
    final pillBorder =
        isRed ? const Color(0x59F43F5E) : const Color(0x5910B981);

    final haloOuterBorder =
        isRed ? const Color(0x73EF4444) : const Color(0x7310B981);
    final haloInnerBorder =
        isRed ? const Color(0x4DEF4444) : const Color(0x4D10B981);

    final badgeBorder = isRed
        ? (t.isDark ? const Color(0x66F43F5E) : const Color(0xFFFDA4AF))
        : (t.isDark ? const Color(0x6610B981) : const Color(0xFF6EE7B7));

    final percent = (widget.progress * 100).round().clamp(0, 100);

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _auroraController,
            builder: (context, _) {
              final angle = _auroraController.value * 2 * math.pi;
              final scale =
                  1.0 + 0.08 * math.sin(_auroraController.value * math.pi);
              return Transform.scale(
                scale: scale,
                child: CustomPaint(
                  painter: ConicAuroraPainter(
                    primaryColor: isRed
                        ? const Color(0x3DEF4444)
                        : const Color(0x3D10B981),
                    secondaryColor: isRed
                        ? const Color(0x47DC2626)
                        : const Color(0x4714B8A6),
                    rotationRadians: angle,
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: pillBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          isRed ? LucideIcons.logOut : LucideIcons.sparkles,
                          fallback: isRed ? Icons.logout : Icons.auto_awesome,
                          size: 12,
                          color: primaryAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          (isRed
                                  ? 'SIGNING OUT'
                                  : widget.isNewSignup
                                      ? 'ACCOUNT CREATED'
                                      : 'SESSION VERIFIED')
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: primaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TactilePressButton(
                    pressedScale: 0.94,
                    onTap: widget.onSkip,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: t.isDark
                            ? const Color(0x1AFFFFFF)
                            : const Color(0x1A0F172A),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Skip →',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 112,
                    height: 112,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _haloController,
                          builder: (context, _) {
                            final p = _haloController.value;
                            final scale = 0.88 + (0.57 * p);
                            final opacity = (0.70 * (1.0 - p)).clamp(0.0, 1.0);
                            return Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: opacity,
                                child: Container(
                                  width: 112,
                                  height: 112,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: haloOuterBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: haloInnerBorder),
                          ),
                          alignment: Alignment.center,
                          child: AvatarBadge(
                            name: widget.displayName,
                            avatarIndex: widget.avatarIndex,
                            size: 74,
                            radius: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isRed
                        ? 'SESSION LOCKED & SECURED'
                        : 'SUTRADHAAR PERSONAL OS',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: primaryAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: t.textPrimary,
                        height: 1.2,
                      ),
                      children: [
                        TextSpan(
                          text: isRed ? 'Goodbye, ' : 'Welcome, ',
                        ),
                        TextSpan(
                          text: widget.displayName,
                          style: TextStyle(color: primaryAccent),
                        ),
                      ],
                    ),
                  ),
                  if (isRed)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Signing out safely...',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: t.isDark
                              ? const Color(0xD9FECDD3)
                              : const Color(0xCCBE123C),
                        ),
                      ),
                    ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    width: 144,
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          barColor,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: t.isDark
                          ? const Color(0xD9020617)
                          : const Color(0xE6FFFFFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: badgeBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: barColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              color: t.textSecondary,
                            ),
                            children: [
                              const TextSpan(text: 'Crafted by '),
                              TextSpan(
                                text: 'Aman Yadav',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: primaryAccent,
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
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isRed
                            ? 'Locking Android Keystore...'
                            : 'Loading your Profile...',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: t.textMuted,
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 6,
                    decoration: BoxDecoration(
                      color: t.isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: widget.progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(999),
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
    );
  }
}

class AuthFormScreen extends StatefulWidget {
  final SutradhaarIdController controller;

  const AuthFormScreen({
    super.key,
    required this.controller,
  });

  @override
  State<AuthFormScreen> createState() => _AuthFormScreenState();
}

class _AuthFormScreenState extends State<AuthFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _confirmCtrl;

  late final FocusNode _nameFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _passwordFocus;
  late final FocusNode _confirmFocus;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _nameCtrl = TextEditingController(text: c.fullName);
    _emailCtrl = TextEditingController(text: c.email);
    _passwordCtrl = TextEditingController(text: c.password);
    _confirmCtrl = TextEditingController(text: c.confirmPassword);

    _nameFocus = FocusNode();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
    _confirmFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant AuthFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllersFromState();
  }

  void _syncControllersFromState() {
    final c = widget.controller;
    if (_nameCtrl.text != c.fullName) {
      _nameCtrl.text = c.fullName;
      _nameCtrl.selection =
          TextSelection.collapsed(offset: _nameCtrl.text.length);
    }
    if (_emailCtrl.text != c.email) {
      _emailCtrl.text = c.email;
      _emailCtrl.selection =
          TextSelection.collapsed(offset: _emailCtrl.text.length);
    }
    if (_passwordCtrl.text != c.password) {
      _passwordCtrl.text = c.password;
      _passwordCtrl.selection =
          TextSelection.collapsed(offset: _passwordCtrl.text.length);
    }
    if (_confirmCtrl.text != c.confirmPassword) {
      _confirmCtrl.text = c.confirmPassword;
      _confirmCtrl.selection =
          TextSelection.collapsed(offset: _confirmCtrl.text.length);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncControllersFromState();
    final c = widget.controller;
    final SutradhaarIdTokens t = c.tokens;
    final isRegister = c.view == AppView.register;
    final strength = PasswordStrengthReport.evaluate(c.password);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x4010B981),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        LucideIcons.shieldCheck,
                        fallback: Icons.verified_user_outlined,
                        size: 18,
                        color: Color(0xFF020617),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Sutradhaar ID',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: t.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: t.emeraldSoftBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.emeraldSoftBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildSegmentPill(
                          label: 'Sign In',
                          selected: !isRegister,
                          tokens: t,
                          onTap: () => c.switchView(
                            AppView.login,
                            direction: SlideDirection.back,
                          ),
                        ),
                        _buildSegmentPill(
                          label: 'Sign Up',
                          selected: isRegister,
                          tokens: t,
                          onTap: () => c.switchView(
                            AppView.register,
                            direction: SlideDirection.forward,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  ThemeToggleButton(
                    tokens: t,
                    onToggle: c.toggleDarkMode,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            isRegister ? 'Create account' : 'Welcome back',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isRegister
                ? 'Set up your secure Android workspace.'
                : 'Sign in with Fingerprint, social, or email.',
            style: TextStyle(
              fontSize: 12,
              color: t.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          TactilePressButton(
            pressedScale: 0.98,
            onTap: c.openBiometricSheet,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: t.isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: t.isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFF0F172A),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    LucideIcons.fingerprint,
                    fallback: Icons.fingerprint,
                    size: 16,
                    color: Color(0xFF34D399),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Sign in with Fingerprint / Biometrics',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSocialButton(
                  tokens: t,
                  isLoading: c.loadingProvider == 'Google',
                  disabled: c.loadingProvider != null,
                  onTap: () => c.triggerSocialAuth('Google'),
                  iconWidget: const CustomPaint(
                    size: Size(16, 16),
                    painter: GoogleLogoPainter(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSocialButton(
                  tokens: t,
                  isLoading: c.loadingProvider == 'GitHub',
                  disabled: c.loadingProvider != null,
                  onTap: () => c.triggerSocialAuth('GitHub'),
                  iconWidget: CustomPaint(
                    size: Size(16, 16),
                    painter: GitHubLogoPainter(color: t.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSocialButton(
                  tokens: t,
                  isLoading: c.loadingProvider == 'Apple',
                  disabled: c.loadingProvider != null,
                  onTap: () => c.triggerSocialAuth('Apple'),
                  iconWidget: CustomPaint(
                    size: Size(16, 16),
                    painter: AppleLogoPainter(color: t.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Divider(color: t.dividerColor, thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'OR EMAIL',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: t.textPlaceholder,
                  ),
                ),
              ),
              Expanded(child: Divider(color: t.dividerColor, thickness: 1)),
            ],
          ),
          const SizedBox(height: 14),
          ShakeContainer(
            shakeTrigger: c.shakeCounter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isRegister) ...[
                  SutradhaarTextField(
                    controller: _nameCtrl,
                    focusNode: _nameFocus,
                    tokens: t,
                    label: 'Full Name',
                    placeholder: 'Enter your full name',
                    prefixIcon: LucideIcons.user,
                    prefixFallback: Icons.person_outline,
                    errorText: c.errors['fullName'],
                    textInputAction: TextInputAction.next,
                    onChanged: c.setFullName,
                    onBlur: () => c.markFieldTouched('fullName', _nameCtrl.text),
                    onSubmitted: (_) => _emailFocus.requestFocus(),
                  ),
                  const SizedBox(height: 14),
                ],
                SutradhaarTextField(
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  tokens: t,
                  label: 'Email Address',
                  placeholder: 'you@example.com',
                  prefixIcon: LucideIcons.mail,
                  prefixFallback: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  errorText: c.errors['email'],
                  textInputAction: TextInputAction.next,
                  onChanged: c.setEmail,
                  onBlur: () => c.markFieldTouched('email', _emailCtrl.text),
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    if (!isRegister)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => c.switchView(
                          AppView.forgot,
                          direction: SlideDirection.forward,
                        ),
                        child: Text(
                          'Forgot?',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: t.indigoAccent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                SutradhaarTextField(
                  controller: _passwordCtrl,
                  focusNode: _passwordFocus,
                  tokens: t,
                  label: '',
                  placeholder: '••••••••••••',
                  prefixIcon: LucideIcons.lock,
                  prefixFallback: Icons.lock_outline,
                  obscureText: !c.showPassword,
                  showPasswordToggle: true,
                  onTogglePassword: c.toggleShowPassword,
                  errorText: c.errors['password'],
                  textInputAction: isRegister
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onChanged: c.setPassword,
                  onBlur: () =>
                      c.markFieldTouched('password', _passwordCtrl.text),
                  onSubmitted: (_) {
                    if (isRegister) {
                      _confirmFocus.requestFocus();
                    } else {
                      c.submitPrimaryForm();
                    }
                  },
                ),
                if (!isRegister && c.isLoginLocked) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0x1AEF4444),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x4DEF4444)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Too many wrong passwords',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.loginCountdownLabel,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Please wait before trying again',
                          style: TextStyle(fontSize: 11, color: t.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isRegister && c.password.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: t.isDark
                          ? const Color(0x991E293B)
                          : const Color(0xCCF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.inputBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Strength',
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textMuted,
                              ),
                            ),
                            Text(
                              strength.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: strength.textColor(t.isDark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: List.generate(4, (idx) {
                            final level = idx + 1;
                            final active = strength.score >= level;
                            return Expanded(
                              child: Container(
                                height: 4,
                                margin: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                                decoration: BoxDecoration(
                                  color: active
                                      ? strength.color(t.isDark)
                                      : (t.isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFE2E8F0)),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildRequirementItem(
                                ok: strength.hasLength,
                                label: '6+ chars',
                                tokens: t,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _buildRequirementItem(
                                ok: strength.hasUppercase,
                                label: 'Uppercase',
                                tokens: t,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: _buildRequirementItem(
                                ok: strength.hasNumber,
                                label: 'Number',
                                tokens: t,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _buildRequirementItem(
                                ok: strength.hasSpecial,
                                label: 'Symbol',
                                tokens: t,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (isRegister) ...[
                  const SizedBox(height: 14),
                  SutradhaarTextField(
                    controller: _confirmCtrl,
                    focusNode: _confirmFocus,
                    tokens: t,
                    label: 'Confirm Password',
                    placeholder: 'Re-enter password',
                    prefixIcon: LucideIcons.lock,
                    prefixFallback: Icons.lock_outline,
                    obscureText: !c.showPassword,
                    errorText: c.errors['confirmPassword'],
                    textInputAction: TextInputAction.done,
                    onChanged: c.setConfirmPassword,
                    onBlur: () =>
                        c.markFieldTouched('confirmPassword', _confirmCtrl.text),
                    onSubmitted: (_) => c.submitPrimaryForm(),
                  ),
                ],
                const SizedBox(height: 12),
                if (!isRegister)
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: c.rememberMe,
                          activeColor: const Color(0xFF4F46E5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          onChanged: (val) => c.setRememberMe(val ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => c.setRememberMe(!c.rememberMe),
                        child: Text(
                          'Keep signed in on Android',
                          style: TextStyle(
                            fontSize: 12,
                            color: t.textMuted,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: c.acceptTerms,
                              activeColor: const Color(0xFF4F46E5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              onChanged: (val) => c.setAcceptTerms(val ?? false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Wrap(
                              children: [
                                Text(
                                  'I agree to the ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textMuted,
                                  ),
                                ),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      c.openLegalSheet(LegalSheetType.terms),
                                  child: Text(
                                    'Terms',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: t.indigoAccent,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text(
                                  ' & ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textMuted,
                                  ),
                                ),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      c.openLegalSheet(LegalSheetType.privacy),
                                  child: Text(
                                    'Privacy Policy',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: t.indigoAccent,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (c.errors['terms'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              const AppIcon(
                                LucideIcons.circleAlert,
                                fallback: Icons.error_outline,
                                size: 12,
                                color: Color(0xFFF43F5E),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                c.errors['terms']!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFF43F5E),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                TactilePressButton(
                  pressedScale: 0.98,
                  onTap: c.isLoading ? null : c.submitPrimaryForm,
                  child: AnimatedOpacity(
                    opacity: c.isLoading ? 0.8 : 1.0,
                    duration: const Duration(milliseconds: 150),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF34D399),
                            Color(0xFF10B981),
                            Color(0xFF2DD4BF),
                          ],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x4010B981),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (c.isLoading) ...[
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF020617),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isRegister
                                  ? 'Creating Account...'
                                  : 'Signing In...',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF020617),
                              ),
                            ),
                          ] else ...[
                            Text(
                              isRegister ? 'Create Account' : 'Sign In',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF020617),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const AppIcon(
                              LucideIcons.arrowRight,
                              fallback: Icons.arrow_forward,
                              size: 16,
                              color: Color(0xFF020617),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentPill({
    required String label,
    required bool selected,
    required SutradhaarIdTokens tokens,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? (tokens.isDark
                  ? const Color(0xFF34D399)
                  : const Color(0xFF10B981))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? (tokens.isDark ? const Color(0xFF020617) : Colors.white)
                : tokens.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required SutradhaarIdTokens tokens,
    required bool isLoading,
    required bool disabled,
    required VoidCallback onTap,
    required Widget iconWidget,
  }) {
    return TactilePressButton(
      pressedScale: 0.95,
      onTap: disabled ? null : onTap,
      child: AnimatedOpacity(
        opacity: disabled && !isLoading ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: tokens.isDark
                ? const Color(0xB31E293B)
                : const Color(0xE6F1F5F9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.inputBorder),
          ),
          alignment: Alignment.center,
          child: SizedBox(
            height: 16,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF6366F1),
                        ),
                      ),
                    )
                  : iconWidget,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementItem({
    required bool ok,
    required String label,
    required SutradhaarIdTokens tokens,
  }) {
    final activeColor =
        tokens.isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
    return Row(
      children: [
        if (ok)
          AppIcon(
            LucideIcons.check,
            fallback: Icons.check,
            size: 12,
            color: activeColor,
          )
        else
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.isDark
                    ? const Color(0xFF475569)
                    : const Color(0xFFCBD5E1),
              ),
            ),
          ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: ok ? FontWeight.w500 : FontWeight.w400,
              color: ok ? activeColor : tokens.textPlaceholder,
            ),
          ),
        ),
      ],
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  final SutradhaarIdController controller;

  const ForgotPasswordScreen({
    super.key,
    required this.controller,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController _emailCtrl;
  late final FocusNode _emailFocus;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.controller.email);
    _emailFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant ForgotPasswordScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_emailCtrl.text != widget.controller.email) {
      _emailCtrl.text = widget.controller.email;
      _emailCtrl.selection =
          TextSelection.collapsed(offset: _emailCtrl.text.length);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final SutradhaarIdTokens t = c.tokens;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TactilePressButton(
                pressedScale: 0.94,
                onTap: () {
                  IdFeedbackService.lightImpact();
                  c.switchView(AppView.login, direction: SlideDirection.back);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.isDark ? const Color(0xCC1E293B) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.inputBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(
                    LucideIcons.arrowLeft,
                    fallback: Icons.arrow_back,
                    size: 16,
                    color: t.textSecondary,
                  ),
                ),
              ),
              ThemeToggleButton(tokens: t, onToggle: c.toggleDarkMode),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0x1A06B6D4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x3306B6D4)),
              ),
              alignment: Alignment.center,
              child: const AppIcon(
                LucideIcons.shieldAlert,
                fallback: Icons.gpp_maybe_outlined,
                size: 24,
                color: Color(0xFF06B6D4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Reset password',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter your account email and we will send an instant recovery link.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: t.textMuted,
            ),
          ),
          if (c.isResetLocked) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0x1AEF4444),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x4DEF4444)),
              ),
              child: Column(
                children: [
                  const Text(
                    'Daily reset limit reached (2/2)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.resetCountdownLabel,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Wait before requesting another reset link',
                    style: TextStyle(fontSize: 11, color: t.textMuted),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          ShakeContainer(
            shakeTrigger: c.shakeCounter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SutradhaarTextField(
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  tokens: t,
                  label: 'Email Address',
                  placeholder: 'you@example.com',
                  prefixIcon: LucideIcons.mail,
                  prefixFallback: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  errorText: c.errors['email'],
                  onChanged: c.setEmail,
                  onBlur: () => c.markFieldTouched('email', _emailCtrl.text),
                  onSubmitted: (_) => c.submitPrimaryForm(),
                ),
                const SizedBox(height: 16),
                TactilePressButton(
                  pressedScale: 0.98,
                  onTap: c.isLoading ? null : c.submitPrimaryForm,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF0891B2)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x404F46E5),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: c.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Send Recovery Link',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              AppIcon(
                                LucideIcons.arrowRight,
                                fallback: Icons.arrow_forward,
                                size: 16,
                                color: Colors.white,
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
    );
  }
}

class TwoFactorOtpScreen extends StatefulWidget {
  final SutradhaarIdController controller;

  const TwoFactorOtpScreen({
    super.key,
    required this.controller,
  });

  @override
  State<TwoFactorOtpScreen> createState() => _TwoFactorOtpScreenState();
}

class _TwoFactorOtpScreenState extends State<TwoFactorOtpScreen> {
  late final List<TextEditingController> _digitCtrls;
  late final List<FocusNode> _digitFocusNodes;

  @override
  void initState() {
    super.initState();
    _digitCtrls = List.generate(
      6,
      (i) => TextEditingController(text: widget.controller.otp[i]),
    );
    _digitFocusNodes = List.generate(6, (_) => FocusNode());
  }

  @override
  void didUpdateWidget(covariant TwoFactorOtpScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (int i = 0; i < 6; i++) {
      final expected = widget.controller.otp[i];
      if (_digitCtrls[i].text != expected) {
        _digitCtrls[i].text = expected;
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _digitCtrls) {
      ctrl.dispose();
    }
    for (final node in _digitFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleDigitInput(int index, String rawValue) {
    final digitsOnly = rawValue.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 1) {
      final slice =
          digitsOnly.length > 6 ? digitsOnly.substring(0, 6) : digitsOnly;
      widget.controller.pasteOtpDigits(slice);
      for (int i = 0; i < 6; i++) {
        _digitCtrls[i].text = i < slice.length ? slice[i] : '';
      }
      final nextIdx = (slice.length - 1).clamp(0, 5);
      _digitFocusNodes[nextIdx].requestFocus();
      IdFeedbackService.lightImpact();
      return;
    }

    final single =
        digitsOnly.isEmpty ? '' : digitsOnly.substring(digitsOnly.length - 1);
    _digitCtrls[index].text = single;
    widget.controller.setOtpDigit(index, single);

    if (single.isNotEmpty) {
      IdFeedbackService.lightImpact();
      if (index < 5) {
        _digitFocusNodes[index + 1].requestFocus();
      }
    } else if (index > 0) {
      IdFeedbackService.selection();
      _digitFocusNodes[index - 1].requestFocus();
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _digitCtrls[index].text.isEmpty &&
        index > 0) {
      IdFeedbackService.selection();
      _digitFocusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final SutradhaarIdTokens t = c.tokens;
    final targetLabel =
        c.email.trim().isNotEmpty ? c.email.trim() : 'your device';

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TactilePressButton(
                pressedScale: 0.94,
                onTap: () {
                  IdFeedbackService.lightImpact();
                  c.switchView(AppView.login, direction: SlideDirection.back);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.isDark ? const Color(0xCC1E293B) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.inputBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(
                    LucideIcons.arrowLeft,
                    fallback: Icons.arrow_back,
                    size: 16,
                    color: t.textSecondary,
                  ),
                ),
              ),
              ThemeToggleButton(tokens: t, onToggle: c.toggleDarkMode),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0x1A6366F1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x336366F1)),
              ),
              alignment: Alignment.center,
              child: const AppIcon(
                LucideIcons.keyRound,
                fallback: Icons.vpn_key_outlined,
                size: 24,
                color: Color(0xFF6366F1),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Enter 6-digit code',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: t.textMuted,
              ),
              children: [
                const TextSpan(text: 'We sent a verification code to '),
                TextSpan(
                  text: targetLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ShakeContainer(
            shakeTrigger: c.shakeCounter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: List.generate(6, (index) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: index < 5 ? 8 : 0),
                        child: Focus(
                          onKeyEvent: (_, event) => _handleKeyEvent(index, event),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: t.inputBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: t.inputBorder),
                            ),
                            alignment: Alignment.center,
                            child: TextField(
                              controller: _digitCtrls[index],
                              focusNode: _digitFocusNodes[index],
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              textInputAction: index < 5
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onChanged: (val) => _handleDigitInput(index, val),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                TactilePressButton(
                  pressedScale: 0.98,
                  onTap: c.isLoading ? null : c.verifyOtp,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF0891B2)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x404F46E5),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: c.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Verify & Continue',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              AppIcon(
                                LucideIcons.arrowRight,
                                fallback: Icons.arrow_forward,
                                size: 16,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      IdFeedbackService.selection();
                      c.showToast('New code sent via SMS', type: ToastType.info);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Resend SMS Code',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.indigoAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileDashboardScreen extends StatefulWidget {
  final SutradhaarIdController controller;

  const ProfileDashboardScreen({
    super.key,
    required this.controller,
  });

  @override
  State<ProfileDashboardScreen> createState() => _ProfileDashboardScreenState();
}

class _ProfileDashboardScreenState extends State<ProfileDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final session = c.sessionData;
    final SutradhaarIdTokens t = c.tokens;
    if (session == null) return const SizedBox.shrink();

    final formattedName = _capitalizeWords(session.name);
    final emailDisplay =
        session.email.trim().isNotEmpty ? session.email.trim() : 'Not added';
    final phoneDisplay =
        session.phone.trim().isNotEmpty ? session.phone.trim() : 'Not added';
    final locationDisplay = session.location.trim().isNotEmpty
        ? session.location.trim()
        : 'Not added';

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: t.isDark
                          ? const Color(0xFF34D399)
                          : const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3310B981),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      LucideIcons.shieldCheck,
                      fallback: Icons.verified_user_outlined,
                      size: 16,
                      color: t.isDark ? const Color(0xFF020617) : Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sutradhaar ID Profile',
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: t.isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0x2610B981),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: t.isDark
                            ? const Color(0x4034D399)
                            : const Color(0x4D10B981),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FadeTransition(
                          opacity: Tween<double>(begin: 0.35, end: 1.0)
                              .animate(_pulseCtrl),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF10B981),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: t.emeraldText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  ThemeToggleButton(
                    tokens: t,
                    onToggle: c.toggleDarkMode,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardGradient,
              ),
              border: Border.all(color: t.emeraldCardBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Positioned(
                    right: -24,
                    top: -24,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0x2634D399),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x2634D399),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: t.isDark
                                    ? const Color(0x2634D399)
                                    : const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: t.isDark
                                      ? const Color(0x4D34D399)
                                      : const Color(0xFFA7F3D0),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    LucideIcons.crown,
                                    fallback: Icons.workspace_premium,
                                    size: 12,
                                    color: t.isDark
                                        ? const Color(0xFFFCD34D)
                                        : const Color(0xFFF59E0B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    session.membershipTier.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.7,
                                      color: t.emeraldText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TactilePressButton(
                              pressedScale: 0.9,
                              onTap: c.toggleDailyStreakCheckIn,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: session.checkedInToday
                                      ? t.amberSoftBg
                                      : (t.isDark
                                          ? const Color(0x0DFFFFFF)
                                          : const Color(0xFFF1F5F9)),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: session.checkedInToday
                                        ? t.amberSoftBorder
                                        : (t.isDark
                                            ? const Color(0x26FFFFFF)
                                            : const Color(0xFFE2E8F0)),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: session.checkedInToday ? 1.1 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 180),
                                      child: AppIcon(
                                        LucideIcons.flame,
                                        fallback: Icons.local_fire_department,
                                        size: 14,
                                        color: session.checkedInToday
                                            ? t.amberAccent
                                            : (t.isDark
                                                ? const Color(0xFF6EE7B7)
                                                : const Color(0xFF64748B)),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${session.currentStreak}d Streak',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                        color: session.checkedInToday
                                            ? t.amberText
                                            : (t.isDark
                                                ? const Color(0xFF6EE7B7)
                                                : const Color(0xFF475569)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  AvatarBadge(
                                    name: session.name,
                                    avatarIndex: session.avatarIndex,
                                    size: 54,
                                    radius: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          formattedName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: t.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '@${session.username}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: t.emeraldPrimary,
                                          ),
                                        ),
                                        if (session.memberSince.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 2),
                                            child: Text(
                                              'Member since ${session.memberSince}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: t.textMuted,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TactilePressButton(
                              pressedScale: 0.94,
                              onTap: c.openEditProfile,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.isDark
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFF10B981),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x3310B981),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(
                                      LucideIcons.pencil,
                                      fallback: Icons.edit_outlined,
                                      size: 12,
                                      color: t.isDark
                                          ? const Color(0xFF020617)
                                          : Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Edit',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: t.isDark
                                            ? const Color(0xFF020617)
                                            : Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (session.bio.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.only(top: 10),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: t.isDark
                                      ? const Color(0x2610B981)
                                      : const Color(0xFFF1F5F9),
                                ),
                              ),
                            ),
                            child: Text(
                              session.bio,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.45,
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: t.subtlePanelBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: t.subtlePanelBorder),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'STREAK HISTORY',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.7,
                                      color: t.emeraldText,
                                    ),
                                  ),
                                  Text(
                                    session.checkedInToday
                                        ? 'Auto-tracked today 🔥'
                                        : 'Auto streak active',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: t.amberText,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: List.generate(
                                  session.weekHistory.length,
                                  (idx) {
                                    final entry = session.weekHistory[idx];
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: idx <
                                                  session.weekHistory.length - 1
                                              ? 6
                                              : 0,
                                        ),
                                        child: Column(
                                          children: [
                                            Container(
                                              width: 28,
                                              height: 28,
                                              decoration: BoxDecoration(
                                                color: entry.done
                                                    ? t.emeraldSoftBg
                                                    : (t.isDark
                                                        ? const Color(0x08FFFFFF)
                                                        : Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: entry.done
                                                      ? t.emeraldSoftBorder
                                                      : (t.isDark
                                                          ? const Color(
                                                              0x1AFFFFFF)
                                                          : const Color(
                                                              0xFFE2E8F0)),
                                                ),
                                              ),
                                              alignment: Alignment.center,
                                              child: entry.done
                                                  ? AppIcon(
                                                      LucideIcons.flame,
                                                      fallback: Icons
                                                          .local_fire_department,
                                                      size: 14,
                                                      color: t.amberAccent,
                                                    )
                                                  : Text(
                                                      '•',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: t.textMuted,
                                                      ),
                                                    ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              entry.day,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: t.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.only(top: 8),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: t.subtlePanelBorder,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildStreakMetricCell(
                                        icon: LucideIcons.flame,
                                        fallback: Icons.local_fire_department,
                                        iconColor: t.amberAccent,
                                        valueText: '${session.currentStreak}d',
                                        valueColor: t.amberText,
                                        label: 'Current',
                                        labelColor: t.textMuted,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 28,
                                      color: t.subtlePanelBorder,
                                    ),
                                    Expanded(
                                      child: _buildStreakMetricCell(
                                        icon: LucideIcons.trophy,
                                        fallback: Icons.emoji_events_outlined,
                                        iconColor: t.emeraldPrimary,
                                        valueText: '${session.bestStreak}d',
                                        valueColor: t.emeraldText,
                                        label: 'Best Streak',
                                        labelColor: t.textMuted,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 28,
                                      color: t.subtlePanelBorder,
                                    ),
                                    Expanded(
                                      child: _buildStreakMetricCell(
                                        icon: LucideIcons.calendarCheck,
                                        fallback: Icons.event_available_outlined,
                                        iconColor: t.emeraldPrimary,
                                        valueText: '${session.totalDays}d',
                                        valueColor: t.emeraldText,
                                        label: 'Total Days',
                                        labelColor: t.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: t.isDark
                                    ? const Color(0x2610B981)
                                    : const Color(0xFFF1F5F9),
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Session Token',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textMuted,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: t.isDark
                                      ? const Color(0x66000000)
                                      : const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: t.isDark
                                        ? const Color(0x2610B981)
                                        : const Color(0xFFA7F3D0),
                                  ),
                                ),
                                child: Text(
                                  session.token,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: t.emeraldText,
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
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardGradient,
              ),
              border: Border.all(color: t.emeraldCardBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACCOUNT DETAILS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: t.emeraldPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                _buildAccountDetailRow(
                  icon: LucideIcons.mail,
                  fallback: Icons.mail_outline,
                  label: 'Email Address',
                  value: emailDisplay,
                  tokens: t,
                ),
                const SizedBox(height: 10),
                _buildAccountDetailRow(
                  icon: LucideIcons.phone,
                  fallback: Icons.phone_outlined,
                  label: 'Phone Number',
                  value: phoneDisplay,
                  tokens: t,
                ),
                const SizedBox(height: 10),
                _buildAccountDetailRow(
                  icon: LucideIcons.mapPin,
                  fallback: Icons.location_on_outlined,
                  label: 'Location',
                  value: locationDisplay,
                  tokens: t,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: t.cardGradient,
                    ),
                    border: Border.all(color: t.emeraldCardBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: t.emeraldSoftBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          LucideIcons.keyRound,
                          fallback: Icons.vpn_key_outlined,
                          size: 14,
                          color: t.emeraldPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Auth Method',
                        style: TextStyle(
                          fontSize: 10,
                          color: t.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        session.method,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: t.cardGradient,
                    ),
                    border: Border.all(color: t.emeraldCardBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: t.emeraldSoftBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: AppIcon(
                              LucideIcons.smartphone,
                              fallback: Icons.smartphone_outlined,
                              size: 14,
                              color: t.emeraldPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1A10B981),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              c.deviceInfo.os,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: t.emeraldText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Device (${c.deviceInfo.source})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: t.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.deviceInfo.model,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardGradient,
              ),
              border: Border.all(color: t.emeraldCardBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSecuritySwitchRow(
                  icon: LucideIcons.shield,
                  fallback: Icons.security_outlined,
                  title: 'Two-Factor Auth (2FA)',
                  subtitle: 'Verify new sign-in sessions',
                  value: session.twoFactor,
                  tokens: t,
                  onTap: c.toggleTwoFactor,
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: t.isDark
                      ? const Color(0x1AFFFFFF)
                      : const Color(0xFFF1F5F9),
                ),
                _buildSecuritySwitchRow(
                  icon: LucideIcons.fingerprint,
                  fallback: Icons.fingerprint,
                  title: 'Android Biometrics',
                  subtitle: 'StrongBox fingerprint passkey',
                  value: session.biometricEnabled,
                  tokens: t,
                  onTap: c.toggleBiometricEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TactilePressButton(
            pressedScale: 0.98,
            onTap: c.openEditProfile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: t.isDark
                    ? const Color(0xFF34D399)
                    : const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3310B981),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    LucideIcons.pencil,
                    fallback: Icons.edit_outlined,
                    size: 16,
                    color: t.isDark ? const Color(0xFF020617) : Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: t.isDark ? const Color(0xFF020617) : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TactilePressButton(
            pressedScale: 0.98,
            onTap: () => _showChangePasswordSheet(context, c),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: t.isDark
                    ? const Color(0x1F38BDF8)
                    : const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: t.isDark
                      ? const Color(0x4038BDF8)
                      : const Color(0xFFBAE6FD),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    LucideIcons.keyRound,
                    fallback: Icons.lock_reset_outlined,
                    size: 16,
                    color: t.isDark
                        ? const Color(0xFF38BDF8)
                        : const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Change Password',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: t.isDark
                          ? const Color(0xFF38BDF8)
                          : const Color(0xFF0284C7),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TactilePressButton(
            pressedScale: 0.98,
            onTap: () async {
              final choice = await showDialog<String>(
                context: context,
                barrierColor: Colors.black.withValues(alpha: t.isDark ? 0.65 : 0.45),
                builder: (ctx) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: t.isDark ? const Color(0xFF111827) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: t.isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: t.isDark ? 0.45 : 0.12),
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
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: t.roseSoftBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: t.roseSoftBorder),
                              ),
                              child: Icon(
                                Icons.logout_rounded,
                                size: 20,
                                color: t.isDark
                                    ? const Color(0xFFFB7185)
                                    : const Color(0xFFE11D48),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sign out?',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: t.isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Backup before you leave',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: t.isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: t.isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: t.isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            'Do you want to create a backup of your data before signing out?',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                              color: t.isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(ctx).pop('backup'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            backgroundColor: const Color(0xFF059669),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                          label: const Text(
                            'Backup & Sign out',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop('no_backup'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            side: BorderSide(color: t.roseSoftBorder),
                            foregroundColor: t.isDark
                                ? const Color(0xFFFB7185)
                                : const Color(0xFFE11D48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Sign out without backup',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(null),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: t.isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              if (choice == 'backup') {
                await c.signOut(withBackup: true);
              } else if (choice == 'no_backup') {
                await c.signOut(withBackup: false);
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: t.roseSoftBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.roseSoftBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    LucideIcons.logOut,
                    fallback: Icons.logout,
                    size: 16,
                    color: t.roseText,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sign Out',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.roseText,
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

  String _capitalizeWords(String raw) {
    return raw
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  Widget _buildStreakMetricCell({
    required IconData icon,
    required IconData fallback,
    required Color iconColor,
    required String valueText,
    required Color valueColor,
    required String label,
    required Color labelColor,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, fallback: fallback, size: 12, color: iconColor),
            const SizedBox(width: 4),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: valueColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountDetailRow({
    required IconData icon,
    required IconData fallback,
    required String label,
    required String value,
    required SutradhaarIdTokens tokens,
  }) {
    return Row(
      children: [
        AppIcon(
          icon,
          fallback: fallback,
          size: 14,
          color: tokens.emeraldPrimary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.1,
                  color: tokens.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecuritySwitchRow({
    required IconData icon,
    required IconData fallback,
    required String title,
    required String subtitle,
    required bool value,
    required SutradhaarIdTokens tokens,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                AppIcon(
                  icon,
                  fallback: fallback,
                  size: 16,
                  color: tokens.emeraldPrimary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 40,
              height: 22,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: value
                    ? (tokens.isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF10B981))
                    : (tokens.isDark
                        ? const Color(0x26FFFFFF)
                        : const Color(0xFFE2E8F0)),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.isDark ? const Color(0xFF020617) : Colors.white,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x24000000),
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showChangePasswordSheet(
  BuildContext context,
  SutradhaarIdController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: _ChangePasswordModalSheet(controller: controller),
    ),
  );
}

class _ChangePasswordModalSheet extends StatefulWidget {
  final SutradhaarIdController controller;
  const _ChangePasswordModalSheet({required this.controller});

  @override
  State<_ChangePasswordModalSheet> createState() =>
      __ChangePasswordModalSheetState();
}

class __ChangePasswordModalSheetState
    extends State<_ChangePasswordModalSheet> {
  final TextEditingController _currentPasswordCtrl = TextEditingController();
  final TextEditingController _newPasswordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final ok = await widget.controller.changePasswordInFirebase(
      currentPassword: _currentPasswordCtrl.text,
      newPassword: _newPasswordCtrl.text,
      confirmPassword: _confirmPasswordCtrl.text,
    );
    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.controller.tokens;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: t.isDark ? const Color(0xFF0D121F) : const Color(0xFFFFFFFF),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: t.emeraldCardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: t.textMuted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.isDark
                        ? const Color(0x2638BDF8)
                        : const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(
                    LucideIcons.keyRound,
                    fallback: Icons.lock_reset_outlined,
                    size: 18,
                    color: t.isDark
                        ? const Color(0xFF38BDF8)
                        : const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Change Account Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Verify current password to update Firebase credential',
                        style: TextStyle(
                          fontSize: 11,
                          color: t.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    color: t.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Current Password',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _currentPasswordCtrl,
              obscureText: !_showCurrentPassword,
              style: TextStyle(fontSize: 13, color: t.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter your current password',
                hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                filled: true,
                fillColor: t.subtlePanelBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showCurrentPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 18,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(
                    () => _showCurrentPassword = !_showCurrentPassword,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'New Password',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _newPasswordCtrl,
              obscureText: !_showNewPassword,
              style: TextStyle(fontSize: 13, color: t.textPrimary),
              decoration: InputDecoration(
                hintText: 'Minimum 6 characters',
                hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                filled: true,
                fillColor: t.subtlePanelBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showNewPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 18,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(
                    () => _showNewPassword = !_showNewPassword,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Confirm New Password',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _confirmPasswordCtrl,
              obscureText: !_showConfirmPassword,
              style: TextStyle(fontSize: 13, color: t.textPrimary),
              decoration: InputDecoration(
                hintText: 'Re-enter new password',
                hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                filled: true,
                fillColor: t.subtlePanelBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: t.subtlePanelBorder),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showConfirmPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 18,
                    color: t.textMuted,
                  ),
                  onPressed: () => setState(
                    () => _showConfirmPassword = !_showConfirmPassword,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TactilePressButton(
              pressedScale: 0.98,
              onTap: _isSaving ? null : _handleSave,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: t.isDark
                      ? const Color(0xFF34D399)
                      : const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3310B981),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF020617),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            LucideIcons.check,
                            fallback: Icons.check_rounded,
                            size: 16,
                            color: t.isDark
                                ? const Color(0xFF020617)
                                : Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Save New Password',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: t.isDark
                                  ? const Color(0xFF020617)
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final SutradhaarIdController controller;

  const EditProfileScreen({
    super.key,
    required this.controller,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    final draft = widget.controller.draftProfile;
    _nameCtrl = TextEditingController(text: draft?.name ?? '');
    _usernameCtrl = TextEditingController(text: draft?.username ?? '');
    _emailCtrl = TextEditingController(text: draft?.email ?? '');
    _phoneCtrl = TextEditingController(text: draft?.phone ?? '');
    _locationCtrl = TextEditingController(text: draft?.location ?? '');
    _bioCtrl = TextEditingController(text: draft?.bio ?? '');
  }

  @override
  void didUpdateWidget(covariant EditProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final draft = widget.controller.draftProfile;
    if (draft != null) {
      if (_nameCtrl.text != draft.name) _nameCtrl.text = draft.name;
      if (_usernameCtrl.text != draft.username) {
        _usernameCtrl.text = draft.username;
      }
      if (_emailCtrl.text != draft.email) _emailCtrl.text = draft.email;
      if (_phoneCtrl.text != draft.phone) _phoneCtrl.text = draft.phone;
      if (_locationCtrl.text != draft.location) {
        _locationCtrl.text = draft.location;
      }
      if (_bioCtrl.text != draft.bio) _bioCtrl.text = draft.bio;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final draft = c.draftProfile;
    final SutradhaarIdTokens t = c.tokens;
    if (draft == null) return const SizedBox.shrink();

    final currentPreset = AvatarPreset.byIndex(draft.avatarIndex);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TactilePressButton(
                pressedScale: 0.94,
                onTap: () => c.switchView(
                  AppView.dashboard,
                  direction: SlideDirection.back,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: t.isDark ? const Color(0xFF0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: t.inputBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        LucideIcons.arrowLeft,
                        fallback: Icons.arrow_back,
                        size: 14,
                        color: t.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Back',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: t.textPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ThemeToggleButton(
                    tokens: t,
                    onToggle: c.toggleDarkMode,
                    compact: true,
                  ),
                  const SizedBox(width: 6),
                  TactilePressButton(
                    pressedScale: 0.94,
                    onTap: c.saveProfileChanges,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: t.isDark
                            ? const Color(0xFF34D399)
                            : const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.isDark
                              ? const Color(0xFF020617)
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardGradient,
              ),
              border: Border.all(color: t.emeraldCardBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                TactilePressButton(
                  pressedScale: 0.94,
                  onTap: c.cycleDraftAvatar,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarBadge(
                        name: draft.name,
                        avatarIndex: draft.avatarIndex,
                        size: 68,
                        radius: 22,
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: t.isDark
                                ? const Color(0xFF020617)
                                : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.emeraldCardBorder),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(
                            LucideIcons.camera,
                            fallback: Icons.camera_alt_outlined,
                            size: 14,
                            color: t.emeraldPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(AvatarPreset.presets.length, (idx) {
                    final preset = AvatarPreset.presets[idx];
                    final selected = draft.avatarIndex == idx;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        IdFeedbackService.selection();
                        c.updateDraftProfile(avatarIndex: idx);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 20,
                        height: 20,
                        margin: EdgeInsets.only(
                          right: idx < AvatarPreset.presets.length - 1 ? 6 : 0,
                        ),
                        transform: Matrix4.identity()
                          ..scale(selected ? 1.2 : 1.0),
                        transformAlignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [preset.from, preset.to],
                          ),
                          border: selected
                              ? Border.all(
                                  color: t.isDark
                                      ? Colors.white
                                      : const Color(0xFF10B981),
                                  width: 2,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcon(
                      LucideIcons.refreshCw,
                      fallback: Icons.refresh,
                      size: 12,
                      color: t.emeraldText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Avatar Theme: ${currentPreset.label}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.emeraldText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: t.cardGradient,
              ),
              border: Border.all(color: t.emeraldCardBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SutradhaarTextField(
                  controller: _nameCtrl,
                  tokens: t,
                  label: 'Display Name',
                  placeholder: 'Enter your display name',
                  prefixIcon: LucideIcons.user,
                  prefixFallback: Icons.person_outline,
                  emeraldFocus: true,
                  onChanged: (v) => c.updateDraftProfile(name: v),
                ),
                const SizedBox(height: 10),
                SutradhaarTextField(
                  controller: _usernameCtrl,
                  tokens: t,
                  label: 'Username',
                  placeholder: 'Enter username',
                  prefixIcon: LucideIcons.atSign,
                  prefixFallback: Icons.alternate_email,
                  emeraldFocus: true,
                  onChanged: (v) => c.updateDraftProfile(username: v),
                ),
                const SizedBox(height: 10),
                SutradhaarTextField(
                  controller: _emailCtrl,
                  tokens: t,
                  label: 'Email Address (Locked)',
                  placeholder: 'you@example.com',
                  prefixIcon: LucideIcons.mail,
                  prefixFallback: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  readOnly: true,
                  emeraldFocus: false,
                  onChanged: null,
                ),
                const SizedBox(height: 10),
                SutradhaarTextField(
                  controller: _phoneCtrl,
                  tokens: t,
                  label: 'Phone Number',
                  placeholder: 'Enter phone number',
                  prefixIcon: LucideIcons.phone,
                  prefixFallback: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  emeraldFocus: true,
                  onChanged: (v) => c.updateDraftProfile(phone: v),
                ),
                const SizedBox(height: 10),
                SutradhaarTextField(
                  controller: _locationCtrl,
                  tokens: t,
                  label: 'Location',
                  placeholder: 'City, Country',
                  prefixIcon: LucideIcons.mapPin,
                  prefixFallback: Icons.location_on_outlined,
                  emeraldFocus: true,
                  onChanged: (v) => c.updateDraftProfile(location: v),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bio',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    Text(
                      '${draft.bio.length}/120',
                      style: TextStyle(
                        fontSize: 10,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: t.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: t.inputBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.inputBorder),
                  ),
                  child: TextField(
                    controller: _bioCtrl,
                    maxLines: 2,
                    maxLength: 120,
                    onChanged: (v) {
                      final clipped = v.length > 120 ? v.substring(0, 120) : v;
                      if (clipped != v) {
                        _bioCtrl.text = clipped;
                        _bioCtrl.selection = TextSelection.collapsed(
                          offset: clipped.length,
                        );
                      }
                      c.updateDraftProfile(bio: clipped);
                    },
                    style: TextStyle(
                      fontSize: 12,
                      color: t.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Add a short bio...',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: t.textPlaceholder,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TactilePressButton(
            pressedScale: 0.98,
            onTap: c.saveProfileChanges,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: t.isDark
                    ? const Color(0xFF34D399)
                    : const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3310B981),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'Save Profile Changes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: t.isDark ? const Color(0xFF020617) : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// 9. EMBEDDABLE SHELL & MODAL SCREEN FOR SUTRADHAAR APP
// ----------------------------------------------------------------------------

class SutradhaarIdScreen extends StatefulWidget {
  final SutradhaarIdController controller;
  final bool showBackButton;
  final VoidCallback? onBack;

  const SutradhaarIdScreen({
    super.key,
    required this.controller,
    this.showBackButton = true,
    this.onBack,
  });

  @override
  State<SutradhaarIdScreen> createState() => _SutradhaarIdScreenState();
}

class _SutradhaarIdScreenState extends State<SutradhaarIdScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Color _resolveBgColor(SutradhaarIdController c, SutradhaarIdTokens t) {
    if (c.view == AppView.goodbye) return t.goodbyeBg;
    if (c.view == AppView.welcome) return t.welcomeBg;
    return t.scaffoldBg;
  }

  Widget _buildActiveScreen(SutradhaarIdController c) {
    switch (c.view) {
      case AppView.login:
      case AppView.register:
        return AuthFormScreen(controller: c);
      case AppView.forgot:
        return ForgotPasswordScreen(controller: c);
      case AppView.twoFactor:
        return TwoFactorOtpScreen(controller: c);
      case AppView.welcome:
        return InterstitialScreen(
          tokens: c.tokens,
          isGoodbye: false,
          isNewSignup: c.isNewSignup,
          displayName: c.sessionData?.name ??
              (c.fullName.trim().isNotEmpty ? c.fullName.trim() : 'User'),
          avatarIndex: c.sessionData?.avatarIndex ?? 0,
          progress: c.transitionProgress,
          onSkip: () => c.completeInterstitial(isWelcome: true),
        );
      case AppView.goodbye:
        return InterstitialScreen(
          tokens: c.tokens,
          isGoodbye: true,
          isNewSignup: false,
          displayName: c.sessionData?.name ??
              (c.fullName.trim().isNotEmpty ? c.fullName.trim() : 'User'),
          avatarIndex: c.sessionData?.avatarIndex ?? 0,
          progress: c.transitionProgress,
          onSkip: () => c.completeInterstitial(isWelcome: false),
        );
      case AppView.dashboard:
        return ProfileDashboardScreen(controller: c);
      case AppView.edit:
        return EditProfileScreen(controller: c);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final t = c.tokens;
        final bgColor = _resolveBgColor(c, t);
        final isInterstitial =
            c.view == AppView.welcome || c.view == AppView.goodbye;
        final dxBegin =
            c.slideDirection == SlideDirection.forward ? 0.06 : -0.06;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          color: bgColor,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              children: [
                if (!isInterstitial)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 256,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              t.ambientTopStart,
                              t.ambientTopMid,
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: isInterstitial
                                    ? (constraints.maxHeight - 48)
                                        .clamp(0.0, double.infinity)
                                    : 0.0,
                              ),
                              child: isInterstitial
                                  ? SizedBox(
                                      height: (constraints.maxHeight - 48)
                                          .clamp(0.0, double.infinity),
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 280),
                                        switchInCurve:
                                            const Cubic(0.22, 1.0, 0.36, 1.0),
                                        switchOutCurve: Curves.easeOut,
                                        transitionBuilder: (child, animation) {
                                          final slide = Tween<Offset>(
                                            begin: Offset(dxBegin, 0),
                                            end: Offset.zero,
                                          ).animate(animation);
                                          return SlideTransition(
                                            position: slide,
                                            child: FadeTransition(
                                              opacity: animation,
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: KeyedSubtree(
                                          key: ValueKey<AppView>(c.view),
                                          child: _buildActiveScreen(c),
                                        ),
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (widget.showBackButton &&
                                            !isInterstitial)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TactilePressButton(
                                          pressedScale: 0.94,
                                          onTap: widget.onBack ??
                                              () => Navigator.of(context)
                                                  .maybePop(),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: t.isDark
                                                  ? const Color(0xFF0F172A)
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border:
                                                  Border.all(color: t.inputBorder),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                AppIcon(
                                                  LucideIcons.arrowLeft,
                                                  fallback: Icons.arrow_back,
                                                  size: 14,
                                                  color: t.textSecondary,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Back to App',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: t.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 280),
                                    switchInCurve:
                                        const Cubic(0.22, 1.0, 0.36, 1.0),
                                    switchOutCurve: Curves.easeOut,
                                    transitionBuilder: (child, animation) {
                                      final slide = Tween<Offset>(
                                        begin: Offset(dxBegin, 0),
                                        end: Offset.zero,
                                      ).animate(animation);
                                      return SlideTransition(
                                        position: slide,
                                        child: FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: KeyedSubtree(
                                      key: ValueKey<AppView>(c.view),
                                      child: _buildActiveScreen(c),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                TopSnackbarBanner(
                  toast: c.androidToast,
                  tokens: t,
                  onDismiss: c.dismissToast,
                ),
                if (c.biometricSheetOpen)
                  BiometricPromptSheet(
                    tokens: t,
                    status: c.biometricStatus,
                    onScanTap: c.runFingerprintScan,
                    onDismiss: c.closeBiometricSheet,
                  ),
                if (c.legalSheet != null)
                  LegalPolicySheet(
                    tokens: t,
                    type: c.legalSheet!,
                    onAccept: () {
                      c.acceptLegalSheet();
                      _scrollToTop();
                    },
                    onClose: c.closeLegalSheet,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
