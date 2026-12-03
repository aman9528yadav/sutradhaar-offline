import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/pocket_theme.dart';

class EmiDonutChart extends StatelessWidget {
  final double principalRatio;
  final double interestRatio;
  final String centerTopLabel;
  final String centerValue;

  const EmiDonutChart({
    super.key,
    required this.principalRatio,
    required this.interestRatio,
    required this.centerTopLabel,
    required this.centerValue,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: principalRatio.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, animatedPrincipal, _) {
        return SizedBox(
          width: 136,
          height: 136,
          child: CustomPaint(
            painter: _EmiDonutPainter(
              principalRatio: animatedPrincipal,
              interestRatio: interestRatio.clamp(0.0, 1.0),
              principalColor: tokens.accent,
              interestColor: tokens.warning,
              trackColor: tokens.surfaceMuted,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerTopLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        centerValue,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmiDonutPainter extends CustomPainter {
  final double principalRatio;
  final double interestRatio;
  final Color principalColor;
  final Color interestColor;
  final Color trackColor;

  const _EmiDonutPainter({
    required this.principalRatio,
    required this.interestRatio,
    required this.principalColor,
    required this.interestColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 13.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    final total = (principalRatio + interestRatio).clamp(0.0, 1.0);
    final pSweep = total > 0 ? (principalRatio / total) * math.pi * 2 : 0.0;
    final iSweep = total > 0 ? (interestRatio / total) * math.pi * 2 : 0.0;

    const startAngle = -math.pi / 2;

    if (pSweep > 0.01) {
      final pPaint = Paint()
        ..color = principalColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, pSweep, false, pPaint);
    }

    if (iSweep > 0.01) {
      final iPaint = Paint()
        ..color = interestColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle + pSweep, iSweep, false, iPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmiDonutPainter oldDelegate) {
    return oldDelegate.principalRatio != principalRatio ||
        oldDelegate.interestRatio != interestRatio ||
        oldDelegate.principalColor != principalColor ||
        oldDelegate.interestColor != interestColor ||
        oldDelegate.trackColor != trackColor;
  }
}
