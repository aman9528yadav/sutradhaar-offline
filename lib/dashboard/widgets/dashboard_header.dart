import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';

const Set<String> kCustomStrokeGlyphKeys = {
  'calculator',
  'khata',
  'budget',
  'notes',
  'vault',
  'qr',
  'timer',
  'mandi',
  'calendar',
  'converter',
  'stopwatch',
  'emi',
  'discount',
  'split',
  'warranty',
  'datecalc',
  'history',
  'flashlight',
  'habits',
  'doc_vault',
  'astrology',
  'money_counter',
  'study_tracker',
};

class SutradhaarGlyph extends StatelessWidget {
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final double size;
  final Color color;
  final String? semanticLabel;
  final String? glyphKey;

  const SutradhaarGlyph({
    super.key,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.size,
    required this.color,
    this.semanticLabel,
    this.glyphKey,
  });

  @override
  Widget build(BuildContext context) {
    if (glyphKey != null && kCustomStrokeGlyphKeys.contains(glyphKey)) {
      return Semantics(
        label: semanticLabel ?? glyphKey,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ToolStrokeGlyphPainter(
              glyphKey: glyphKey!,
              color: color,
            ),
          ),
        ),
      );
    }
    return Icon(
      lucideIcon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}

class _ToolStrokeGlyphPainter extends CustomPainter {
  final String glyphKey;
  final Color color;

