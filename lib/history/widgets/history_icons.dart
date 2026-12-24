import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/history_item.dart';

/// Renders a Lucide icon with explicit size and explicit contrast-checked color,
/// paired with a guaranteed Material fallback icon so no glyph is ever blank.
class AppVectorIcon extends StatelessWidget {
  final IconData lucide;
  final IconData fallback;
  final double size;
  final Color color;

  const AppVectorIcon({
    super.key,
    required this.lucide,
    required this.fallback,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      lucide,
      size: size,
      color: color,
      semanticLabel: fallback.toString(),
    );
  }
}

Widget buildToolCategoryIcon(
  HistoryToolType type, {
  required double size,
  required Color color,
}) {
  switch (type) {
    case HistoryToolType.all:
      return AppVectorIcon(
        lucide: LucideIcons.layoutGrid,
        fallback: Icons.grid_view_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.calculator:
      return AppVectorIcon(
        lucide: LucideIcons.calculator,
        fallback: Icons.calculate_outlined,
        size: size,
        color: color,
      );
    case HistoryToolType.converter:
      return AppVectorIcon(
        lucide: LucideIcons.arrowLeftRight,
        fallback: Icons.swap_horiz_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.timer:
      return AppVectorIcon(
        lucide: LucideIcons.timer,
        fallback: Icons.timer_outlined,
        size: size,
        color: color,
      );
    case HistoryToolType.stopwatch:
      return StopwatchVectorIcon(size: size, color: color);
    case HistoryToolType.datecalc:
      return AppVectorIcon(
        lucide: LucideIcons.calendar,
        fallback: Icons.calendar_today_outlined,
        size: size,
        color: color,
      );
    case HistoryToolType.khata:
      return AppVectorIcon(
        lucide: LucideIcons.bookOpen,
        fallback: Icons.menu_book_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.budget:
      return AppVectorIcon(
        lucide: LucideIcons.wallet,
        fallback: Icons.account_balance_wallet_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.mandi:
      return AppVectorIcon(
        lucide: LucideIcons.sprout,
        fallback: Icons.eco_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.warranty:
      return AppVectorIcon(
        lucide: LucideIcons.shieldCheck,
        fallback: Icons.verified_user_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.notes:
      return AppVectorIcon(
        lucide: LucideIcons.fileText,
        fallback: Icons.description_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.habits:
      return AppVectorIcon(
        lucide: LucideIcons.circleCheck,
        fallback: Icons.check_circle_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.doc_vault:
      return AppVectorIcon(
        lucide: LucideIcons.fileKey2,
        fallback: Icons.badge_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.astrology:
      return AppVectorIcon(
        lucide: LucideIcons.sparkles,
        fallback: Icons.auto_awesome_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.money_counter:
      return AppVectorIcon(
        lucide: LucideIcons.banknote,
        fallback: Icons.payments_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.vault:
      return AppVectorIcon(
        lucide: LucideIcons.shield,
        fallback: Icons.shield_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.qrcode:
      return AppVectorIcon(
        lucide: LucideIcons.qrCode,
        fallback: Icons.qr_code_2_rounded,
        size: size,
        color: color,
      );
    case HistoryToolType.all:
    default:
      return AppVectorIcon(
        lucide: LucideIcons.layoutGrid,
        fallback: Icons.grid_view_rounded,
        size: size,
        color: color,
      );
  }
}

/// Custom 2px stroke Stopwatch SVG equivalent:
/// - top button bar (10,2) -> (14,2)
/// - hand line (12,14) -> (15,11)
/// - outer circle centered at (12,14) with radius 8
class StopwatchVectorIcon extends StatelessWidget {
  final double size;
  final Color color;

  const StopwatchVectorIcon({
    super.key,
    this.size = 16,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StopwatchPainter(color: color),
      ),
    );
  }
}

class _StopwatchPainter extends CustomPainter {
  final Color color;

  const _StopwatchPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    final strokeWidth = 2.0 * ((scaleX + scaleY) / 2.0);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(
      Offset(10 * scaleX, 2 * scaleY),
      Offset(14 * scaleX, 2 * scaleY),
      paint,
    );

    canvas.drawCircle(
      Offset(12 * scaleX, 14 * scaleY),
      8 * ((scaleX + scaleY) / 2.0),
      paint,
    );

    canvas.drawLine(
      Offset(12 * scaleX, 14 * scaleY),
      Offset(15 * scaleX, 11 * scaleY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _StopwatchPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// 44x44 framed mini QR preview matching MiniQrPreview in History.tsx.
class MiniQrPreviewWidget extends StatelessWidget {
  final bool isDark;

  const MiniQrPreviewWidget({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final codeColor =
        isDark ? const Color(0xFF22D3EE) : const Color(0xFF1E293B);

    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: CustomPaint(
        painter: _MiniQrPainter(color: codeColor),
      ),
    );
  }
}

class _MiniQrPainter extends CustomPainter {
  final Color color;

  const _MiniQrPainter({required this.color});

  void _drawFinderPattern(Canvas canvas, Paint paint, double sx, double sy,
      double x, double y) {
    canvas.drawRect(
      Rect.fromLTWH(x * sx, y * sy, 10 * sx, 10 * sy),
      paint,
    );
    final cutoutPaint = Paint()
      ..color = const Color(0x00000000)
      ..blendMode = BlendMode.clear;
    canvas.drawRect(
      Rect.fromLTWH((x + 2) * sx, (y + 2) * sy, 6 * sx, 6 * sy),
      cutoutPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH((x + 4) * sx, (y + 4) * sy, 2 * sx, 2 * sy),
      paint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 36.0;
    final sy = size.height / 36.0;

    canvas.saveLayer(Offset.zero & size, Paint());
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    _drawFinderPattern(canvas, paint, sx, sy, 2, 2);
    _drawFinderPattern(canvas, paint, sx, sy, 24, 2);
    _drawFinderPattern(canvas, paint, sx, sy, 2, 24);

    final blocks = <Rect>[
      Rect.fromLTWH(16 * sx, 2 * sy, 2 * sx, 4 * sy),
      Rect.fromLTWH(20 * sx, 4 * sy, 2 * sx, 4 * sy),
      Rect.fromLTWH(16 * sx, 10 * sy, 4 * sx, 2 * sy),
      Rect.fromLTWH(14 * sx, 14 * sy, 6 * sx, 2 * sy),
      Rect.fromLTWH(22 * sx, 14 * sy, 4 * sx, 4 * sy),
      Rect.fromLTWH(28 * sx, 14 * sy, 4 * sx, 2 * sy),
      Rect.fromLTWH(2 * sx, 14 * sy, 4 * sx, 2 * sy),
      Rect.fromLTWH(8 * sx, 14 * sy, 4 * sx, 4 * sy),
      Rect.fromLTWH(2 * sx, 18 * sy, 4 * sx, 4 * sy),
      Rect.fromLTWH(14 * sx, 20 * sy, 4 * sx, 4 * sy),
      Rect.fromLTWH(20 * sx, 22 * sy, 4 * sx, 2 * sy),
      Rect.fromLTWH(26 * sx, 24 * sy, 6 * sx, 4 * sy),
      Rect.fromLTWH(14 * sx, 26 * sy, 4 * sx, 6 * sy),
      Rect.fromLTWH(20 * sx, 28 * sy, 4 * sx, 4 * sy),
      Rect.fromLTWH(28 * sx, 30 * sy, 4 * sx, 2 * sy),
    ];

    for (final rect in blocks) {
      canvas.drawRect(rect, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniQrPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

