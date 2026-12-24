import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class VaultIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const VaultIcon({
    super.key,
    required this.name,
    required this.size,
    required this.color,
  });

  static IconData? _lucideFor(String name) {
    switch (name) {
      case 'shieldCheck':
        return LucideIcons.shieldCheck;
      case 'shieldAlert':
        return LucideIcons.shieldAlert;
      case 'keyRound':
        return LucideIcons.keyRound;
      case 'search':
        return LucideIcons.search;
      case 'plus':
        return LucideIcons.plus;
      case 'copy':
        return LucideIcons.copy;
      case 'check':
        return LucideIcons.check;
      case 'eye':
        return LucideIcons.eye;
      case 'eyeOff':
        return LucideIcons.eyeOff;
      case 'edit3':
        return LucideIcons.edit3;
      case 'trash2':
        return LucideIcons.trash2;
      case 'refreshCw':
        return LucideIcons.refreshCw;
      case 'sliders':
        return LucideIcons.sliders;
      case 'sparkles':
        return LucideIcons.sparkles;
      case 'x':
        return LucideIcons.x;
      case 'globe':
        return LucideIcons.globe;
      case 'fileText':
        return LucideIcons.fileText;
      case 'briefcase':
        return LucideIcons.briefcase;
      case 'landmark':
        return LucideIcons.landmark;
      case 'users':
        return LucideIcons.users;
      case 'layers':
        return LucideIcons.layers;
      case 'alertTriangle':
        return LucideIcons.alertTriangle;
      case 'star':
        return LucideIcons.star;
      case 'history':
        return LucideIcons.history;
      case 'timer':
        return LucideIcons.timer;
      default:
        return null;
    }
  }

  static IconData _fallbackFor(String name) {
    switch (name) {
      case 'shieldCheck':
        return Icons.verified_user_outlined;
      case 'shieldAlert':
        return Icons.gpp_maybe_outlined;
      case 'keyRound':
        return Icons.vpn_key_outlined;
      case 'search':
        return Icons.search_rounded;
      case 'plus':
        return Icons.add_rounded;
      case 'copy':
        return Icons.content_copy_rounded;
      case 'check':
        return Icons.check_rounded;
      case 'eye':
        return Icons.visibility_outlined;
      case 'eyeOff':
        return Icons.visibility_off_outlined;
      case 'edit3':
        return Icons.edit_outlined;
      case 'trash2':
        return Icons.delete_outline_rounded;
      case 'refreshCw':
        return Icons.refresh_rounded;
      case 'sliders':
        return Icons.tune_rounded;
      case 'sparkles':
        return Icons.auto_awesome_outlined;
      case 'x':
        return Icons.close_rounded;
      case 'globe':
        return Icons.language_rounded;
      case 'fileText':
        return Icons.description_outlined;
      case 'briefcase':
        return Icons.work_outline_rounded;
      case 'landmark':
        return Icons.account_balance_outlined;
      case 'users':
        return Icons.people_outline_rounded;
      case 'layers':
        return Icons.layers_outlined;
      case 'alertTriangle':
        return Icons.warning_amber_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'history':
        return Icons.history_rounded;
      case 'timer':
        return Icons.timer_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData primary = _lucideFor(name) ?? _fallbackFor(name);
    return Icon(
      primary,
      size: size,
      color: color,
    );
  }
}
