import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/sutradhaar_theme.dart';

class SutradhaarMandalaEmblem extends StatelessWidget {
  final double size;

  const SutradhaarMandalaEmblem({
    super.key,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SutradhaarMandalaPainter(
          primaryGold: tokens.accentGold,
          saffron: tokens.accentSaffron,
          coreSurface: tokens.surfaceCard,
          borderColor: tokens.borderAccent,
        ),
      ),
    );
  }
}

class _SutradhaarMandalaPainter extends CustomPainter {
  final Color primaryGold;
  final Color saffron;
  final Color coreSurface;
  final Color borderColor;

  const _SutradhaarMandalaPainter({
    required this.primaryGold,
    required this.saffron,
    required this.coreSurface,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final outerBgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          saffron.withValues(alpha: 0.28),
          coreSurface,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, outerBgPaint);

    final ringPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius - 1.5, ringPaint);

    const petals = 8;
    for (int i = 0; i < petals; i++) {
      final angle = (2 * math.pi / petals) * i;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final petalPath = Path()
        ..moveTo(0, -radius * 0.22)
        ..quadraticBezierTo(
          radius * 0.24,
          -radius * 0.56,
          0,
          -radius * 0.82,
        )
        ..quadraticBezierTo(
          -radius * 0.24,
          -radius * 0.56,
          0,
          -radius * 0.22,
        )
        ..close();

      final petalPaint = Paint()
        ..color = i.isEven
            ? primaryGold.withValues(alpha: 0.85)
            : saffron.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;

      canvas.drawPath(petalPath, petalPaint);
      canvas.restore();
    }

    final innerCorePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryGold, saffron],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.28));

    canvas.drawCircle(center, radius * 0.24, innerCorePaint);
  }

  @override
  bool shouldRepaint(covariant _SutradhaarMandalaPainter oldDelegate) {
    return oldDelegate.primaryGold != primaryGold ||
        oldDelegate.saffron != saffron ||
        oldDelegate.coreSurface != coreSurface ||
        oldDelegate.borderColor != borderColor;
  }
}