  const _ToolStrokeGlyphPainter({
    required this.glyphKey,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = math.max(1.6, w * 0.095);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    double x(double p) => p * w;
    double y(double p) => p * h;

    switch (glyphKey) {
      case 'calculator':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.22), y(0.12), x(0.56), y(0.76)),
            Radius.circular(x(0.10)),
          ),
          paint,
        );
        canvas.drawLine(Offset(x(0.32), y(0.26)), Offset(x(0.68), y(0.26)), paint);
        for (final r in [0.44, 0.58, 0.72]) {
          for (final c in [0.34, 0.50, 0.66]) {
            canvas.drawCircle(Offset(x(c), y(r)), math.max(1.1, w * 0.035), fillPaint);
          }
        }
        break;

      case 'khata':
        final leftPage = Path()
          ..moveTo(x(0.50), y(0.26))
          ..quadraticBezierTo(x(0.34), y(0.18), x(0.14), y(0.22))
          ..lineTo(x(0.14), y(0.78))
          ..quadraticBezierTo(x(0.34), y(0.74), x(0.50), y(0.82));
        final rightPage = Path()
          ..moveTo(x(0.50), y(0.26))
          ..quadraticBezierTo(x(0.66), y(0.18), x(0.86), y(0.22))
          ..lineTo(x(0.86), y(0.78))
          ..quadraticBezierTo(x(0.66), y(0.74), x(0.50), y(0.82));
        canvas.drawPath(leftPage, paint);
        canvas.drawPath(rightPage, paint);
        canvas.drawLine(Offset(x(0.50), y(0.26)), Offset(x(0.50), y(0.82)), paint);
        break;

      case 'budget':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.14), y(0.24), x(0.72), y(0.54)),
            Radius.circular(x(0.12)),
          ),
          paint,
        );
        final flap = Path()
          ..moveTo(x(0.20), y(0.24))
          ..lineTo(x(0.66), y(0.14))
          ..lineTo(x(0.74), y(0.24));
        canvas.drawPath(flap, paint);
        canvas.drawCircle(Offset(x(0.70), y(0.51)), math.max(1.4, w * 0.045), fillPaint);
        break;

      case 'notes':
        final sheet = Path()
          ..moveTo(x(0.24), y(0.12))
          ..lineTo(x(0.60), y(0.12))
          ..lineTo(x(0.78), y(0.30))
          ..lineTo(x(0.78), y(0.88))
          ..lineTo(x(0.24), y(0.88))
          ..close();
        canvas.drawPath(sheet, paint);
        canvas.drawLine(Offset(x(0.36), y(0.46)), Offset(x(0.66), y(0.46)), paint);
        canvas.drawLine(Offset(x(0.36), y(0.60)), Offset(x(0.66), y(0.60)), paint);
        canvas.drawLine(Offset(x(0.36), y(0.74)), Offset(x(0.54), y(0.74)), paint);
        break;

      case 'vault':
        final shield = Path()
          ..moveTo(x(0.50), y(0.13))
          ..lineTo(x(0.80), y(0.25))
          ..lineTo(x(0.80), y(0.48))
          ..quadraticBezierTo(x(0.78), y(0.74), x(0.50), y(0.88))
          ..quadraticBezierTo(x(0.22), y(0.74), x(0.20), y(0.48))
          ..lineTo(x(0.20), y(0.25))
          ..close();
        canvas.drawPath(shield, paint);
        break;

      case 'qr':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.16), y(0.16), x(0.26), y(0.26)),
            Radius.circular(x(0.05)),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.58), y(0.16), x(0.26), y(0.26)),
            Radius.circular(x(0.05)),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.16), y(0.58), x(0.26), y(0.26)),
            Radius.circular(x(0.05)),
          ),
          paint,
        );
        canvas.drawCircle(Offset(x(0.29), y(0.29)), math.max(1.3, w * 0.04), fillPaint);
        canvas.drawCircle(Offset(x(0.71), y(0.29)), math.max(1.3, w * 0.04), fillPaint);
        canvas.drawCircle(Offset(x(0.29), y(0.71)), math.max(1.3, w * 0.04), fillPaint);
        canvas.drawLine(Offset(x(0.58), y(0.58)), Offset(x(0.72), y(0.58)), paint);
        canvas.drawLine(Offset(x(0.58), y(0.72)), Offset(x(0.84), y(0.84)), paint);
        break;

      case 'timer':
        canvas.drawLine(Offset(x(0.40), y(0.12)), Offset(x(0.60), y(0.12)), paint);
        canvas.drawLine(Offset(x(0.50), y(0.12)), Offset(x(0.50), y(0.22)), paint);
        canvas.drawCircle(Offset(x(0.50), y(0.54)), x(0.32), paint);
        canvas.drawLine(Offset(x(0.50), y(0.54)), Offset(x(0.64), y(0.40)), paint);
        break;

      case 'mandi':
        canvas.drawLine(Offset(x(0.50), y(0.86)), Offset(x(0.50), y(0.36)), paint);
        final leftLeaf = Path()
          ..moveTo(x(0.50), y(0.64))
          ..quadraticBezierTo(x(0.22), y(0.62), x(0.20), y(0.36))
          ..quadraticBezierTo(x(0.44), y(0.36), x(0.50), y(0.56));
        final rightLeaf = Path()
          ..moveTo(x(0.50), y(0.48))
          ..quadraticBezierTo(x(0.76), y(0.46), x(0.78), y(0.20))
          ..quadraticBezierTo(x(0.56), y(0.20), x(0.50), y(0.40));
        canvas.drawPath(leftLeaf, paint);
        canvas.drawPath(rightLeaf, paint);
        break;

      case 'calendar':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.16), y(0.22), x(0.68), y(0.64)),
            Radius.circular(x(0.10)),
          ),
          paint,
        );
        canvas.drawLine(Offset(x(0.32), y(0.14)), Offset(x(0.32), y(0.28)), paint);
        canvas.drawLine(Offset(x(0.68), y(0.14)), Offset(x(0.68), y(0.28)), paint);
        canvas.drawLine(Offset(x(0.16), y(0.38)), Offset(x(0.84), y(0.38)), paint);
        break;

      case 'converter':
        canvas.drawLine(Offset(x(0.20), y(0.36)), Offset(x(0.80), y(0.36)), paint);
        canvas.drawLine(Offset(x(0.66), y(0.24)), Offset(x(0.80), y(0.36)), paint);
        canvas.drawLine(Offset(x(0.66), y(0.48)), Offset(x(0.80), y(0.36)), paint);
        canvas.drawLine(Offset(x(0.80), y(0.64)), Offset(x(0.20), y(0.64)), paint);
        canvas.drawLine(Offset(x(0.34), y(0.52)), Offset(x(0.20), y(0.64)), paint);
        canvas.drawLine(Offset(x(0.34), y(0.76)), Offset(x(0.20), y(0.64)), paint);
        break;

      case 'stopwatch':
        canvas.drawCircle(Offset(x(0.50), y(0.56)), x(0.28), paint);
        canvas.drawLine(Offset(x(0.50), y(0.18)), Offset(x(0.50), y(0.28)), paint);
        canvas.drawLine(Offset(x(0.50), y(0.56)), Offset(x(0.62), y(0.44)), paint);
        break;

      case 'emi':
      case 'discount':
        canvas.drawLine(Offset(x(0.28), y(0.72)), Offset(x(0.72), y(0.28)), paint);
        canvas.drawCircle(Offset(x(0.32), y(0.32)), x(0.10), paint);
        canvas.drawCircle(Offset(x(0.68), y(0.68)), x(0.10), paint);
        break;

      case 'split':
        canvas.drawCircle(Offset(x(0.36), y(0.38)), x(0.13), paint);
        canvas.drawCircle(Offset(x(0.66), y(0.40)), x(0.11), paint);
        canvas.drawArc(
          Rect.fromLTWH(x(0.16), y(0.54), x(0.40), y(0.28)),
          math.pi,
          math.pi,
          false,
          paint,
        );
        break;

      case 'warranty':
        final wShield = Path()
          ..moveTo(x(0.50), y(0.14))
          ..lineTo(x(0.78), y(0.26))
          ..lineTo(x(0.78), y(0.48))
          ..quadraticBezierTo(x(0.76), y(0.72), x(0.50), y(0.86))
          ..quadraticBezierTo(x(0.24), y(0.72), x(0.22), y(0.48))
          ..lineTo(x(0.22), y(0.26))
          ..close();
        canvas.drawPath(wShield, paint);
        canvas.drawLine(Offset(x(0.38), y(0.50)), Offset(x(0.48), y(0.60)), paint);
        canvas.drawLine(Offset(x(0.48), y(0.60)), Offset(x(0.64), y(0.42)), paint);
        break;

      case 'datecalc':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.16), y(0.22), x(0.68), y(0.62)),
            Radius.circular(x(0.10)),
          ),
          paint,
        );
        canvas.drawLine(Offset(x(0.16), y(0.40)), Offset(x(0.84), y(0.40)), paint);
        canvas.drawCircle(Offset(x(0.36), y(0.58)), math.max(1.2, w * 0.04), fillPaint);
        canvas.drawCircle(Offset(x(0.56), y(0.58)), math.max(1.2, w * 0.04), fillPaint);
        break;

      case 'history':
        canvas.drawArc(
          Rect.fromLTWH(x(0.18), y(0.18), x(0.64), y(0.64)),
          -math.pi * 0.2,
          math.pi * 1.65,
          false,
          paint,
        );
        canvas.drawLine(Offset(x(0.50), y(0.34)), Offset(x(0.50), y(0.52)), paint);
        canvas.drawLine(Offset(x(0.50), y(0.52)), Offset(x(0.62), y(0.58)), paint);
        break;

      case 'flashlight':
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(x(0.34), y(0.44), x(0.32), y(0.40)),
          Radius.circular(x(0.16)),
        );
        canvas.drawRRect(body, paint);
        canvas.drawRect(
          Rect.fromLTWH(x(0.41), y(0.38), x(0.18), y(0.06)),
          paint,
        );
        canvas.drawCircle(Offset(x(0.50), y(0.26)), x(0.10), paint);
        canvas.drawLine(Offset(x(0.50), y(0.16)), Offset(x(0.50), y(0.06)), paint);
        canvas.drawLine(Offset(x(0.40), y(0.12)), Offset(x(0.30), y(0.02)), paint);
        canvas.drawLine(Offset(x(0.60), y(0.12)), Offset(x(0.70), y(0.02)), paint);
        canvas.drawLine(Offset(x(0.34), y(0.16)), Offset(x(0.22), y(0.08)), paint);
        canvas.drawLine(Offset(x(0.66), y(0.16)), Offset(x(0.78), y(0.08)), paint);
        break;

      case 'habits':
        canvas.drawCircle(Offset(x(0.50), y(0.50)), x(0.34), paint);
        final check = Path()
          ..moveTo(x(0.32), y(0.52))
          ..lineTo(x(0.44), y(0.64))
          ..lineTo(x(0.68), y(0.38));
        canvas.drawPath(check, paint);
        break;

      case 'doc_vault':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.20), y(0.16), x(0.60), y(0.68)),
            Radius.circular(x(0.08)),
          ),
          paint,
        );
        canvas.drawCircle(Offset(x(0.38), y(0.38)), math.max(1.3, w * 0.08), paint);
        canvas.drawLine(Offset(x(0.56), y(0.34)), Offset(x(0.72), y(0.34)), paint);
        canvas.drawLine(Offset(x(0.56), y(0.48)), Offset(x(0.72), y(0.48)), paint);
        canvas.drawLine(Offset(x(0.30), y(0.66)), Offset(x(0.70), y(0.66)), paint);
        break;

      case 'astrology':
        canvas.drawCircle(Offset(x(0.50), y(0.50)), x(0.18), paint);
        for (int i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final x1 = x(0.50) + math.cos(angle) * x(0.24);
          final y1 = y(0.50) + math.sin(angle) * y(0.24);
          final x2 = x(0.50) + math.cos(angle) * x(0.38);
          final y2 = y(0.50) + math.sin(angle) * y(0.38);
          canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
        }
        break;

      case 'money_counter':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.16), y(0.24), x(0.68), y(0.52)),
            Radius.circular(x(0.08)),
          ),
          paint,
        );
        canvas.drawCircle(Offset(x(0.50), y(0.50)), x(0.12), paint);
        canvas.drawCircle(Offset(x(0.26), y(0.50)), math.max(1.1, w * 0.03), fillPaint);
        canvas.drawCircle(Offset(x(0.74), y(0.50)), math.max(1.1, w * 0.03), fillPaint);
        break;

      case 'study_tracker':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.18), y(0.18), x(0.64), y(0.64)),
            Radius.circular(x(0.10)),
          ),
          paint,
        );
        canvas.drawLine(Offset(x(0.18), y(0.36)), Offset(x(0.82), y(0.36)), paint);
        canvas.drawCircle(Offset(x(0.38), y(0.56)), math.max(1.2, w * 0.04), fillPaint);
        canvas.drawCircle(Offset(x(0.62), y(0.56)), math.max(1.2, w * 0.04), fillPaint);
        break;

      case 'copilot':
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x(0.20), y(0.28), x(0.60), y(0.50)),
            Radius.circular(x(0.14)),
          ),
          paint,
        );
        canvas.drawLine(Offset(x(0.50), y(0.14)), Offset(x(0.50), y(0.28)), paint);
        canvas.drawCircle(Offset(x(0.38), y(0.52)), math.max(1.3, w * 0.04), fillPaint);
        canvas.drawCircle(Offset(x(0.62), y(0.52)), math.max(1.3, w * 0.04), fillPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ToolStrokeGlyphPainter old) =>
      old.glyphKey != glyphKey || old.color != color;
}

