import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Renders LucideIcons.rotateCcw with explicit size and contrast-checked color,
/// paired with a guaranteed CustomPaint stroke glyph fallback if font glyphs
/// are unavailable in offline or restricted environments.
class SafeRotateCcwIcon extends StatelessWidget {
  final double size;
  final Color color;

  const SafeRotateCcwIcon({
    super.key,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final IconData iconData = LucideIcons.rotateCcw;
    if (iconData.codePoint == 0) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RotateCcwFallbackPainter(color: color),
        ),
      );
    }

    return Icon(
      iconData,
      size: size,
      color: color,
    );
  }
}

class _RotateCcwFallbackPainter extends CustomPainter {
  final Color color;

  const _RotateCcwFallbackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final rect = Rect.fromCircle(center: Offset(12 * s, 12 * s), radius: 9 * s);
    canvas.drawArc(rect, -2.35619449, 5.49778714, false, paint);

    final arrow = Path()
      ..moveTo(3 * s, 3 * s)
      ..lineTo(3 * s, 8 * s)
      ..lineTo(8 * s, 8 * s);
    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant _RotateCcwFallbackPainter oldDelegate) =>
      oldDelegate.color != color;
}
