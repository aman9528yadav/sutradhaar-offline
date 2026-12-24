import 'dart:math' as math;
import 'package:flutter/material.dart';

class SutradhaarLogo extends StatelessWidget {
  final double size;
  final Color strokeColor;
  final Color accentColor;

  const SutradhaarLogo({
    super.key,
    this.size = 22,
    required this.strokeColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SutradhaarLogoPainter(
          strokeColor: strokeColor,
          accentColor: accentColor,
        ),
      ),
    );
  }
}

class _SutradhaarLogoPainter extends CustomPainter {
  final Color strokeColor;
  final Color accentColor;

  const _SutradhaarLogoPainter({
    required this.strokeColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double outerR = math.min(w, h) * 0.44;
    final double innerR = outerR * 0.46;

    final Paint hexPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, w * 0.085)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final Path outerHex = Path();
    final List<Offset> vertices = [];
    for (int i = 0; i < 6; i++) {
      final double angle = (math.pi / 3) * i - (math.pi / 2);
      final Offset pt = Offset(
        center.dx + outerR * math.cos(angle),
        center.dy + outerR * math.sin(angle),
      );
      vertices.add(pt);
      if (i == 0) {
        outerHex.moveTo(pt.dx, pt.dy);
      } else {
        outerHex.lineTo(pt.dx, pt.dy);
      }
    }
    outerHex.close();
    canvas.drawPath(outerHex, hexPaint);

    // Woven thread spokes connecting alternating vertices through inner node
    final Paint spokePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.065)
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i += 2) {
      final Offset v = vertices[i];
      final Offset mid = Offset(
        center.dx + innerR * math.cos((math.pi / 3) * i - (math.pi / 2)),
        center.dy + innerR * math.sin((math.pi / 3) * i - (math.pi / 2)),
      );
      canvas.drawLine(v, mid, spokePaint);
    }

    // Central Sutradhaar core dot
    final Paint coreFill = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, math.max(2.0, w * 0.13), coreFill);
  }

  @override
  bool shouldRepaint(covariant _SutradhaarLogoPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.accentColor != accentColor;
  }
}
