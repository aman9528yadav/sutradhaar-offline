import 'package:flutter/material.dart';

class SevenSegmentLedDisplay extends StatefulWidget {
  final String hh;
  final String mm;
  final String ss;
  final String cs;
  final bool showHours;
  final Color activeColor;
  final double brightness;
  final Offset pixelShift;
  final bool pulse;
  final VoidCallback? onSingleTap;
  final VoidCallback? onDoubleTap;
  final ValueChanged<String>? onSwipeHorizontal;
  final ValueChanged<double>? onBrightnessChange;

  const SevenSegmentLedDisplay({
    super.key,
    required this.hh,
    required this.mm,
    required this.ss,
    required this.cs,
    required this.showHours,
    required this.activeColor,
    required this.brightness,
    required this.pixelShift,
    required this.pulse,
    this.onSingleTap,
    this.onDoubleTap,
    this.onSwipeHorizontal,
    this.onBrightnessChange,
  });

  @override
  State<SevenSegmentLedDisplay> createState() => _SevenSegmentLedDisplayState();
}

class _SevenSegmentLedDisplayState extends State<SevenSegmentLedDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.45,
      upperBound: 1.0,
      value: 1.0,
    );
    if (widget.pulse) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant SevenSegmentLedDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !oldWidget.pulse) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.pulse && oldWidget.pulse) {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onSingleTap,
      onDoubleTap: widget.onDoubleTap,
      onPanEnd: (details) {
        final v = details.velocity.pixelsPerSecond;
        if (v.dx.abs() > 260 && v.dx.abs() > v.dy.abs() * 1.3) {
          widget.onSwipeHorizontal?.call(v.dx < 0 ? 'left' : 'right');
        } else if (v.dy.abs() > 240 && v.dy.abs() > v.dx.abs() * 1.3) {
          widget.onBrightnessChange?.call(v.dy < 0 ? 0.15 : -0.15);
        }
      },
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final effectiveOpacity =
              (widget.brightness * (widget.pulse ? _pulseController.value : 1.0))
                  .clamp(0.15, 1.0);
          return AnimatedOpacity(
            opacity: effectiveOpacity,
            duration: const Duration(milliseconds: 150),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(
                widget.pixelShift.dx,
                widget.pixelShift.dy,
                0,
              ),
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: CustomPaint(
                    size: widget.showHours
                        ? const Size(436, 112)
                        : const Size(356, 112),
                    painter: _SevenSegmentClockPainter(
                      hh: widget.hh,
                      mm: widget.mm,
                      ss: widget.ss,
                      cs: widget.cs,
                      showHours: widget.showHours,
                      activeColor: widget.activeColor,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SevenSegmentClockPainter extends CustomPainter {
  final String hh;
  final String mm;
  final String ss;
  final String cs;
  final bool showHours;
  final Color activeColor;

  const _SevenSegmentClockPainter({
    required this.hh,
    required this.mm,
    required this.ss,
    required this.cs,
    required this.showHours,
    required this.activeColor,
  });

  static const Map<String, List<int>> _segmentMap = {
    '0': [1, 1, 1, 1, 1, 1, 0],
    '1': [0, 1, 1, 0, 0, 0, 0],
    '2': [1, 1, 0, 1, 1, 0, 1],
    '3': [1, 1, 1, 1, 0, 0, 1],
    '4': [0, 1, 1, 0, 0, 1, 1],
    '5': [1, 0, 1, 1, 0, 1, 1],
    '6': [1, 0, 1, 1, 1, 1, 1],
    '7': [1, 1, 1, 0, 0, 0, 0],
    '8': [1, 1, 1, 1, 1, 1, 1],
    '9': [1, 1, 1, 1, 0, 1, 1],
  };

  void _drawDigit(Canvas canvas, String char, double x, double y, double scale) {
    final active = _segmentMap[char] ?? _segmentMap['0']!;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    final ghostPaint = Paint()
      ..color = const Color(0xFF151515)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scale);

    final segments = <Path>[
      Path()
        ..moveTo(12, 4)
        ..lineTo(48, 4)
        ..lineTo(42, 12)
        ..lineTo(18, 12)
        ..close(),
      Path()
        ..moveTo(50, 6)
        ..lineTo(56, 12)
        ..lineTo(56, 46)
        ..lineTo(50, 52)
        ..lineTo(44, 46)
        ..lineTo(44, 12)
        ..close(),
      Path()
        ..moveTo(50, 56)
        ..lineTo(56, 62)
        ..lineTo(56, 96)
        ..lineTo(50, 102)
        ..lineTo(44, 96)
        ..lineTo(44, 62)
        ..close(),
      Path()
        ..moveTo(18, 96)
        ..lineTo(42, 96)
        ..lineTo(48, 104)
        ..lineTo(12, 104)
        ..close(),
      Path()
        ..moveTo(10, 56)
        ..lineTo(16, 62)
        ..lineTo(16, 96)
        ..lineTo(10, 102)
        ..lineTo(4, 96)
        ..lineTo(4, 62)
        ..close(),
      Path()
        ..moveTo(10, 6)
        ..lineTo(16, 12)
        ..lineTo(16, 46)
        ..lineTo(10, 52)
        ..lineTo(4, 46)
        ..lineTo(4, 12)
        ..close(),
      Path()
        ..moveTo(12, 54)
        ..lineTo(18, 49)
        ..lineTo(42, 49)
        ..lineTo(48, 54)
        ..lineTo(42, 59)
        ..lineTo(18, 59)
        ..close(),
    ];

    for (var i = 0; i < segments.length; i++) {
      canvas.drawPath(segments[i], active[i] == 1 ? activePaint : ghostPaint);
    }

    canvas.restore();
  }

  void _drawColon(Canvas canvas, double x, double y) {
    final paint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(x, y);
    canvas.drawCircle(const Offset(9, 34), 6, paint);
    canvas.drawCircle(const Offset(9, 74), 6, paint);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (showHours) {
      _drawDigit(canvas, hh[0], 4, 4, 1.0);
      _drawDigit(canvas, hh[1], 68, 4, 1.0);
      _drawColon(canvas, 132, 4);
      _drawDigit(canvas, mm[0], 154, 4, 1.0);
      _drawDigit(canvas, mm[1], 218, 4, 1.0);
      _drawColon(canvas, 282, 4);
      _drawDigit(canvas, ss[0], 304, 4, 1.0);
      _drawDigit(canvas, ss[1], 368, 4, 1.0);
    } else {
      _drawDigit(canvas, mm[0], 4, 4, 1.0);
      _drawDigit(canvas, mm[1], 68, 4, 1.0);
      _drawColon(canvas, 132, 4);
      _drawDigit(canvas, ss[0], 154, 4, 1.0);
      _drawDigit(canvas, ss[1], 218, 4, 1.0);
      _drawDigit(canvas, cs[0], 286, 60, 0.46);
      _drawDigit(canvas, cs[1], 317, 60, 0.46);
    }
  }

  @override
  bool shouldRepaint(covariant _SevenSegmentClockPainter oldDelegate) {
    return oldDelegate.hh != hh ||
        oldDelegate.mm != mm ||
        oldDelegate.ss != ss ||
        oldDelegate.cs != cs ||
        oldDelegate.showHours != showHours ||
        oldDelegate.activeColor != activeColor;
  }
}
