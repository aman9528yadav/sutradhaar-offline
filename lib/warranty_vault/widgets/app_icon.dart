import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/warranty_models.dart';

enum AppIconName {
  home,
  shieldCheck,
  plus,
  bell,
  search,
  chevronRight,
  copy,
  check,
  fileText,
  phoneCall,
  mail,
  trash2,
  edit3,
  x,
  calendar,
  alertTriangle,
  clock,
  checkCircle2,
  sparkles,
  smartphone,
  tv,
  wind,
  refrigerator,
  headphones,
  wrench,
  car,
  sofa,
  camera,
  rotateCcw,
  externalLink,
  info,
  share2,
  sun,
  moon,
  download,
  upload,
  history,
  tag,
  slidersHorizontal,
}

AppIconName resolveItemIconName(WarrantyItem item) {
  final String lowerName = item.name.toLowerCase();
  if (lowerName.contains('iphone') ||
      lowerName.contains('phone') ||
      lowerName.contains('pixel')) {
    return AppIconName.smartphone;
  }
  if (lowerName.contains('headphone') ||
      lowerName.contains('xm5') ||
      lowerName.contains('buds')) {
    return AppIconName.headphones;
  }
  if (lowerName.contains('tv') || lowerName.contains('oled')) {
    return AppIconName.tv;
  }
  if (lowerName.contains('fridge') || lowerName.contains('refrigerator')) {
    return AppIconName.refrigerator;
  }
  if (lowerName.contains('dyson') || lowerName.contains('vacuum')) {
    return AppIconName.wind;
  }

  switch (item.category) {
    case 'Appliances':
      return AppIconName.refrigerator;
    case 'Home & Living':
      return AppIconName.sofa;
    case 'Automotive':
      return AppIconName.car;
    case 'Tools':
      return AppIconName.wrench;
    default:
      return AppIconName.shieldCheck;
  }
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    required this.size,
    required this.color,
  });

  final AppIconName name;
  final double size;
  final Color color;

  IconData? _primaryLucideData() {
    switch (name) {
      case AppIconName.home:
        return LucideIcons.home;
      case AppIconName.shieldCheck:
        return LucideIcons.shieldCheck;
      case AppIconName.plus:
        return LucideIcons.plus;
      case AppIconName.bell:
        return LucideIcons.bell;
      case AppIconName.search:
        return LucideIcons.search;
      case AppIconName.chevronRight:
        return LucideIcons.chevronRight;
      case AppIconName.copy:
        return LucideIcons.copy;
      case AppIconName.check:
        return LucideIcons.check;
      case AppIconName.fileText:
        return LucideIcons.fileText;
      case AppIconName.phoneCall:
        return LucideIcons.phoneCall;
      case AppIconName.mail:
        return LucideIcons.mail;
      case AppIconName.trash2:
        return LucideIcons.trash2;
      case AppIconName.edit3:
        return LucideIcons.edit3;
      case AppIconName.x:
        return LucideIcons.x;
      case AppIconName.calendar:
        return LucideIcons.calendar;
      case AppIconName.alertTriangle:
        return LucideIcons.alertTriangle;
      case AppIconName.clock:
        return LucideIcons.clock;
      case AppIconName.checkCircle2:
        return LucideIcons.checkCircle2;
      case AppIconName.sparkles:
        return LucideIcons.sparkles;
      case AppIconName.smartphone:
        return LucideIcons.smartphone;
      case AppIconName.tv:
        return LucideIcons.tv;
      case AppIconName.wind:
        return LucideIcons.wind;
      case AppIconName.refrigerator:
        return LucideIcons.refrigerator;
      case AppIconName.headphones:
        return LucideIcons.headphones;
      case AppIconName.wrench:
        return LucideIcons.wrench;
      case AppIconName.car:
        return LucideIcons.car;
      case AppIconName.sofa:
        return LucideIcons.sofa;
      case AppIconName.camera:
        return LucideIcons.camera;
      case AppIconName.rotateCcw:
        return LucideIcons.rotateCcw;
      case AppIconName.externalLink:
        return LucideIcons.externalLink;
      case AppIconName.info:
        return LucideIcons.info;
      case AppIconName.share2:
        return LucideIcons.share2;
      case AppIconName.sun:
        return LucideIcons.sun;
      case AppIconName.moon:
        return LucideIcons.moon;
      case AppIconName.download:
        return LucideIcons.download;
      case AppIconName.upload:
        return LucideIcons.upload;
      case AppIconName.history:
        return LucideIcons.history;
      case AppIconName.tag:
        return LucideIcons.tag;
      case AppIconName.slidersHorizontal:
        return LucideIcons.slidersHorizontal;
    }
  }

  IconData _fallbackMaterialData() {
    switch (name) {
      case AppIconName.home:
        return Icons.home_outlined;
      case AppIconName.shieldCheck:
        return Icons.verified_user_outlined;
      case AppIconName.plus:
        return Icons.add;
      case AppIconName.bell:
        return Icons.notifications_outlined;
      case AppIconName.search:
        return Icons.search;
      case AppIconName.chevronRight:
        return Icons.chevron_right;
      case AppIconName.copy:
        return Icons.copy_outlined;
      case AppIconName.check:
        return Icons.check;
      case AppIconName.fileText:
        return Icons.description_outlined;
      case AppIconName.phoneCall:
        return Icons.phone_outlined;
      case AppIconName.mail:
        return Icons.mail_outline;
      case AppIconName.trash2:
        return Icons.delete_outline;
      case AppIconName.edit3:
        return Icons.edit_outlined;
      case AppIconName.x:
        return Icons.close;
      case AppIconName.calendar:
        return Icons.calendar_today_outlined;
      case AppIconName.alertTriangle:
        return Icons.warning_amber_outlined;
      case AppIconName.clock:
        return Icons.schedule_outlined;
      case AppIconName.checkCircle2:
        return Icons.check_circle_outline;
      case AppIconName.sparkles:
        return Icons.auto_awesome;
      case AppIconName.smartphone:
        return Icons.smartphone;
      case AppIconName.tv:
        return Icons.tv;
      case AppIconName.wind:
        return Icons.air;
      case AppIconName.refrigerator:
        return Icons.kitchen;
      case AppIconName.headphones:
        return Icons.headphones;
      case AppIconName.wrench:
        return Icons.build_outlined;
      case AppIconName.car:
        return Icons.directions_car_outlined;
      case AppIconName.sofa:
        return Icons.weekend_outlined;
      case AppIconName.camera:
        return Icons.photo_camera_outlined;
      case AppIconName.rotateCcw:
        return Icons.refresh;
      case AppIconName.externalLink:
        return Icons.open_in_new;
      case AppIconName.info:
        return Icons.info_outline;
      case AppIconName.share2:
        return Icons.share_outlined;
      case AppIconName.sun:
        return Icons.wb_sunny_outlined;
      case AppIconName.moon:
        return Icons.nightlight_round;
      case AppIconName.download:
        return Icons.download_outlined;
      case AppIconName.upload:
        return Icons.upload_outlined;
      case AppIconName.history:
        return Icons.history;
      case AppIconName.tag:
        return Icons.local_offer_outlined;
      case AppIconName.slidersHorizontal:
        return Icons.tune;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData iconData = _primaryLucideData() ?? _fallbackMaterialData();
    return Icon(
      iconData,
      size: size,
      color: color,
    );
  }
}
