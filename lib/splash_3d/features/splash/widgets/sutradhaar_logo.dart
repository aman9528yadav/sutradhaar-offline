import 'package:flutter/material.dart';
import '../../../core/theme/sutradhaar_tokens.dart';

/// Exact vector recreation of the Sutradhaar squircle app icon
/// (`viewBox="0 0 1024 1024"`).
class SutradhaarLogoWidget extends StatelessWidget {
  final double size;

  const SutradhaarLogoWidget({
    super.key,
    this.size = 88.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SutradhaarLogoPainter(),
      ),
    );
  }
}

class _SutradhaarLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 1024.0;
    final sy = size.height / 1024.0;

    // 1. Rounded App Icon Squircle Base: x=68, y=68, w=888, h=888, rx=235
    final squircleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(68 * sx, 68 * sy, 888 * sx, 888 * sy),
      Radius.elliptical(235 * sx, 235 * sy),
    );

    final fillPaint = Paint()
      ..color = SutradhaarTokens.logoSquircleFill
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = SutradhaarTokens.logoSquircleStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0 * ((sx + sy) * 0.5)
      ..isAntiAlias = true;

    canvas.drawRRect(squircleRect, fillPaint);
    canvas.drawRRect(squircleRect, strokePaint);

    // 2. Top Burnt-Orange Ribbon Segment
    final topRibbon = Path()
      ..moveTo(392 * sx, 248 * sy)
      ..lineTo(734 * sx, 248 * sy)
      ..lineTo(692 * sx, 344 * sy)
      ..lineTo(484 * sx, 344 * sy)
      ..lineTo(434 * sx, 458 * sy)
      ..lineTo(300 * sx, 458 * sy)
      ..close();

    canvas.drawPath(
      topRibbon,
      Paint()
        ..color = SutradhaarTokens.logoTopRibbon
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // 3. Center Deep-Charcoal Diagonal Bar
    final centerBar = Path()
      ..moveTo(300 * sx, 458 * sy)
      ..lineTo(674 * sx, 458 * sy)
      ..lineTo(632 * sx, 554 * sy)
      ..lineTo(258 * sx, 554 * sy)
      ..close();

    canvas.drawPath(
      centerBar,
      Paint()
        ..color = SutradhaarTokens.logoCenterBar
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // 4. Bottom Warm-Amber Ribbon Segment
    final bottomRibbon = Path()
      ..moveTo(590 * sx, 554 * sy)
      ..lineTo(724 * sx, 554 * sy)
      ..lineTo(632 * sx, 764 * sy)
      ..lineTo(290 * sx, 764 * sy)
      ..lineTo(332 * sx, 668 * sy)
      ..lineTo(540 * sx, 668 * sy)
      ..close();

    canvas.drawPath(
      bottomRibbon,
      Paint()
        ..color = SutradhaarTokens.logoBottomRibbon
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _SutradhaarLogoPainter oldDelegate) => false;
}
