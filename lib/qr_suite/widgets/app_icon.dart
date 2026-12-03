import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppGlyph {
  qrCode,
  scanLine,
  history,
  wifi,
  indianRupee,
  link2,
  userSquare2,
  fileText,
  copy,
  download,
  share2,
  star,
  starFilled,
  trash2,
  camera,
  cameraOff,
  sliders,
  eye,
  eyeOff,
  lock,
  externalLink,
  refreshCw,
  upload,
  checkCircle2,
  alertCircle,
  smartphone,
  signal,
  batteryCharging,
  x,
  calendar,
  mapPin,
  messageSquare,
  maximize2,
  printer,
  shieldAlert,
  shieldCheck,
  image,
  sun,
  moon,
}

class AppIcon extends StatelessWidget {
  final AppGlyph glyph;
  final double size;
  final Color color;

  const AppIcon(
    this.glyph, {
    super.key,
    required this.size,
    required this.color,
  });

  IconData _resolveLucideData(AppGlyph g) {
    switch (g) {
      case AppGlyph.qrCode:
        return LucideIcons.qrCode;
      case AppGlyph.scanLine:
        return LucideIcons.scanLine;
      case AppGlyph.history:
        return LucideIcons.history;
      case AppGlyph.wifi:
        return LucideIcons.wifi;
      case AppGlyph.indianRupee:
        return LucideIcons.indianRupee;
      case AppGlyph.link2:
        return LucideIcons.link2;
      case AppGlyph.userSquare2:
        return LucideIcons.userSquare2;
      case AppGlyph.fileText:
        return LucideIcons.fileText;
      case AppGlyph.copy:
        return LucideIcons.copy;
      case AppGlyph.download:
        return LucideIcons.download;
      case AppGlyph.share2:
        return LucideIcons.share2;
      case AppGlyph.star:
      case AppGlyph.starFilled:
        return LucideIcons.star;
      case AppGlyph.trash2:
        return LucideIcons.trash2;
      case AppGlyph.camera:
        return LucideIcons.camera;
      case AppGlyph.cameraOff:
        return LucideIcons.cameraOff;
      case AppGlyph.sliders:
        return LucideIcons.sliders;
      case AppGlyph.eye:
        return LucideIcons.eye;
      case AppGlyph.eyeOff:
        return LucideIcons.eyeOff;
      case AppGlyph.lock:
        return LucideIcons.lock;
      case AppGlyph.externalLink:
        return LucideIcons.externalLink;
      case AppGlyph.refreshCw:
        return LucideIcons.refreshCw;
      case AppGlyph.upload:
        return LucideIcons.upload;
      case AppGlyph.checkCircle2:
        return LucideIcons.checkCircle2;
      case AppGlyph.alertCircle:
        return LucideIcons.alertCircle;
      case AppGlyph.smartphone:
        return LucideIcons.smartphone;
      case AppGlyph.signal:
        return LucideIcons.signal;
      case AppGlyph.batteryCharging:
        return LucideIcons.batteryCharging;
      case AppGlyph.x:
        return LucideIcons.x;
      case AppGlyph.calendar:
        return LucideIcons.calendar;
      case AppGlyph.mapPin:
        return LucideIcons.mapPin;
      case AppGlyph.messageSquare:
        return LucideIcons.messageSquare;
      case AppGlyph.maximize2:
        return LucideIcons.maximize2;
      case AppGlyph.printer:
        return LucideIcons.printer;
      case AppGlyph.shieldAlert:
        return LucideIcons.shieldAlert;
      case AppGlyph.shieldCheck:
        return LucideIcons.shieldCheck;
      case AppGlyph.image:
        return LucideIcons.image;
      case AppGlyph.sun:
        return LucideIcons.sun;
      case AppGlyph.moon:
        return LucideIcons.moon;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData data = _resolveLucideData(glyph);
    if (data.codePoint == 0) {
      return CustomPaint(
        size: Size.square(size),
        painter: _FallbackGlyphPainter(glyph: glyph, color: color),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Icon(
          data,
          size: size,
          color: color,
        ),
      ),
    );
  }
}

class _FallbackGlyphPainter extends CustomPainter {
  final AppGlyph glyph;
  final Color color;

  const _FallbackGlyphPainter({required this.glyph, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width * 0.09).clamp(1.2, 2.4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    switch (glyph) {
      case AppGlyph.qrCode:
        canvas.drawRect(
            Rect.fromLTWH(w * 0.15, h * 0.15, w * 0.28, h * 0.28), stroke);
        canvas.drawRect(
            Rect.fromLTWH(w * 0.57, h * 0.15, w * 0.28, h * 0.28), stroke);
        canvas.drawRect(
            Rect.fromLTWH(w * 0.15, h * 0.57, w * 0.28, h * 0.28), stroke);
        canvas.drawLine(
            Offset(w * 0.58, h * 0.62), Offset(w * 0.85, h * 0.62), stroke);
        canvas.drawLine(
            Offset(w * 0.58, h * 0.82), Offset(w * 0.85, h * 0.82), stroke);
        break;
      case AppGlyph.scanLine:
        canvas.drawLine(
            Offset(w * 0.14, h * 0.5), Offset(w * 0.86, h * 0.5), stroke);
        canvas.drawRect(
            Rect.fromLTWH(w * 0.2, h * 0.2, w * 0.6, h * 0.6), stroke);
        break;
      case AppGlyph.star:
      case AppGlyph.starFilled:
        final Path p = Path()
          ..moveTo(w * 0.5, h * 0.12)
          ..lineTo(w * 0.62, h * 0.38)
          ..lineTo(w * 0.9, h * 0.42)
          ..lineTo(w * 0.7, h * 0.62)
          ..lineTo(w * 0.75, h * 0.88)
          ..lineTo(w * 0.5, h * 0.74)
          ..lineTo(w * 0.25, h * 0.88)
          ..lineTo(w * 0.3, h * 0.62)
          ..lineTo(w * 0.1, h * 0.42)
          ..lineTo(w * 0.38, h * 0.38)
          ..close();
        if (glyph == AppGlyph.starFilled) {
          canvas.drawPath(p, stroke..style = PaintingStyle.fill);
        } else {
          canvas.drawPath(p, stroke);
        }
        break;
      case AppGlyph.x:
        canvas.drawLine(
            Offset(w * 0.22, h * 0.22), Offset(w * 0.78, h * 0.78), stroke);
        canvas.drawLine(
            Offset(w * 0.78, h * 0.22), Offset(w * 0.22, h * 0.78), stroke);
        break;
      default:
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.34, stroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
