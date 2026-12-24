import 'dart:math' as math;
import 'package:flutter/material.dart';

class MandalaWatermarkPainter extends CustomPainter {
  const MandalaWatermarkPainter({
    required this.color,
    this.petals = 12,
  });

  final Color color;
  final int petals;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.84, size.height * 0.5);
    final maxRadius = math.min(size.width, size.height) * 0.72;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(center, maxRadius * 0.92, stroke);
    canvas.drawCircle(center, maxRadius * 0.64, stroke);
    canvas.drawCircle(center, maxRadius * 0.32, stroke);

    for (int i = 0; i < petals; i++) {
      final angle = (2 * math.pi * i) / petals;
      final tipX = center.dx + math.cos(angle) * maxRadius * 0.88;
      final tipY = center.dy + math.sin(angle) * maxRadius * 0.88;

      final leftAngle = angle - (math.pi / petals) * 0.85;
      final rightAngle = angle + (math.pi / petals) * 0.85;

      final ctrlR = maxRadius * 0.58;
      final leftPt = Offset(
        center.dx + math.cos(leftAngle) * ctrlR,
        center.dy + math.sin(leftAngle) * ctrlR,
      );
      final rightPt = Offset(
        center.dx + math.cos(rightAngle) * ctrlR,
        center.dy + math.sin(rightAngle) * ctrlR,
      );

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(leftPt.dx, leftPt.dy, tipX, tipY)
        ..quadraticBezierTo(rightPt.dx, rightPt.dy, center.dx, center.dy);

      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant MandalaWatermarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.petals != petals;
}

class ShakeWidget extends StatefulWidget {
  const ShakeWidget({
    super.key,
    required this.controller,
    required this.child,
  });

  final AnimationController controller;
  final Widget child;

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget> {
  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return widget.child;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final t = widget.controller.value;
        final damping = 1.0 - t;
        final dx = math.sin(t * math.pi * 7) * 9.0 * damping;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
