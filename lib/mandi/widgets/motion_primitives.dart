import 'package:flutter/material.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme_tokens.dart';

class PressScaleBox extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;
  final Curve curve;
  final bool triggerHaptic;
  final BorderRadius? borderRadius;

  const PressScaleBox({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.duration = const Duration(milliseconds: 110),
    this.curve = Curves.easeOutCubic,
    this.triggerHaptic = false,
    this.borderRadius,
  });

  @override
  State<PressScaleBox> createState() => _PressScaleBoxState();
}

class _PressScaleBoxState extends State<PressScaleBox> {
  bool _pressed = false;

  void _setPressed(bool val) {
    if (widget.onTap == null || _pressed == val) return;
    setState(() => _pressed = val);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final targetScale =
        (widget.onTap != null && _pressed && !reduceMotion) ? widget.pressedScale : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _setPressed(false);
              if (widget.triggerHaptic) {
                FeedbackService.selection();
              }
              widget.onTap?.call();
            },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: reduceMotion ? Duration.zero : widget.duration,
        curve: widget.curve,
        child: widget.child,
      ),
    );
  }
}

class ThemedSurface extends StatelessWidget {
  final AppThemeTokens ui;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;

  const ThemedSurface({
    super.key,
    required this.ui,
    required this.child,
    this.padding,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor,
    this.borderColor,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? ui.cardBg,
        borderRadius: borderRadius,
        border: Border.all(color: borderColor ?? ui.cardBorder, width: 1),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
