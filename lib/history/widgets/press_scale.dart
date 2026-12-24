import 'package:flutter/material.dart';

class PressScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final Duration duration;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  const PressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.95,
    this.duration = const Duration(milliseconds: 110),
    this.onTap,
    this.borderRadius,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final targetScale =
        (reduceMotion || !_isPressed) ? 1.0 : widget.pressedScale;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              _setPressed(false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: reduceMotion ? Duration.zero : widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
