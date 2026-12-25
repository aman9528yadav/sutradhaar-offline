import 'package:flutter/material.dart';

@immutable
class SutradhaarTokens extends ThemeExtension<SutradhaarTokens> {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color borderAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentSaffron;
  final Color accentGold;
  final Color onAccent;
  final Color success;
  final Color successSurface;
  final Color danger;
  final Color dangerSurface;
  final Color warning;
  final Color warningSurface;

  const SutradhaarTokens({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.borderAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentSaffron,
    required this.accentGold,
    required this.onAccent,
    required this.success,
    required this.successSurface,
    required this.danger,
    required this.dangerSurface,
    required this.warning,
    required this.warningSurface,
  });

  static const SutradhaarTokens lightTokens = SutradhaarTokens(
    bgPrimary: Color(0xFFF4F6FA),
    bgSecondary: Color(0xFFEDF1F7),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF8FAFC),
    borderSubtle: Color(0xFFE6EAF2),
    borderAccent: Color(0x66D97706),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    accentSaffron: Color(0xFFD97706),
    accentGold: Color(0xFFF59E0B),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF059669),
    successSurface: Color(0x1A059669),
    danger: Color(0xFFDC2626),
    dangerSurface: Color(0x1ADC2626),
    warning: Color(0xFFD97706),
    warningSurface: Color(0x1AD97706),
  );

  static const SutradhaarTokens obsidianGold = SutradhaarTokens(
    bgPrimary: Color(0xFF090B10),
    bgSecondary: Color(0xFF0E121B),
    surfaceCard: Color(0xFF131824),
    surfaceElevated: Color(0xFF1B2233),
    borderSubtle: Color(0xFF252E42),
    borderAccent: Color(0x66F59E0B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accentSaffron: Color(0xFFF59E0B),
    accentGold: Color(0xFFFBBF24),
    onAccent: Color(0xFF090B10),
    success: Color(0xFF10B981),
    successSurface: Color(0x1F10B981),
    danger: Color(0xFFEF4444),
    dangerSurface: Color(0x1FEF4444),
    warning: Color(0xFFF97316),
    warningSurface: Color(0x1FF97316),
  );

  @override
  SutradhaarTokens copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? borderAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accentSaffron,
    Color? accentGold,
    Color? onAccent,
    Color? success,
    Color? successSurface,
    Color? danger,
    Color? dangerSurface,
    Color? warning,
    Color? warningSurface,
  }) {
    return SutradhaarTokens(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderAccent: borderAccent ?? this.borderAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accentSaffron: accentSaffron ?? this.accentSaffron,
      accentGold: accentGold ?? this.accentGold,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
    );
  }

  @override
  SutradhaarTokens lerp(ThemeExtension<SutradhaarTokens>? other, double t) {
    if (other is! SutradhaarTokens) return this;
    return SutradhaarTokens(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderAccent: Color.lerp(borderAccent, other.borderAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accentSaffron: Color.lerp(accentSaffron, other.accentSaffron, t)!,
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
    );
  }
}

class SutradhaarTheme {
  static ThemeData build({bool isDark = true}) {
    final tokens = isDark
        ? SutradhaarTokens.obsidianGold
        : SutradhaarTokens.lightTokens;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: tokens.bgPrimary,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: tokens.accentSaffron,
              onPrimary: tokens.onAccent,
              secondary: tokens.accentGold,
              onSecondary: tokens.onAccent,
              surface: tokens.surfaceCard,
              onSurface: tokens.textPrimary,
              error: tokens.danger,
              onError: tokens.textPrimary,
            )
          : ColorScheme.light(
              primary: tokens.accentSaffron,
              onPrimary: tokens.onAccent,
              secondary: tokens.accentGold,
              onSecondary: tokens.onAccent,
              surface: tokens.surfaceCard,
              onSurface: tokens.textPrimary,
              error: tokens.danger,
              onError: Colors.white,
            ),
      dividerColor: tokens.borderSubtle,
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }

  static SutradhaarTokens of(BuildContext context) {
    return Theme.of(context).extension<SutradhaarTokens>() ??
        SutradhaarTokens.obsidianGold;
  }
}
