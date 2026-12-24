import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SutradhaarIcon extends StatelessWidget {
  const SutradhaarIcon(
    this.glyph, {
    super.key,
    required this.size,
    required this.color,
  });

  final SutradhaarGlyph glyph;
  final double size;
  final Color color;

  IconData _lucideFor(SutradhaarGlyph g) {
    switch (g) {
      case SutradhaarGlyph.crown:
        return LucideIcons.crown;
      case SutradhaarGlyph.sparkles:
        return LucideIcons.sparkles;
      case SutradhaarGlyph.check:
        return LucideIcons.check;
      case SutradhaarGlyph.checkCircle:
        return LucideIcons.checkCircle2;
      case SutradhaarGlyph.close:
        return LucideIcons.x;
      case SutradhaarGlyph.errorCircle:
        return LucideIcons.xCircle;
      case SutradhaarGlyph.ticket:
        return LucideIcons.ticket;
      case SutradhaarGlyph.qrCode:
        return LucideIcons.qrCode;
      case SutradhaarGlyph.scan:
        return LucideIcons.scanLine;
      case SutradhaarGlyph.copy:
        return LucideIcons.copy;
      case SutradhaarGlyph.paste:
        return LucideIcons.clipboardPaste;
      case SutradhaarGlyph.shieldCheck:
        return LucideIcons.shieldCheck;
      case SutradhaarGlyph.users:
        return LucideIcons.users;
      case SutradhaarGlyph.userPlus:
        return LucideIcons.userPlus;
      case SutradhaarGlyph.trash:
        return LucideIcons.trash2;
      case SutradhaarGlyph.receipt:
        return LucideIcons.receipt;
      case SutradhaarGlyph.download:
        return LucideIcons.download;
      case SutradhaarGlyph.share:
        return LucideIcons.share2;
      case SutradhaarGlyph.gift:
        return LucideIcons.gift;
      case SutradhaarGlyph.globe:
        return LucideIcons.globe;
      case SutradhaarGlyph.reset:
        return LucideIcons.rotateCcw;
      case SutradhaarGlyph.chevronDown:
        return LucideIcons.chevronDown;
      case SutradhaarGlyph.chevronRight:
        return LucideIcons.chevronRight;
      case SutradhaarGlyph.card:
        return LucideIcons.creditCard;
      case SutradhaarGlyph.upi:
        return LucideIcons.smartphone;
      case SutradhaarGlyph.bank:
        return LucideIcons.building2;
      case SutradhaarGlyph.warning:
        return LucideIcons.alertTriangle;
      case SutradhaarGlyph.pause:
        return LucideIcons.pauseCircle;
      case SutradhaarGlyph.play:
        return LucideIcons.playCircle;
      case SutradhaarGlyph.calendar:
        return LucideIcons.calendar;
      case SutradhaarGlyph.award:
        return LucideIcons.award;
      case SutradhaarGlyph.zap:
        return LucideIcons.zap;
    }
  }

  IconData _materialFallback(SutradhaarGlyph g) {
    switch (g) {
      case SutradhaarGlyph.crown:
        return Icons.workspace_premium;
      case SutradhaarGlyph.sparkles:
        return Icons.auto_awesome;
      case SutradhaarGlyph.check:
        return Icons.check;
      case SutradhaarGlyph.checkCircle:
        return Icons.check_circle;
      case SutradhaarGlyph.close:
        return Icons.close;
      case SutradhaarGlyph.errorCircle:
        return Icons.cancel;
      case SutradhaarGlyph.ticket:
        return Icons.confirmation_number;
      case SutradhaarGlyph.qrCode:
        return Icons.qr_code_2;
      case SutradhaarGlyph.scan:
        return Icons.qr_code_scanner;
      case SutradhaarGlyph.copy:
        return Icons.content_copy;
      case SutradhaarGlyph.paste:
        return Icons.content_paste;
      case SutradhaarGlyph.shieldCheck:
        return Icons.verified_user;
      case SutradhaarGlyph.users:
        return Icons.group;
      case SutradhaarGlyph.userPlus:
        return Icons.person_add;
      case SutradhaarGlyph.trash:
        return Icons.delete_outline;
      case SutradhaarGlyph.receipt:
        return Icons.receipt_long;
      case SutradhaarGlyph.download:
        return Icons.download;
      case SutradhaarGlyph.share:
        return Icons.share;
      case SutradhaarGlyph.gift:
        return Icons.card_giftcard;
      case SutradhaarGlyph.globe:
        return Icons.language;
      case SutradhaarGlyph.reset:
        return Icons.restart_alt;
      case SutradhaarGlyph.chevronDown:
        return Icons.expand_more;
      case SutradhaarGlyph.chevronRight:
        return Icons.chevron_right;
      case SutradhaarGlyph.card:
        return Icons.credit_card;
      case SutradhaarGlyph.upi:
        return Icons.phone_android;
      case SutradhaarGlyph.bank:
        return Icons.account_balance;
      case SutradhaarGlyph.warning:
        return Icons.warning_amber_rounded;
      case SutradhaarGlyph.pause:
        return Icons.pause_circle_filled;
      case SutradhaarGlyph.play:
        return Icons.play_circle_filled;
      case SutradhaarGlyph.calendar:
        return Icons.calendar_today;
      case SutradhaarGlyph.award:
        return Icons.military_tech;
      case SutradhaarGlyph.zap:
        return Icons.bolt;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconData = _lucideFor(glyph);
    if (iconData.fontFamily != null) {
      return Icon(iconData, size: size, color: color);
    }
    final fallback = _materialFallback(glyph);
    if (fallback.fontFamily != null) {
      return Icon(fallback, size: size, color: color);
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _FallbackStrokePainter(color: color),
    );
  }
}

enum SutradhaarGlyph {
  crown,
  sparkles,
  check,
  checkCircle,
  close,
  errorCircle,
  ticket,
  qrCode,
  scan,
  copy,
  paste,
  shieldCheck,
  users,
  userPlus,
  trash,
  receipt,
  download,
  share,
  gift,
  globe,
  reset,
  chevronDown,
  chevronRight,
  card,
  upi,
  bank,
  warning,
  pause,
  play,
  calendar,
  award,
  zap,
}

class _FallbackStrokePainter extends CustomPainter {
  const _FallbackStrokePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, size.width * 0.09);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.38,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FallbackStrokePainter oldDelegate) =>
      oldDelegate.color != color;
}
