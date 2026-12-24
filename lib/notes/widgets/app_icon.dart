import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppGlyph {
  fileText,
  lock,
  unlock,
  pin,
  archive,
  trash2,
  rotateCcw,
  plus,
  search,
  layoutGrid,
  list,
  sun,
  moon,
  sparkles,
  chevronLeft,
  arrowLeft,
  undo2,
  redo2,
  moreHorizontal,
  checkSquare,
  square,
  bold,
  italic,
  underline,
  strikethrough,
  heading1,
  slash,
  calendar,
  wallet,
  link2,
  eye,
  eyeOff,
  copy,
  barChart2,
  x,
  check,
  keyRound,
  shieldCheck,
  tag,
  palette,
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

  static IconData _resolveLucide(AppGlyph glyph) {
    switch (glyph) {
      case AppGlyph.fileText:
        return LucideIcons.fileText;
      case AppGlyph.lock:
        return LucideIcons.lock;
      case AppGlyph.unlock:
        return LucideIcons.unlock;
      case AppGlyph.pin:
        return LucideIcons.pin;
      case AppGlyph.archive:
        return LucideIcons.archive;
      case AppGlyph.trash2:
        return LucideIcons.trash2;
      case AppGlyph.rotateCcw:
        return LucideIcons.rotateCcw;
      case AppGlyph.plus:
        return LucideIcons.plus;
      case AppGlyph.search:
        return LucideIcons.search;
      case AppGlyph.layoutGrid:
        return LucideIcons.layoutGrid;
      case AppGlyph.list:
        return LucideIcons.list;
      case AppGlyph.sun:
        return LucideIcons.sun;
      case AppGlyph.moon:
        return LucideIcons.moon;
      case AppGlyph.sparkles:
        return LucideIcons.sparkles;
      case AppGlyph.chevronLeft:
        return LucideIcons.chevronLeft;
      case AppGlyph.arrowLeft:
        return LucideIcons.arrowLeft;
      case AppGlyph.undo2:
        return LucideIcons.undo2;
      case AppGlyph.redo2:
        return LucideIcons.redo2;
      case AppGlyph.moreHorizontal:
        return LucideIcons.moreHorizontal;
      case AppGlyph.checkSquare:
        return LucideIcons.checkSquare;
      case AppGlyph.square:
        return LucideIcons.square;
      case AppGlyph.bold:
        return LucideIcons.bold;
      case AppGlyph.italic:
        return LucideIcons.italic;
      case AppGlyph.underline:
        return LucideIcons.underline;
      case AppGlyph.strikethrough:
        return LucideIcons.strikethrough;
      case AppGlyph.heading1:
        return LucideIcons.heading1;
      case AppGlyph.slash:
        return LucideIcons.slash;
      case AppGlyph.calendar:
        return LucideIcons.calendar;
      case AppGlyph.wallet:
        return LucideIcons.wallet;
      case AppGlyph.link2:
        return LucideIcons.link2;
      case AppGlyph.eye:
        return LucideIcons.eye;
      case AppGlyph.eyeOff:
        return LucideIcons.eyeOff;
      case AppGlyph.copy:
        return LucideIcons.copy;
      case AppGlyph.barChart2:
        return LucideIcons.barChart2;
      case AppGlyph.x:
        return LucideIcons.x;
      case AppGlyph.check:
        return LucideIcons.check;
      case AppGlyph.keyRound:
        return LucideIcons.keyRound;
      case AppGlyph.shieldCheck:
        return LucideIcons.shieldCheck;
      case AppGlyph.tag:
        return LucideIcons.tag;
      case AppGlyph.palette:
        return LucideIcons.palette;
    }
  }

  static IconData _resolveMaterialFallback(AppGlyph glyph) {
    switch (glyph) {
      case AppGlyph.fileText:
        return Icons.description_outlined;
      case AppGlyph.lock:
        return Icons.lock_outline_rounded;
      case AppGlyph.unlock:
        return Icons.lock_open_rounded;
      case AppGlyph.pin:
        return Icons.push_pin_outlined;
      case AppGlyph.archive:
        return Icons.archive_outlined;
      case AppGlyph.trash2:
        return Icons.delete_outline_rounded;
      case AppGlyph.rotateCcw:
        return Icons.restore_rounded;
      case AppGlyph.plus:
        return Icons.add_rounded;
      case AppGlyph.search:
        return Icons.search_rounded;
      case AppGlyph.layoutGrid:
        return Icons.grid_view_rounded;
      case AppGlyph.list:
        return Icons.view_list_rounded;
      case AppGlyph.sun:
        return Icons.light_mode_outlined;
      case AppGlyph.moon:
        return Icons.dark_mode_outlined;
      case AppGlyph.sparkles:
        return Icons.auto_awesome_outlined;
      case AppGlyph.chevronLeft:
        return Icons.chevron_left_rounded;
      case AppGlyph.arrowLeft:
        return Icons.arrow_back_rounded;
      case AppGlyph.undo2:
        return Icons.undo_rounded;
      case AppGlyph.redo2:
        return Icons.redo_rounded;
      case AppGlyph.moreHorizontal:
        return Icons.more_horiz_rounded;
      case AppGlyph.checkSquare:
        return Icons.check_box_outlined;
      case AppGlyph.square:
        return Icons.check_box_outline_blank_rounded;
      case AppGlyph.bold:
        return Icons.format_bold_rounded;
      case AppGlyph.italic:
        return Icons.format_italic_rounded;
      case AppGlyph.underline:
        return Icons.format_underlined_rounded;
      case AppGlyph.strikethrough:
        return Icons.strikethrough_s_rounded;
      case AppGlyph.heading1:
        return Icons.title_rounded;
      case AppGlyph.slash:
        return Icons.code_rounded;
      case AppGlyph.calendar:
        return Icons.calendar_today_outlined;
      case AppGlyph.wallet:
        return Icons.account_balance_wallet_outlined;
      case AppGlyph.link2:
        return Icons.link_rounded;
      case AppGlyph.eye:
        return Icons.visibility_outlined;
      case AppGlyph.eyeOff:
        return Icons.visibility_off_outlined;
      case AppGlyph.copy:
        return Icons.copy_rounded;
      case AppGlyph.barChart2:
        return Icons.bar_chart_rounded;
      case AppGlyph.x:
        return Icons.close_rounded;
      case AppGlyph.check:
        return Icons.check_rounded;
      case AppGlyph.keyRound:
        return Icons.vpn_key_outlined;
      case AppGlyph.shieldCheck:
        return Icons.verified_user_outlined;
      case AppGlyph.tag:
        return Icons.sell_outlined;
      case AppGlyph.palette:
        return Icons.palette_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lucideData = _resolveLucide(glyph);
    final effectiveData =
        lucideData.codePoint > 0 ? lucideData : _resolveMaterialFallback(glyph);
    return Icon(
      effectiveData,
      size: size,
      color: color,
    );
  }
}
