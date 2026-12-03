import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/sutradhaar_tokens.dart';

/// Paints the 20x20 precision blueprint dot matrix across the splash background.
class BlueprintDotGridPainter extends CustomPainter {
  const BlueprintDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dotPaint = Paint()
      ..color = SutradhaarTokens.blueprintDot
      ..style = PaintingStyle.fill;

    const double spacing = 20.0;
    const double radius = 1.0;

    for (double y = 0; y <= size.height; y += spacing) {
      for (double x = 0; x <= size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BlueprintDotGridPainter oldDelegate) => false;
}

/// Exact 1:1 vector reproduction of the 3-piece deep-cutout S-Ribbon SVG logo
/// (120x120 viewBox) with independent animated transforms for Top, Bottom, and Center pieces.
class SutradhaarLogoPainter extends CustomPainter {
  const SutradhaarLogoPainter({
    required this.topOpacity,
    required this.topOffset,
    required this.topScale,
    required this.bottomOpacity,
    required this.bottomOffset,
    required this.bottomScale,
    required this.centerOpacity,
    required this.centerScaleX,
  });

  final double topOpacity;
  final Offset topOffset;
  final double topScale;

  final double bottomOpacity;
  final Offset bottomOffset;
  final double bottomScale;

  final double centerOpacity;
  final double centerScaleX;

  @override
  void paint(Canvas canvas, Size size) {
    // Map 120x120 SVG coordinate space to target widget size.
    final double sx = size.width / 120.0;
    final double sy = size.height / 120.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Rounded container card: rect x="10" y="10" width="100" height="100" rx="26"
    final RRect cardRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 10, 100, 100),
      const Radius.circular(26),
    );
    final Paint cardFillPaint = Paint()
      ..color = SutradhaarTokens.logoCardFill
      ..style = PaintingStyle.fill;
    final Paint cardStrokePaint = Paint()
      ..color = SutradhaarTokens.logoCardStroke
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(cardRRect, cardFillPaint);
    canvas.drawRRect(cardRRect, cardStrokePaint);

    // 1. Top Orange Ribbon Piece: M86 29 H44 L33 54 H51 L57 41 H81 L86 29 Z
    final Path topPath = Path()
      ..moveTo(86, 29)
      ..lineTo(44, 29)
      ..lineTo(33, 54)
      ..lineTo(51, 54)
      ..lineTo(57, 41)
      ..lineTo(81, 41)
      ..close();

    canvas.save();
    const Offset topPivot = Offset(59.5, 41.5);
    canvas.translate(topPivot.dx + topOffset.dx, topPivot.dy + topOffset.dy);
    canvas.scale(topScale, topScale);
    canvas.translate(-topPivot.dx, -topPivot.dy);
    canvas.drawPath(
      topPath,
      Paint()
        ..color = SutradhaarTokens.logoTopOrange.withValues(
          alpha: topOpacity.clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill,
    );
    canvas.restore();

    // 2. Bottom Gold Ribbon Piece: M34 91 H76 L87 66 H69 L63 79 H39 L34 91 Z
    final Path bottomPath = Path()
      ..moveTo(34, 91)
      ..lineTo(76, 91)
      ..lineTo(87, 66)
      ..lineTo(69, 66)
      ..lineTo(63, 79)
      ..lineTo(39, 79)
      ..close();

    canvas.save();
    const Offset bottomPivot = Offset(60.5, 78.5);
    canvas.translate(
      bottomPivot.dx + bottomOffset.dx,
      bottomPivot.dy + bottomOffset.dy,
    );
    canvas.scale(bottomScale, bottomScale);
    canvas.translate(-bottomPivot.dx, -bottomPivot.dy);
    canvas.drawPath(
      bottomPath,
      Paint()
        ..color = SutradhaarTokens.logoBottomGold.withValues(
          alpha: bottomOpacity.clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill,
    );
    canvas.restore();

    // 3. Center Charcoal Bridge: M33 54 H79 L74 66 H28 L33 54 Z (transform-origin: 54px 60px)
    final Path centerPath = Path()
      ..moveTo(33, 54)
      ..lineTo(79, 54)
      ..lineTo(74, 66)
      ..lineTo(28, 66)
      ..close();

    canvas.save();
    const Offset centerOrigin = Offset(54.0, 60.0);
    final Matrix4 centerMatrix = Matrix4.identity()
      ..translateByDouble(centerOrigin.dx, centerOrigin.dy, 0.0, 1.0)
      ..scaleByDouble(centerScaleX, 1.0, 1.0, 1.0)
      ..translateByDouble(-centerOrigin.dx, -centerOrigin.dy, 0.0, 1.0);
    canvas.transform(Float64List.fromList(centerMatrix.storage));
    canvas.drawPath(
      centerPath,
      Paint()
        ..color = SutradhaarTokens.logoCenterCharcoal.withValues(
          alpha: centerOpacity.clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill,
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SutradhaarLogoPainter oldDelegate) {
    return oldDelegate.topOpacity != topOpacity ||
        oldDelegate.topOffset != topOffset ||
        oldDelegate.topScale != topScale ||
        oldDelegate.bottomOpacity != bottomOpacity ||
        oldDelegate.bottomOffset != bottomOffset ||
        oldDelegate.bottomScale != bottomScale ||
        oldDelegate.centerOpacity != centerOpacity ||
        oldDelegate.centerScaleX != centerScaleX;
  }
}

/// Crisp vector Indian flag icon (16x11) so the flag badge never renders as an empty glyph.
class IndianFlagPainter extends CustomPainter {
  const IndianFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect clip = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(1.5),
    );
    canvas.save();
    canvas.clipRRect(clip);

    final double bandHeight = size.height / 3.0;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, bandHeight),
      Paint()..color = const Color(0xFFFF9933),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, bandHeight, size.width, bandHeight),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, bandHeight * 2, size.width, bandHeight),
      Paint()..color = const Color(0xFF138808),
    );

    // Ashoka Chakra center wheel
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = bandHeight * 0.36;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF000080)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant IndianFlagPainter oldDelegate) => false;
}
