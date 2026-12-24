import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppGlyph {
  arrowLeft,
  sun,
  moon,
  star,
  starFilled,
  smartphone,
  maximize,
  check,
  chevronRight,
  x,
  sliders,
  palette,
  bell,
  shield,
  cpu,
  hardDrive,
  globe,
  clock,
  compass,
  save,
  vibrate,
  volume,
  type,
  layoutGrid,
  building,
  mail,
  atSign,
  moonStar,
  lock,
  fingerprint,
  barChart,
  laptop,
  tablet,
  brainCircuit,
  messageSquare,
  search,
  bookOpen,
  download,
  trash,
  helpCircle,
  rotateCcw,
  cloud,
  wifi,
  battery,
  signal,
  alertCircle,
  eye,
  eyeOff,
  systemUpdate,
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
      case AppGlyph.arrowLeft:
        return LucideIcons.arrowLeft;
      case AppGlyph.sun:
        return LucideIcons.sun;
      case AppGlyph.moon:
        return LucideIcons.moon;
      case AppGlyph.star:
      case AppGlyph.starFilled:
        return LucideIcons.star;
      case AppGlyph.smartphone:
        return LucideIcons.smartphone;
      case AppGlyph.maximize:
        return LucideIcons.maximize2;
      case AppGlyph.check:
        return LucideIcons.check;
      case AppGlyph.chevronRight:
        return LucideIcons.chevronRight;
      case AppGlyph.x:
        return LucideIcons.x;
      case AppGlyph.sliders:
        return LucideIcons.sliders;
      case AppGlyph.palette:
        return LucideIcons.palette;
      case AppGlyph.bell:
        return LucideIcons.bell;
      case AppGlyph.shield:
        return LucideIcons.shield;
      case AppGlyph.cpu:
        return LucideIcons.cpu;
      case AppGlyph.hardDrive:
        return LucideIcons.hardDrive;
      case AppGlyph.globe:
        return LucideIcons.globe;
      case AppGlyph.clock:
        return LucideIcons.clock;
      case AppGlyph.compass:
        return LucideIcons.compass;
      case AppGlyph.save:
        return LucideIcons.save;
      case AppGlyph.vibrate:
        return LucideIcons.vibrate;
      case AppGlyph.volume:
        return LucideIcons.volume2;
      case AppGlyph.type:
        return LucideIcons.type;
      case AppGlyph.layoutGrid:
        return LucideIcons.layoutGrid;
      case AppGlyph.building:
        return LucideIcons.building2;
      case AppGlyph.mail:
        return LucideIcons.mail;
      case AppGlyph.atSign:
        return LucideIcons.atSign;
      case AppGlyph.moonStar:
        return LucideIcons.moonStar;
      case AppGlyph.lock:
        return LucideIcons.lock;
      case AppGlyph.fingerprint:
        return LucideIcons.fingerprint;
      case AppGlyph.barChart:
        return LucideIcons.barChart3;
      case AppGlyph.laptop:
        return LucideIcons.laptop;
      case AppGlyph.tablet:
        return LucideIcons.tablet;
      case AppGlyph.brainCircuit:
        return LucideIcons.brainCircuit;
      case AppGlyph.messageSquare:
        return LucideIcons.messageSquare;
      case AppGlyph.search:
        return LucideIcons.search;
      case AppGlyph.bookOpen:
        return LucideIcons.bookOpen;
      case AppGlyph.download:
        return LucideIcons.download;
      case AppGlyph.trash:
        return LucideIcons.trash2;
      case AppGlyph.helpCircle:
        return LucideIcons.helpCircle;
      case AppGlyph.rotateCcw:
        return LucideIcons.rotateCcw;
      case AppGlyph.cloud:
        return LucideIcons.cloud;
      case AppGlyph.wifi:
        return LucideIcons.wifi;
      case AppGlyph.battery:
        return LucideIcons.batteryFull;
      case AppGlyph.signal:
        return LucideIcons.signal;
      case AppGlyph.alertCircle:
        return LucideIcons.alertCircle;
      case AppGlyph.eye:
        return LucideIcons.eye;
      case AppGlyph.eyeOff:
        return LucideIcons.eyeOff;
      case AppGlyph.systemUpdate:
        return LucideIcons.packageCheck;
    }
  }

  static IconData _resolveMaterialFallback(AppGlyph glyph) {
    switch (glyph) {
      case AppGlyph.arrowLeft:
        return Icons.arrow_back_rounded;
      case AppGlyph.sun:
        return Icons.light_mode_rounded;
      case AppGlyph.moon:
        return Icons.dark_mode_rounded;
      case AppGlyph.star:
        return Icons.star_border_rounded;
      case AppGlyph.starFilled:
        return Icons.star_rounded;
      case AppGlyph.smartphone:
        return Icons.smartphone_rounded;
      case AppGlyph.maximize:
        return Icons.fullscreen_rounded;
      case AppGlyph.check:
        return Icons.check_rounded;
      case AppGlyph.chevronRight:
        return Icons.chevron_right_rounded;
      case AppGlyph.x:
        return Icons.close_rounded;
      case AppGlyph.sliders:
        return Icons.tune_rounded;
      case AppGlyph.palette:
        return Icons.palette_outlined;
      case AppGlyph.bell:
        return Icons.notifications_none_rounded;
      case AppGlyph.shield:
        return Icons.shield_outlined;
      case AppGlyph.cpu:
        return Icons.memory_rounded;
      case AppGlyph.hardDrive:
        return Icons.storage_rounded;
      case AppGlyph.globe:
        return Icons.language_rounded;
      case AppGlyph.clock:
        return Icons.access_time_rounded;
      case AppGlyph.compass:
        return Icons.explore_outlined;
      case AppGlyph.save:
        return Icons.save_outlined;
      case AppGlyph.vibrate:
        return Icons.vibration_rounded;
      case AppGlyph.volume:
        return Icons.volume_up_rounded;
      case AppGlyph.type:
        return Icons.text_fields_rounded;
      case AppGlyph.layoutGrid:
        return Icons.grid_view_rounded;
      case AppGlyph.building:
        return Icons.business_rounded;
      case AppGlyph.mail:
        return Icons.mail_outline_rounded;
      case AppGlyph.atSign:
        return Icons.alternate_email_rounded;
      case AppGlyph.moonStar:
        return Icons.nights_stay_outlined;
      case AppGlyph.lock:
        return Icons.lock_outline_rounded;
      case AppGlyph.fingerprint:
        return Icons.fingerprint_rounded;
      case AppGlyph.barChart:
        return Icons.bar_chart_rounded;
      case AppGlyph.laptop:
        return Icons.laptop_mac_rounded;
      case AppGlyph.tablet:
        return Icons.tablet_mac_rounded;
      case AppGlyph.brainCircuit:
        return Icons.psychology_outlined;
      case AppGlyph.messageSquare:
        return Icons.chat_bubble_outline_rounded;
      case AppGlyph.search:
        return Icons.search_rounded;
      case AppGlyph.bookOpen:
        return Icons.menu_book_rounded;
      case AppGlyph.download:
        return Icons.download_rounded;
      case AppGlyph.trash:
        return Icons.delete_outline_rounded;
      case AppGlyph.helpCircle:
        return Icons.help_outline_rounded;
      case AppGlyph.rotateCcw:
        return Icons.refresh_rounded;
      case AppGlyph.cloud:
        return Icons.cloud_outlined;
      case AppGlyph.wifi:
        return Icons.wifi_rounded;
      case AppGlyph.battery:
        return Icons.battery_full_rounded;
      case AppGlyph.signal:
        return Icons.signal_cellular_alt_rounded;
      case AppGlyph.alertCircle:
        return Icons.error_outline_rounded;
      case AppGlyph.eye:
        return Icons.visibility_rounded;
      case AppGlyph.eyeOff:
        return Icons.visibility_off_rounded;
      case AppGlyph.systemUpdate:
        return Icons.system_update_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData primaryData = _resolveLucide(glyph);
    // Universal fallback if fontFamily is absent in restricted web/test bundles
    final IconData resolvedData =
        primaryData.fontFamily != null ? primaryData : _resolveMaterialFallback(glyph);

    return Icon(
      resolvedData,
      size: size,
      color: color,
    );
  }
}
