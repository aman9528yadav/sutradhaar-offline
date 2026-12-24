import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/mandi_formatters.dart';

Future<String?> showMandiDatePicker({
  required BuildContext context,
  required AppThemeTokens ui,
  required String currentIsoDate,
}) async {
  final parsed = DateTime.tryParse(currentIsoDate) ?? DateTime.now();
  final today = DateTime.now();
  final firstDate = DateTime(today.year - 2, 1, 1);
  final lastDate = DateTime(today.year + 1, 12, 31);
  final initialDate = parsed.isBefore(firstDate)
      ? firstDate
      : (parsed.isAfter(lastDate) ? lastDate : parsed);

  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    helpText: 'मंडी भाव तारीख चुनें',
    cancelText: 'रद्द करें',
    confirmText: 'चुनें',
    builder: (ctx, child) {
      final isDark = ui.isDarkEmerald;
      return Theme(
        data: Theme.of(ctx).copyWith(
          brightness: isDark ? Brightness.dark : Brightness.light,
          colorScheme: isDark
              ? ColorScheme.dark(
                  primary: const Color(0xFF10B981),
                  onPrimary: const Color(0xFF041F17),
                  surface: ui.cardBg,
                  onSurface: ui.textPrimary,
                  secondary: const Color(0xFFFCD34D),
                  onSecondary: const Color(0xFF022C22),
                )
              : ColorScheme.light(
                  primary: const Color(0xFF065F46),
                  onPrimary: Colors.white,
                  surface: ui.cardBg,
                  onSurface: ui.textPrimary,
                  secondary: const Color(0xFF047857),
                  onSecondary: Colors.white,
                ),
          dialogTheme: DialogThemeData(backgroundColor: ui.cardBg),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );

  if (picked == null) return null;
  return getCurrentLocalIsoDate(picked);
}
