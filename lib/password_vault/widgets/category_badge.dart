import 'package:flutter/material.dart';
import '../theme/vault_tokens.dart';
import 'vault_icon.dart';

class CategoryBadge extends StatelessWidget {
  final String category;
  final bool isSmall;

  const CategoryBadge({
    super.key,
    required this.category,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);

    late final String iconName;
    late final Color bgColor;
    late final Color fgColor;
    late final Color borderColor;

    switch (category) {
      case 'Work':
        iconName = 'briefcase';
        bgColor = tokens.accentSoft;
        fgColor = tokens.accentDark;
        borderColor = tokens.accentBorder;
        break;
      case 'Finance':
        iconName = 'landmark';
        bgColor = tokens.successBg;
        fgColor = tokens.successText;
        borderColor = tokens.successBorder;
        break;
      case 'Social':
        iconName = 'users';
        bgColor = const Color(0xFFF0F9FF);
        fgColor = const Color(0xFF0369A1);
        borderColor = const Color(0xFFBAE6FD);
        break;
      case 'Favorites':
        iconName = 'star';
        bgColor = tokens.warningBg;
        fgColor = tokens.warningText;
        borderColor = tokens.warningBorder;
        break;
      case 'All':
        iconName = 'layers';
        bgColor = tokens.surfaceHover;
        fgColor = tokens.textSecondary;
        borderColor = tokens.border;
        break;
      case 'Apps':
      default:
        iconName = 'keyRound';
        bgColor = const Color(0xFFF5F3FF);
        fgColor = const Color(0xFF6D28D9);
        borderColor = const Color(0xFFDDD6FE);
        break;
    }

    final double boxSize = isSmall ? 28 : 40;
    final double iconSize = isSmall ? 14 : 16;
    final double radius = isSmall ? 8 : 12;

    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1),
      ),
      alignment: Alignment.center,
      child: VaultIcon(
        name: iconName,
        size: iconSize,
        color: fgColor,
      ),
    );
  }
}
