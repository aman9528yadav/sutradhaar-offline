import 'package:flutter/material.dart';

class AppIcon extends StatelessWidget {
  final IconData lucideIcon;
  final IconData? fallbackIcon;
  final double size;
  final Color color;
  final String? semanticLabel;

  const AppIcon({
    super.key,
    required this.lucideIcon,
    this.fallbackIcon,
    required this.size,
    required this.color,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final IconData effective = lucideIcon.fontFamily != null
        ? lucideIcon
        : (fallbackIcon ?? Icons.circle_outlined);

    return Icon(
      effective,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