class SutradhaarEmblem extends StatelessWidget {
  final double outerSize;
  final double innerSize;

  const SutradhaarEmblem({
    super.key,
    this.outerSize = 36,
    this.innerSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: outerSize,
      height: outerSize,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA3E635), Color(0xFF38BDF8), Color(0xFF6366F1)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF84CC16).withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF090B10),
          borderRadius: BorderRadius.circular(14.5),
        ),
        alignment: Alignment.center,
        child: SizedBox(
          width: innerSize,
          height: innerSize,
          child: CustomPaint(painter: _SutradhaarPolygonPainter()),
        ),
      ),
    );
  }
}

class _SutradhaarPolygonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    double sx(double x) => (x / 36.0) * w;
    double sy(double y) => (y / 36.0) * h;

    final hex = Path()
      ..moveTo(sx(18), sy(4))
      ..lineTo(sx(30), sy(11))
      ..lineTo(sx(30), sy(25))
      ..lineTo(sx(18), sy(32))
      ..lineTo(sx(6), sy(25))
      ..lineTo(sx(6), sy(11))
      ..close();

    canvas.drawPath(
      hex,
      Paint()
        ..color = const Color(0xFFA3E635)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.055),
    );

    final topFacet = Path()
      ..moveTo(sx(18), sy(8))
      ..lineTo(sx(26), sy(13))
      ..lineTo(sx(18), sy(18))
      ..lineTo(sx(10), sy(13))
      ..close();
    canvas.drawPath(topFacet, Paint()..color = const Color(0xFFA3E635));

    final leftFacet = Path()
      ..moveTo(sx(10), sy(13))
      ..lineTo(sx(18), sy(18))
      ..lineTo(sx(18), sy(28))
      ..lineTo(sx(10), sy(23))
      ..close();
    canvas.drawPath(
      leftFacet,
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.85),
    );

    final rightFacet = Path()
      ..moveTo(sx(26), sy(13))
      ..lineTo(sx(18), sy(18))
      ..lineTo(sx(18), sy(28))
      ..lineTo(sx(26), sy(23))
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()..color = const Color(0xFF818CF8).withValues(alpha: 0.90),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SutradhaarSquircleBadge extends StatelessWidget {
  final SutradhaarToolItem tool;
  final double size;
  final double radius;
  final double iconSize;

  const SutradhaarSquircleBadge({
    super.key,
    required this.tool,
    this.size = 44,
    this.radius = 16,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tool.gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: tool.gradientColors.last.withValues(alpha: 0.34),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 1.5,
            left: 3,
            right: 3,
            child: Container(
              height: size * 0.24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(radius),
                  bottom: Radius.circular(radius * 0.6),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.42),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SutradhaarGlyph(
            lucideIcon: tool.lucideIcon,
            fallbackIcon: tool.fallbackIcon,
            size: iconSize,
            color: Colors.white,
            semanticLabel: tool.name,
            glyphKey: tool.glyphKey,
          ),
        ],
      ),
    );
  }
}

class KineticLimeButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  const KineticLimeButton({
    super.key,
    required this.child,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  State<KineticLimeButton> createState() => _KineticLimeButtonState();
}

class _KineticLimeButtonState extends State<KineticLimeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) {
              if (!reduced) setState(() => _pressed = true);
            },
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFBEF264), Color(0xFF84CC16)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF84CC16).withValues(alpha: 0.48),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Color(0xFF090B10)),
            child: IconTheme(
              data: const IconThemeData(color: Color(0xFF090B10)),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class ToastOverlayBanner extends StatelessWidget {
  final ToastMessage? toast;
  final SutradhaarTokens tokens;

  const ToastOverlayBanner({
    super.key,
    required this.toast,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: toast == null
            ? const SizedBox.shrink()
            : Container(
                key: ValueKey(toast!.nonce),
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: tokens.isDark
                      ? const Color(0xFF020617).withValues(alpha: 0.95)
                      : const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: tokens.isDark
                        ? const Color(0xFFA3E635).withValues(alpha: 0.45)
                        : const Color(0xFF65A30D).withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(toast!.icon, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 7),
                    Text(
                      toast!.msg,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  final SutradhaarController controller;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenNotifications;

  const DashboardHeader({
    super.key,
    required this.controller,
    required this.onOpenSearch,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final notifCount = c.activeNotifications.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: t.headerBg,
        border: Border(bottom: BorderSide(color: t.cardBorder)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'sutradhaar-icon-light-1024x1024.png',
              width: 36,
              height: 36,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sutradhaar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: t.textPrimary,
                  ),
                ),
                Text(
                  '${c.liveFormattedDate} • ${c.liveFormattedTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9.5,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _HeaderBtn(
            tokens: t,
            active: false,
            onTap: onOpenSearch,
            child: SutradhaarGlyph(
              lucideIcon: LucideIcons.search,
              fallbackIcon: Icons.search_rounded,
              size: 16,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          _HeaderBtn(
            tokens: t,
            active: false,
            onTap: c.toggleTheme,
            child: SutradhaarGlyph(
              lucideIcon: t.isDark ? LucideIcons.sun : LucideIcons.moon,
              fallbackIcon: t.isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              size: 16,
              color: t.isDark ? t.accentLime : t.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          _HeaderBtn(
            tokens: t,
            active: false,
            onTap: onOpenNotifications,
            child: ListenableBuilder(
              listenable: SutradhaarRemoteControl.instance,
              builder: (context, _) {
                final remoteUnread =
                    SutradhaarRemoteControl.instance.unreadRemoteNotificationCount;
                final totalUnread = notifCount + remoteUnread;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SutradhaarGlyph(
                      lucideIcon: LucideIcons.bell,
                      fallbackIcon: Icons.notifications_rounded,
                      size: 16,
                      color: t.textPrimary,
                    ),
                    if (totalUnread > 0)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFF43F5E),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => c.setNavIndex(3),
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 32,
              height: 32,
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: const LinearGradient(
                  colors: [Color(0xFFA3E635), Color(0xFF38BDF8)],
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9.5),
                  color: t.isDark ? const Color(0xFF090B10) : Colors.white,
                ),
                alignment: Alignment.center,
                child: Text(
                  'AY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: t.accentLime,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final SutradhaarTokens tokens;
  final bool active;
  final VoidCallback onTap;
  final Widget child;

  const _HeaderBtn({
    required this.tokens,
    required this.active,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (active) {
      return KineticLimeButton(
        onTap: onTap,
        padding: const EdgeInsets.all(7),
        borderRadius: BorderRadius.circular(12),
        child: child,
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: tokens.isDark ? tokens.surfaceSubtle : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.cardBorder),
        ),
        child: child,
      ),
    );
  }
}
