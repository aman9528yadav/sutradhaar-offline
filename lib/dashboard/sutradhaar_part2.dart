import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'sutradhaar_part1.dart';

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
    if (glyphKey != null) {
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
      fallbackIcon,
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
        canvas.drawLine(
          Offset(x(0.40), y(0.12)),
          Offset(x(0.30), y(0.02)),
          paint,
        );
        canvas.drawLine(
          Offset(x(0.60), y(0.12)),
          Offset(x(0.70), y(0.02)),
          paint,
        );
        canvas.drawLine(
          Offset(x(0.34), y(0.16)),
          Offset(x(0.22), y(0.08)),
          paint,
        );
        canvas.drawLine(
          Offset(x(0.66), y(0.16)),
          Offset(x(0.78), y(0.08)),
          paint,
        );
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

class BentoCard extends StatefulWidget {
  final SutradhaarTokens tokens;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final List<Color>? customGradient;
  final Color? customBorder;

  const BentoCard({
    super.key,
    required this.tokens,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = 24,
    this.customGradient,
    this.customBorder,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final t = widget.tokens;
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
        scale: _pressed ? 0.975 : 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.customGradient ?? t.cardGradient,
            ),
            border: Border.all(
              color: widget.customBorder ?? t.cardBorder,
              width: t.isDark ? 1.0 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: t.isDark
                    ? Colors.black.withValues(alpha: 0.55)
                    : const Color(0xFF0F172A).withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class HabitRingBadge extends StatelessWidget {
  final HabitItem habit;
  final SutradhaarTokens tokens;

  const HabitRingBadge({
    super.key,
    required this.habit,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final targetFraction = habit.targetValue > 0
        ? (habit.currentValue / habit.targetValue).clamp(0.0, 1.0)
        : (habit.done ? 1.0 : 0.32);
    final activeColor = habit.done ? const Color(0xFFA3E635) : habit.ringColor;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: targetFraction),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(38, 38),
                painter: _HabitRingPainter(
                  fraction: value,
                  color: activeColor,
                  trackColor: tokens.isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : const Color(0xFF94A3B8).withValues(alpha: 0.25),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: habit.done
          ? const Icon(LucideIcons.check, size: 15, color: Color(0xFFA3E635))
          : _buildHabitCenterIcon(habit.emoji, activeColor),
    );
  }

  Widget _buildHabitCenterIcon(String iconKey, Color color) {
    final IconData? mapped = switch (iconKey.toLowerCase()) {
      'award' || 'trophy' => LucideIcons.award,
      'yoga' || 'sparkles' || 'meditation' => LucideIcons.sparkles,
      'droplets' || 'water' || 'hydrate' => LucideIcons.droplets,
      'book' || 'read' || 'bookopen' => LucideIcons.bookOpen,
      'dumbbell' || 'workout' || 'fitness' => LucideIcons.dumbbell,
      'flame' || 'streak' => LucideIcons.flame,
      'heart' || 'health' => LucideIcons.heart,
      'sun' || 'morning' => LucideIcons.sun,
      'moon' || 'sleep' => LucideIcons.moon,
      'brain' || 'study' => LucideIcons.brain,
      'target' || 'goal' => LucideIcons.target,
      'timer' || 'clock' => LucideIcons.timer,
      'footprints' || 'walk' || 'run' => LucideIcons.footprints,
      _ => null,
    };
    if (mapped != null) {
      return Icon(mapped, size: 15, color: color);
    }
    return Text(iconKey, style: const TextStyle(fontSize: 13));
  }
}

class _HabitRingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color trackColor;

  const _HabitRingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 15.0;
    const strokeWidth = 3.3;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final sweep = 2 * math.pi * fraction.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HabitRingPainter old) =>
      old.fraction != fraction || old.color != color || old.trackColor != trackColor;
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

class HeroCommandDock extends StatefulWidget {
  final SutradhaarController controller;
  final VoidCallback onScrollToCalendar;
  final VoidCallback onScrollToFocus;

  const HeroCommandDock({
    super.key,
    required this.controller,
    required this.onScrollToCalendar,
    required this.onScrollToFocus,
  });

  @override
  State<HeroCommandDock> createState() => _HeroCommandDockState();
}

class _HeroCommandDockState extends State<HeroCommandDock> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  bool _isTilting = false;
  late final TextEditingController _inputCtrl;

  @override
  void initState() {
    super.initState();
    _inputCtrl = TextEditingController(text: widget.controller.commandInput);
    widget.controller.addListener(_syncFromController);
  }

  void _syncFromController() {
    if (_inputCtrl.text != widget.controller.commandInput) {
      _inputCtrl.text = widget.controller.commandInput;
      _inputCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _inputCtrl.text.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromController);
    _inputCtrl.dispose();
    super.dispose();
  }

  void _updateTilt(Offset localPos, Size size, bool reduced) {
    if (reduced || size.width <= 0 || size.height <= 0) return;
    setState(() {
      _isTilting = true;
      _tiltX = -((localPos.dy / size.height) - 0.5) * 0.08;
      _tiltY = ((localPos.dx / size.width) - 0.5) * 0.08;
    });
  }

  void _resetTilt() {
    setState(() {
      _isTilting = false;
      _tiltX = 0.0;
      _tiltY = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final activeDay = c.activeTimelineDay;
    final matches = c.commandMatches;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = Size(constraints.maxWidth, 260);
        return GestureDetector(
          onPanStart: (d) => _updateTilt(d.localPosition, boxSize, reduced),
          onPanUpdate: (d) => _updateTilt(d.localPosition, boxSize, reduced),
          onPanEnd: (_) => _resetTilt(),
          onPanCancel: _resetTilt,
          child: MouseRegion(
            onHover: (e) => _updateTilt(e.localPosition, boxSize, reduced),
            onExit: (_) => _resetTilt(),
            child: AnimatedContainer(
              duration: reduced
                  ? Duration.zero
                  : Duration(milliseconds: _isTilting ? 70 : 480),
              curve: _isTilting ? Curves.easeOut : Curves.easeOutCubic,
              transformAlignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(reduced ? 0.0 : _tiltX)
                ..rotateY(reduced ? 0.0 : _tiltY),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: t.heroGradient,
                ),
                border: Border.all(
                  color: t.heroBorder,
                  width: t.isDark ? 1.0 : 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: t.isDark
                        ? Colors.black.withValues(alpha: 0.72)
                        : const Color(0xFF0F172A).withValues(alpha: 0.10),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c.heroFormattedDate,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: t.accentLime,
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => c.setNavIndex(2),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: t.accentAmber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: t.accentAmber.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                '⚡ BASIC FREE',
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentAmber,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: widget.onScrollToCalendar,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (activeDay.festival != null
                                    ? t.accentOrange
                                    : t.accentCyan)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: (activeDay.festival != null
                                      ? t.accentOrange
                                      : t.accentCyan)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                activeDay.festival != null ? '🪔 ' : '📅 ',
                                style: const TextStyle(fontSize: 10),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 145),
                                child: Text(
                                  '${activeDay.festival != null ? activeDay.festival!.name : activeDay.label} • ${c.allDayEvents.length} Ev',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: activeDay.festival != null
                                        ? t.accentOrange
                                        : t.accentCyan,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.dynamicGreeting,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: t.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    "Let's crush today's goals!",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ),
                                Text(
                                  ' • ${c.liveFormattedTime}',
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: t.accentLime,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => c.launchToolById(
                          'copilot',
                          customActionLabel: 'Opened AI Copilot from Hero',
                        ),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: t.accentCyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: t.accentCyan.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.bot,
                                fallbackIcon: Icons.smart_toy_rounded,
                                size: 14,
                                color: t.accentCyan,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'AI Copilot',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentCyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 5, 5, 5),
                    decoration: BoxDecoration(
                      color: t.surfaceInput,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.cardBorder),
                    ),
                    child: Row(
                      children: [
                        SutradhaarGlyph(
                          lucideIcon: LucideIcons.sparkles,
                          fallbackIcon: Icons.auto_awesome_rounded,
                          size: 16,
                          color: t.accentLime,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            onChanged: c.setCommandInput,
                            onSubmitted: (_) => c.handleCommandRun(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: t.textPrimary,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: 'Ask or jump: "EMI", "Spent ₹200", "Khata"...',
                              hintStyle: TextStyle(
                                fontSize: 11.5,
                                color: t.textMuted,
                              ),
                            ),
                          ),
                        ),
                        if (c.commandInput.isNotEmpty)
                          IconButton(
                            onPressed: c.clearCommandInput,
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            icon: SutradhaarGlyph(
                              lucideIcon: LucideIcons.x,
                              fallbackIcon: Icons.close_rounded,
                              size: 14,
                              color: t.textSecondary,
                            ),
                          ),
                        KineticLimeButton(
                          onTap: c.handleCommandRun,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: c.commandInput.trim().isNotEmpty
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.keyboard_return_rounded,
                                      size: 12,
                                      color: Color(0xFF090B10),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      matches.isNotEmpty ? 'Launch' : 'Send',
                                      style: const TextStyle(
                                        fontFamily: 'JetBrainsMono',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF090B10),
                                      ),
                                    ),
                                  ],
                                )
                              : const Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 16,
                                  color: Color(0xFF090B10),
                                ),
                        ),
                      ],
                    ),
                  ),
                  if (matches.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (int i = 0; i < matches.length; i++)
                          i == 0
                              ? KineticLimeButton(
                                  onTap: () {
                                    c.launchToolById(matches[i].id);
                                    c.clearCommandInput();
                                  },
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SutradhaarGlyph(
                                        lucideIcon: matches[i].lucideIcon,
                                        fallbackIcon: matches[i].fallbackIcon,
                                        size: 12,
                                        color: const Color(0xFF090B10),
                                        glyphKey: matches[i].glyphKey,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${matches[i].name} ↵',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF090B10),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : InkWell(
                                  onTap: () {
                                    c.launchToolById(matches[i].id);
                                    c.clearCommandInput();
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.accentLime.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: t.accentLime.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SutradhaarGlyph(
                                          lucideIcon: matches[i].lucideIcon,
                                          fallbackIcon: matches[i].fallbackIcon,
                                          size: 12,
                                          color: t.accentLime,
                                          glyphKey: matches[i].glyphKey,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          matches[i].name,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: t.accentLime,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DAILY GOAL • ${c.completedHabitsCount}/${c.habits.length} HABITS',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: t.textSecondary,
                        ),
                      ),
                      Text(
                        '${c.dailyProgressPct}%',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: t.accentLime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 6,
                      color: t.isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFE2E8F0),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: c.dailyProgressFraction),
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, frac, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: frac,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFA3E635),
                                  Color(0xFF34D399),
                                  Color(0xFF38BDF8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentAmber,
                          lucideIcon: LucideIcons.flame,
                          fallbackIcon: Icons.local_fire_department_rounded,
                          valueText: '${c.habitStreak}',
                          labelText: 'Day Streak',
                          onTap: widget.onScrollToCalendar,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentCyan,
                          lucideIcon: LucideIcons.calculator,
                          fallbackIcon: Icons.calculate_rounded,
                          valueText: '${c.calcLaunchCount}',
                          labelText: 'Calculations',
                          onTap: () => c.launchToolById('calculator'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentLime,
                          lucideIcon: LucideIcons.circleCheck,
                          fallbackIcon: Icons.check_circle_rounded,
                          valueText: '${c.totalDoneCount}',
                          labelText: 'Done',
                          onTap: widget.onScrollToFocus,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final SutradhaarTokens tokens;
  final Color accentColor;
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final String valueText;
  final String labelText;
  final VoidCallback onTap;

  const _HeroStatPill({
    required this.tokens,
    required this.accentColor,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.valueText,
    required this.labelText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: tokens.isDark ? 0.09 : 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: accentColor.withValues(alpha: tokens.isDark ? 0.25 : 0.45),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SutradhaarGlyph(
                  lucideIcon: lucideIcon,
                  fallbackIcon: fallbackIcon,
                  size: 13,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  valueText,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              labelText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardCustomizerPanel extends StatelessWidget {
  final SutradhaarController controller;

  const DashboardCustomizerPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return BentoCard(
      tokens: t,
      customBorder: t.accentLime.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: LucideIcons.slidersHorizontal,
                fallbackIcon: Icons.tune_rounded,
                size: 15,
                color: t.accentLime,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Customize Dashboard',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: t.textPrimary,
                  ),
                ),
              ),
              InkWell(
                onTap: c.toggleCompactDensity,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.isCompactDensity
                        ? t.accentCyan.withValues(alpha: 0.16)
                        : t.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: c.isCompactDensity
                          ? t.accentCyan.withValues(alpha: 0.4)
                          : t.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: c.isCompactDensity
                            ? LucideIcons.rows3
                            : LucideIcons.columns2,
                        fallbackIcon: c.isCompactDensity
                            ? Icons.view_agenda_rounded
                            : Icons.dashboard_rounded,
                        size: 11,
                        color: c.isCompactDensity ? t.accentCyan : t.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        c.isCompactDensity ? 'Compact' : 'Comfy',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: c.isCompactDensity ? t.accentCyan : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: c.resetDashboardLayout,
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: t.accentAmber,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              KineticLimeButton(
                onTap: c.toggleCustomizingDashboard,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                borderRadius: BorderRadius.circular(8),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF090B10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < c.widgetConfig.length; i++) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => c.toggleWidgetVisibility(c.widgetConfig[i].id),
                      child: Row(
                        children: [
                          SutradhaarGlyph(
                            lucideIcon: c.widgetConfig[i].visible
                                ? LucideIcons.eye
                                : LucideIcons.eyeOff,
                            fallbackIcon: c.widgetConfig[i].visible
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 14,
                            color: c.widgetConfig[i].visible
                                ? t.accentLime
                                : t.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              c.widgetConfig[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: c.widgetConfig[i].visible
                                    ? TextDecoration.none
                                    : TextDecoration.lineThrough,
                                color: c.widgetConfig[i].visible
                                    ? t.textPrimary
                                    : t.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniArrowButton(
                        enabled: i > 0,
                        tokens: t,
                        icon: Icons.arrow_upward_rounded,
                        onTap: () => c.moveWidgetOrder(i, -1),
                      ),
                      const SizedBox(width: 4),
                      _MiniArrowButton(
                        enabled: i < c.widgetConfig.length - 1,
                        tokens: t,
                        icon: Icons.arrow_downward_rounded,
                        onTap: () => c.moveWidgetOrder(i, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniArrowButton extends StatelessWidget {
  final bool enabled;
  final SutradhaarTokens tokens;
  final IconData icon;
  final VoidCallback onTap;

  const _MiniArrowButton({
    required this.enabled,
    required this.tokens,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.25,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.isDark
                ? Colors.white.withValues(alpha: 0.1)
                : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 12, color: tokens.textPrimary),
        ),
      ),
    );
  }
}

class QuickAppsSection extends StatelessWidget {
  final SutradhaarController controller;

  const QuickAppsSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final pinned = c.pinnedTools;
    final compact = c.isCompactDensity;

    return BentoCard(
      tokens: t,
      padding: EdgeInsets.all(compact ? 10 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: LucideIcons.zap,
                fallbackIcon: Icons.bolt_rounded,
                size: 15,
                color: t.accentLime,
              ),
              const SizedBox(width: 6),
              Text(
                'Quick Apps',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '(${pinned.length}/12)',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: t.textSecondary,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: c.toggleCustomizingQuickApps,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: c.isCustomizingQuickApps
                        ? const Color(0xFFA3E635)
                        : t.surfaceSubtle,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: c.isCustomizingQuickApps
                          ? const Color(0xFFA3E635)
                          : t.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.slidersHorizontal,
                        fallbackIcon: Icons.tune_rounded,
                        size: 10.5,
                        color: c.isCustomizingQuickApps
                            ? const Color(0xFF090B10)
                            : t.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        c.isCustomizingQuickApps ? 'Done' : 'Customize',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: c.isCustomizingQuickApps
                              ? const Color(0xFF090B10)
                              : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => c.setNavIndex(1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'All ${kAllSutradhaarTools.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 15, color: t.accentLime),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pinned.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 10,
              mainAxisExtent: c.isCustomizingQuickApps ? 106 : (compact ? 74 : 84),
            ),
            itemBuilder: (context, idx) {
              final tool = pinned[idx];
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => c.isCustomizingQuickApps
                        ? c.togglePinTool(tool.id)
                        : c.launchToolById(tool.id),
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      children: [
                        SutradhaarSquircleBadge(
                          tool: tool,
                          size: compact ? 38 : 48,
                          radius: compact ? 13 : 17,
                          iconSize: compact ? 18 : 22,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tool.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (c.isCustomizingQuickApps) ...[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniArrowButton(
                          enabled: idx > 0,
                          tokens: t,
                          icon: Icons.arrow_back_rounded,
                          onTap: () => c.movePinnedTool(idx, -1),
                        ),
                        const SizedBox(width: 3),
                        InkWell(
                          onTap: () => c.togglePinTool(tool.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentRose.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '×',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: t.accentRose,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        _MiniArrowButton(
                          enabled: idx < pinned.length - 1,
                          tokens: t,
                          icon: Icons.arrow_forward_rounded,
                          onTap: () => c.movePinnedTool(idx, 1),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          if (c.isCustomizingQuickApps) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: t.cardBorder),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TAP TO PIN / UNPIN (MAX 12)',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: t.textSecondary,
                  ),
                ),
                InkWell(
                  onTap: c.resetPinnedTools,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.rotateCcw,
                        fallbackIcon: Icons.refresh_rounded,
                        size: 10,
                        color: t.accentCyan,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: t.accentCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tool in kAllSutradhaarTools)
                  Builder(builder: (context) {
                    final isPinned = c.pinnedIds.contains(tool.id);
                    return InkWell(
                      onTap: () => c.togglePinTool(tool.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPinned
                              ? t.accentLime.withValues(alpha: 0.16)
                              : t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isPinned
                                ? t.accentLime.withValues(alpha: 0.45)
                                : t.cardBorder,
                          ),
                        ),
                        child: Text(
                          '${isPinned ? '✓ ' : '+ '}${tool.name}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isPinned ? t.accentLime : t.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class FxMandiTickerSection extends StatelessWidget {
  final SutradhaarController controller;

  const FxMandiTickerSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return BentoCard(
      tokens: t,
      padding: const EdgeInsets.all(10),
      radius: 20,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _TickerChip(
              tokens: t,
              accent: t.accentCyan,
              lucideIcon: LucideIcons.globe,
              fallbackIcon: Icons.public_rounded,
              label: 'USD ₹84.65',
              delta: '+0.12%',
              deltaColor: t.accentEmerald,
              onTap: () => c.launchToolById(
                'converter',
                customActionLabel: 'Checked Live FX Rates',
              ),
            ),
            const SizedBox(width: 8),
            _TickerChip(
              tokens: t,
              accent: t.textPrimary,
              lucideIcon: null,
              fallbackIcon: Icons.euro_rounded,
              label: 'EUR ₹89.40',
              onTap: () => c.launchToolById(
                'converter',
                customActionLabel: 'Checked EUR → INR',
              ),
            ),
            const SizedBox(width: 8),
            _TickerChip(
              tokens: t,
              accent: t.accentLime,
              lucideIcon: LucideIcons.sprout,
              fallbackIcon: Icons.eco_rounded,
              label: 'Wheat ₹2,425/qtl',
              delta: '▲',
              deltaColor: t.accentLime,
              onTap: () => c.launchToolById(
                'mandi',
                customActionLabel: 'Checked UP Mandi Crop Rates',
              ),
            ),
            const SizedBox(width: 8),
            _TickerChip(
              tokens: t,
              accent: t.accentAmber,
              lucideIcon: LucideIcons.calendarDays,
              fallbackIcon: Icons.date_range_rounded,
              label: '27d left in 2026',
              onTap: () => c.launchToolById(
                'datecalc',
                customActionLabel: 'Opened 2026 Year Countdown',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TickerChip extends StatelessWidget {
  final SutradhaarTokens tokens;
  final Color accent;
  final IconData? lucideIcon;
  final IconData fallbackIcon;
  final String label;
  final String? delta;
  final Color? deltaColor;
  final VoidCallback onTap;

  const _TickerChip({
    required this.tokens,
    required this.accent,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.label,
    this.delta,
    this.deltaColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: tokens.isDark
              ? accent.withValues(alpha: 0.10)
              : tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: tokens.isDark
                ? accent.withValues(alpha: 0.25)
                : tokens.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lucideIcon != null) ...[
              SutradhaarGlyph(
                lucideIcon: lucideIcon!,
                fallbackIcon: fallbackIcon,
                size: 13,
                color: accent,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            if (delta != null) ...[
              const SizedBox(width: 4),
              Text(
                delta!,
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: deltaColor ?? accent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CalendarPanchangEventsSection extends StatefulWidget {
  final SutradhaarController controller;

  const CalendarPanchangEventsSection({super.key, required this.controller});

  @override
  State<CalendarPanchangEventsSection> createState() =>
      _CalendarPanchangEventsSectionState();
}

class _CalendarPanchangEventsSectionState
    extends State<CalendarPanchangEventsSection> {
  final ScrollController _stripScrollCtrl = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};
  bool _programmaticScroll = false;

  @override
  void initState() {
    super.initState();
    _stripScrollCtrl.addListener(_onStripScrolled);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerOnIso(SutradhaarTimelineBuilder.todayIso, animate: false);
    });
  }

  @override
  void dispose() {
    _stripScrollCtrl.removeListener(_onStripScrolled);
    _stripScrollCtrl.dispose();
    super.dispose();
  }

  void _onStripScrolled() {
    if (_programmaticScroll || !_stripScrollCtrl.hasClients) return;
    final todayKey = _itemKeys[SutradhaarTimelineBuilder.todayIso];
    final ctx = todayKey?.currentContext;
    if (ctx == null) {
      final todayIdx = widget.controller.timelineDays
          .indexWhere((d) => d.iso == SutradhaarTimelineBuilder.todayIso);
      final selIdx = widget.controller.timelineDays
          .indexWhere((d) => d.iso == widget.controller.selectedDateIso);
      if (todayIdx >= 0 && selIdx >= 0) {
        widget.controller.setTodayScrollDirection(
          todayIdx < selIdx ? 'left' : 'right',
        );
      }
      return;
    }
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final dx = box.localToGlobal(Offset.zero).dx;
    if (dx < 24) {
      widget.controller.setTodayScrollDirection('left');
    } else if (dx > 340) {
      widget.controller.setTodayScrollDirection('right');
    } else {
      widget.controller.setTodayScrollDirection(null);
    }
  }

  void _centerOnIso(String iso, {bool animate = true}) {
    final idx = widget.controller.timelineDays.indexWhere((d) => d.iso == iso);
    if (idx < 0 || !_stripScrollCtrl.hasClients) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    const itemExtent = 66.0;
    final target = (idx * itemExtent - 130.0).clamp(
      0.0,
      _stripScrollCtrl.position.maxScrollExtent,
    );
    _programmaticScroll = true;
    if (animate && !reduced) {
      _stripScrollCtrl
          .animateTo(
            target,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
        _programmaticScroll = false;
        _onStripScrolled();
      });
    } else {
      _stripScrollCtrl.jumpTo(target);
      _programmaticScroll = false;
      _onStripScrolled();
    }
  }

  void _scrollBy(double delta) {
    if (!_stripScrollCtrl.hasClients) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final next = (_stripScrollCtrl.offset + delta).clamp(
      0.0,
      _stripScrollCtrl.position.maxScrollExtent,
    );
    if (reduced) {
      _stripScrollCtrl.jumpTo(next);
    } else {
      _stripScrollCtrl.animateTo(
        next,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _pickEventTime(BuildContext context) async {
    final c = widget.controller;
    final t = c.tokens;
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF84CC16),
            brightness: t.isDark ? Brightness.dark : Brightness.light,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && context.mounted) {
      final formatted = picked.format(context);
      c.setNewEventTime(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final day = c.activeTimelineDay;
    final isAwayFromToday =
        c.selectedDateIso != SutradhaarTimelineBuilder.todayIso ||
            c.todayScrollDirection != null;

    return BentoCard(
      tokens: t,
      padding: EdgeInsets.all(c.isCompactDensity ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => c.launchToolById('calendar'),
                  child: Row(
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.calendar,
                        fallbackIcon: Icons.calendar_today_rounded,
                        size: 15,
                        color: t.accentCyan,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          day.full,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  c.selectDateIso(SutradhaarTimelineBuilder.todayIso);
                  _centerOnIso(SutradhaarTimelineBuilder.todayIso, animate: true);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: isAwayFromToday
                        ? const LinearGradient(
                            colors: [Color(0xFFBEF264), Color(0xFF84CC16)],
                          )
                        : null,
                    color: isAwayFromToday
                        ? null
                        : t.accentLime.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isAwayFromToday
                          ? const Color(0xFF84CC16)
                          : t.accentLime.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${c.todayScrollDirection == 'left' ? '← ' : ''}Today • ${c.todayShortDate}${c.todayScrollDirection == 'right' ? ' →' : ''}',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: isAwayFromToday ? const Color(0xFF090B10) : t.accentLime,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _MiniArrowButton(
                enabled: true,
                tokens: t,
                icon: Icons.chevron_left_rounded,
                onTap: () => _scrollBy(-210),
              ),
              const SizedBox(width: 3),
              _MiniArrowButton(
                enabled: true,
                tokens: t,
                icon: Icons.chevron_right_rounded,
                onTap: () => _scrollBy(210),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 82,
                child: ListView.separated(
                  controller: _stripScrollCtrl,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: c.timelineDays.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final item = c.timelineDays[index];
                    final active = item.iso == c.selectedDateIso;
                    final hasFest = item.festival != null;
                    final evCount = item.events.length;
                    final key = _itemKeys.putIfAbsent(item.iso, () => GlobalKey());

                    return InkWell(
                      key: key,
                      onTap: () {
                        c.selectDateIso(item.iso);
                        _centerOnIso(item.iso, animate: true);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 60,
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: active
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFFBEF264), Color(0xFF84CC16)],
                                )
                              : null,
                          color: active
                              ? null
                              : item.isToday
                                  ? t.accentLime.withValues(alpha: 0.12)
                                  : t.surfaceSubtle,
                          border: Border.all(
                            color: active
                                ? const Color(0xFF84CC16)
                                : item.isToday
                                    ? t.accentLime.withValues(alpha: 0.5)
                                    : t.cardBorder,
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (hasFest)
                              Positioned(
                                top: 0,
                                right: 2,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: active
                                        ? const Color(0xFF090B10)
                                        : const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.78)
                                        : t.textSecondary,
                                  ),
                                ),
                                Text(
                                  '${item.num}',
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? const Color(0xFF090B10)
                                        : t.textPrimary,
                                  ),
                                ),
                                Text(
                                  item.month.toUpperCase(),
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 7.5,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.8)
                                        : t.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.15)
                                        : t.accentCyan.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$evCount ev',
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 7,
                                      fontWeight: FontWeight.w800,
                                      color: active
                                          ? const Color(0xFF090B10)
                                          : t.accentCyan,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: t.cardBorder),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.accentAmber.withValues(alpha: t.isDark ? 0.08 : 0.11),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: t.accentAmber.withValues(alpha: t.isDark ? 0.25 : 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('🕉️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day.panchang.tithi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: t.accentAmber,
                            ),
                          ),
                          Text(
                            'Nakshatra: ${day.panchang.nakshatra}',
                            style: TextStyle(
                              fontSize: 10,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: c.togglePanchangExpanded,
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: t.accentAmber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'PANCHANG',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: t.accentAmber,
                              ),
                            ),
                            Icon(
                              c.panchangExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 13,
                              color: t.accentAmber,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: t.accentAmber.withValues(alpha: 0.2)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ABHIJIT MUHURAT',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8,
                              color: t.textSecondary,
                            ),
                          ),
                          Text(
                            day.panchang.muhurat,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RAHU KAAL',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8,
                              color: t.textSecondary,
                            ),
                          ),
                          Text(
                            day.panchang.rahuKaal,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentRose,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: !c.panchangExpanded
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                color: t.accentAmber.withValues(alpha: 0.2),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'PAKSHA',
                                      value: day.panchang.paksha,
                                      valueColor: t.accentAmber,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'SUNRISE',
                                      value: day.panchang.sunrise,
                                      valueColor: t.textPrimary,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'SUNSET',
                                      value: day.panchang.sunset,
                                      valueColor: t.textPrimary,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (day.festival != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.accentOrange.withValues(alpha: t.isDark ? 0.12 : 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: t.accentOrange.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🪔', style: TextStyle(fontSize: 15)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                day.festival!.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentOrange,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: t.accentOrange.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                day.festival!.badge,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.festival!.note,
                          style: TextStyle(
                            fontSize: 10,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '🪔 No major festival on ${day.full}',
                    style: TextStyle(fontSize: 10, color: t.textSecondary),
                  ),
                  Text(
                    'Regular Tithi',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      color: t.accentAmber,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EVENTS (${c.activeDayEvents.length}/${c.allDayEvents.length})',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: t.textSecondary,
                ),
              ),
              InkWell(
                onTap: c.toggleShowAddEventInput,
                child: Text(
                  c.showAddEventInput ? 'Cancel' : '+ Add Event',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: t.accentCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in ['All', 'Work', 'Personal', 'Festival', 'Reminder'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => c.setEventCategoryFilter(cat),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.eventCategoryFilter == cat
                              ? t.accentCyan.withValues(alpha: 0.18)
                              : t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: c.eventCategoryFilter == cat
                                ? t.accentCyan.withValues(alpha: 0.45)
                                : t.cardBorder,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: c.eventCategoryFilter == cat
                                ? t.accentCyan
                                : t.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (c.showAddEventInput) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.surfaceInput,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.cardBorder),
              ),
              child: Column(
                children: [
                  TextField(
                    onChanged: c.setNewEventTitle,
                    onSubmitted: (_) => c.addDummyEvent(),
                    style: TextStyle(fontSize: 11, color: t.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Event title on ${day.num} ${day.month}...',
                      hintStyle: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _pickEventTime(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: t.cardBorder),
                          ),
                          child: Text(
                            c.newEventTime,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: c.newEventCategory,
                          isDense: true,
                          dropdownColor: t.sheetBg,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.cardBorder),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                            DropdownMenuItem(value: 'Work', child: Text('Work')),
                            DropdownMenuItem(value: 'Festival', child: Text('Festival')),
                            DropdownMenuItem(value: 'Reminder', child: Text('Reminder')),
                          ],
                          onChanged: (v) {
                            if (v != null) c.setNewEventCategory(v);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      KineticLimeButton(
                        onTap: c.addDummyEvent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF090B10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          if (c.activeDayEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'No ${c.eventCategoryFilter != 'All' ? c.eventCategoryFilter : ''} events on this date.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: t.textSecondary),
              ),
            )
          else
            for (final ev in c.activeDayEvents) ...[
              Builder(builder: (context) {
                final done = c.completedEventIds[ev.id] == true;
                final badgeColor = switch (ev.category) {
                  'Work' => t.accentCyan,
                  'Festival' => t.accentOrange,
                  'Reminder' => t.accentRose,
                  _ => t.accentLime,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    onTap: () => c.toggleEventCompleted(ev),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: done
                                  ? const Color(0xFF84CC16)
                                  : Colors.transparent,
                              border: Border.all(
                                color: done
                                    ? const Color(0xFF84CC16)
                                    : t.textMuted,
                              ),
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 11,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: done ? t.textMuted : t.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            ev.time,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9,
                              color: t.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              ev.category,
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
        ],
      ),
    );
  }
}

class _SmallMetaPair extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color mutedColor;

  const _SmallMetaPair({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 8,
            color: mutedColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class FinanceBentoSection extends StatelessWidget {
  final SutradhaarController controller;

  const FinanceBentoSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final compact = c.isCompactDensity;
    final budgetTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'budget');
    final khataTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'khata');
    final emiTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'emi');
    final splitTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'split');

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: EdgeInsets.all(compact ? 10 : 14),
                radius: 22,
                onTap: () => c.launchToolById('budget'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SutradhaarSquircleBadge(
                          tool: budgetTool,
                          size: 32,
                          radius: 11,
                          iconSize: 16,
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Budget Tracker',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.textSecondary,
                      ),
                    ),
                    Text(
                      '₹${c.budgetBalance.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                    if (!compact)
                      Text(
                        '₹${c.budgetSpent.toStringAsFixed(0)} Spent • Tap to open',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: EdgeInsets.all(compact ? 10 : 14),
                radius: 22,
                onTap: () => c.launchToolById('khata'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SutradhaarSquircleBadge(
                          tool: khataTool,
                          size: 32,
                          radius: 11,
                          iconSize: 16,
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Khata Ledger',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.textSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '+₹${c.khataGet.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: t.accentEmerald,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '-₹${c.khataGive.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentRose,
                          ),
                        ),
                      ],
                    ),
                    if (!compact)
                      Text(
                        'Get / Give • Tap to open',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: const EdgeInsets.all(12),
                radius: 22,
                onTap: () => c.launchToolById(
                  'emi',
                  customActionLabel: 'Opened Loan EMI Calculator',
                ),
                child: Row(
                  children: [
                    SutradhaarSquircleBadge(
                      tool: emiTool,
                      size: 36,
                      radius: 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Loan EMI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            'Next • 10 Dec',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentCyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: const EdgeInsets.all(12),
                radius: 22,
                onTap: () => c.launchToolById(
                  'split',
                  customActionLabel: 'Opened Split Bill',
                ),
                child: Row(
                  children: [
                    SutradhaarSquircleBadge(
                      tool: splitTool,
                      size: 36,
                      radius: 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Split Bill',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            '2 unsettled',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class FocusRadarSection extends StatelessWidget {
  final SutradhaarController controller;

  const FocusRadarSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 7,
          child: BentoCard(
            tokens: t,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Focus',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      '${c.completedHabitsCount}/4',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: c.habits.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    mainAxisExtent: 96,
                  ),
                  itemBuilder: (context, idx) {
                    final h = c.habits[idx];
                    return InkWell(
                      onTap: () => c.toggleHabit(h.id),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: t.cardBorder),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HabitRingBadge(habit: h, tokens: t),
                            const SizedBox(height: 4),
                            Text(
                              h.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: t.textPrimary,
                              ),
                            ),
                            Text(
                              h.meta,
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 8.5,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: t.cardBorder),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => c.launchToolById('timer'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.accentRose.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.timer,
                                fallbackIcon: Icons.timer_rounded,
                                size: 12,
                                color: t.accentRose,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Timer',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentRose,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: () => c.launchToolById('stopwatch'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.accentViolet.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.watch,
                                fallbackIcon: Icons.watch_later_rounded,
                                size: 12,
                                color: t.accentViolet,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Watch',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentViolet,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              BentoCard(
                tokens: t,
                radius: 22,
                onTap: () => c.launchToolById(
                  'warranty',
                  customActionLabel: 'Checked Smart Warranty & Reminders',
                ),
                customGradient: [
                  const Color(0xFFF59E0B).withValues(alpha: t.isDark ? 0.16 : 0.14),
                  const Color(0xFFF43F5E).withValues(alpha: t.isDark ? 0.10 : 0.10),
                ],
                customBorder: t.accentAmber.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: t.accentAmber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SutradhaarGlyph(
                            lucideIcon: LucideIcons.triangleAlert,
                            fallbackIcon: Icons.warning_amber_rounded,
                            size: 14,
                            color: t.accentAmber,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: t.accentRose.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${c.warrantyAlertCount} ALERTS',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: t.accentRose,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      c.warrantyAlertTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      '+ Ekadashi Vrat Today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 9.5, color: t.textSecondary),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          'Open Radar',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: t.accentAmber,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 13,
                          color: t.accentAmber,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              BentoCard(
                tokens: t,
                radius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'QUICK PAY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: t.textSecondary,
                          ),
                        ),
                        InkWell(
                          onTap: () => c.launchToolById('qr'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.qrCode,
                                fallbackIcon: Icons.qr_code_2_rounded,
                                size: 12,
                                color: t.accentCyan,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'QR',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentCyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: c.copyUpiId,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.upiCopied ? 'Copied!' : 'Copy UPI',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'amanyadav@okaxis',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 8.5,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SutradhaarGlyph(
                              lucideIcon: LucideIcons.copy,
                              fallbackIcon: Icons.copy_rounded,
                              size: 12,
                              color: t.accentLime,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => c.launchToolById(
                        'qr',
                        customActionLabel: 'Opened Sutradhaar_5G Wi-Fi QR',
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SutradhaarGlyph(
                                  lucideIcon: LucideIcons.wifi,
                                  fallbackIcon: Icons.wifi_rounded,
                                  size: 12,
                                  color: t.accentCyan,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Sutradhaar_5G',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 13,
                            color: t.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class VaultMandiSection extends StatelessWidget {
  final SutradhaarController controller;

  const VaultMandiSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final vaultTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'vault');
    final mandiTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'mandi');

    return Row(
      children: [
        Expanded(
          child: BentoCard(
            tokens: t,
            padding: const EdgeInsets.all(12),
            radius: 22,
            onTap: () => c.launchToolById('vault'),
            child: Row(
              children: [
                SutradhaarSquircleBadge(
                  tool: vaultTool,
                  size: 36,
                  radius: 12,
                  iconSize: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vault',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        'PIN & Passwords',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: t.accentAmber,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BentoCard(
            tokens: t,
            padding: const EdgeInsets.all(12),
            radius: 22,
            onTap: () => c.launchToolById('mandi'),
            child: Row(
              children: [
                SutradhaarSquircleBadge(
                  tool: mandiTool,
                  size: 36,
                  radius: 12,
                  iconSize: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mandi Bhav',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        '₹2,425/qtl',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: t.accentLime,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PinnedNotesSection extends StatelessWidget {
  final SutradhaarController controller;

  const PinnedNotesSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final compact = c.isCompactDensity;

    return BentoCard(
      tokens: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: LucideIcons.fileText,
                fallbackIcon: Icons.description_rounded,
                size: 15,
                color: t.accentAmber,
              ),
              const SizedBox(width: 6),
              Text(
                'Pinned Notes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: t.accentAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${c.quickNotes.length}',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: t.accentAmber,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => c.launchToolById(
                  'notes',
                  customActionLabel: 'Opened Notes Editor',
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+ New / All',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.accentAmber,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                      color: t.accentAmber,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < c.quickNotes.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => c.launchToolById(
                      'notes',
                      customActionLabel: 'Opened note "${c.quickNotes[i].title}"',
                    ),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: t.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: t.accentCyan.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  c.quickNotes[i].tag,
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: t.accentCyan,
                                  ),
                                ),
                              ),
                              SutradhaarGlyph(
                                lucideIcon: c.quickNotes[i].locked
                                    ? LucideIcons.lock
                                    : LucideIcons.pin,
                                fallbackIcon: c.quickNotes[i].locked
                                    ? Icons.lock_rounded
                                    : Icons.push_pin_rounded,
                                size: 12,
                                color: c.quickNotes[i].locked
                                    ? t.accentAmber
                                    : t.accentRose,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.quickNotes[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          if (!compact) ...[
                            const SizedBox(height: 3),
                            Text(
                              c.quickNotes[i].snippet,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Divider(height: 1, color: t.cardBorder),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${c.quickNotes[i].words}w',
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  color: t.textSecondary,
                                ),
                              ),
                              Text(
                                c.quickNotes[i].updated,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class ActivityFeedSection extends StatelessWidget {
  final SutradhaarController controller;

  const ActivityFeedSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final items = c.activityFeed.take(c.isCompactDensity ? 2 : 4).toList();

    return BentoCard(
      tokens: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SutradhaarGlyph(
                    lucideIcon: LucideIcons.activity,
                    fallbackIcon: Icons.show_chart_rounded,
                    size: 15,
                    color: t.accentLime,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Recent Tool Activity',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => c.launchToolById(
                  'history',
                  customActionLabel: 'Opened Unified History',
                ),
                child: Text(
                  'History →',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: t.accentLime,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items) ...[
            Builder(builder: (context) {
              final tool = kAllSutradhaarTools.firstWhere(
                (e) => e.id == item.toolId,
                orElse: () => kAllSutradhaarTools.first,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: () => c.launchToolById(tool.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        SutradhaarSquircleBadge(
                          tool: tool,
                          size: 28,
                          radius: 9,
                          iconSize: 14,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                item.meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          item.time,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 8.5,
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: t.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

