import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';

class ThemedDropdown extends StatelessWidget {
  final AppThemeTokens ui;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const ThemedDropdown({
    super.key,
    required this.ui,
    required this.value,
    required this.items,
    required this.onChanged,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final safeItems = items.isEmpty ? [''] : items;
    final effectiveValue = safeItems.contains(value) ? value : safeItems.first;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ui.inputBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: ui.inputBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveValue,
          isExpanded: true,
          isDense: true,
          dropdownColor: ui.cardBg,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: ui.textMuted,
          ),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: ui.textPrimary,
          ),
          items: safeItems.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: ui.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}
