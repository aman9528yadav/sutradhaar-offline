import 'package:flutter/material.dart';

@immutable
class FlashlightTheme extends ThemeExtension<FlashlightTheme> {
  final bool isDark;
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoftBg;
  final Color accentSoftBorder;
  final Color accentSoftText;
  final Color onAccent;
  final Color torchOnBg;
  final Color torchOnBorder;
  final Color torchOnText;
  final Color torchOffBg;
  final Color torchOffBorder;
  final Color torchOffText;
  final Color danger;
  final Color dangerSoftBg;
  final Color dangerSoftText;
  final Color scrim;
  final Color shadow;

  const FlashlightTheme({
    required this.isDark,
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoftBg,
    required this.accentSoftBorder,
    required this.accentSoftText,
    required this.onAccent,
    required this.torchOnBg,
    required this.torchOnBorder,
    required this.torchOnText,
    required this.torchOffBg,
    required this.torchOffBorder,
    required this.torchOffText,
    required this.danger,
    required this.dangerSoftBg,
    required this.dangerSoftText,
    required this.scrim,
    required this.shadow,
  });

  static const FlashlightTheme light = FlashlightTheme(
    isDark: false,
    scaffoldBg: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF4F46E5),
    accentSoftBg: Color(0xFFEEF2FF),
    accentSoftBorder: Color(0xFFC7D2FE),
    accentSoftText: Color(0xFF4338CA),
    onAccent: Color(0xFFFFFFFF),
    torchOnBg: Color(0xFF065F46),
    torchOnBorder: Color(0xFF10B981),
    torchOnText: Color(0xFFFFFFFF),
    torchOffBg: Color(0xFFF1F5F9),
    torchOffBorder: Color(0xFFCBD5E1),
    torchOffText: Color(0xFF475569),
    danger: Color(0xFFDC2626),
    dangerSoftBg: Color(0xFFFEF2F2),
    dangerSoftText: Color(0xFF991B1B),
    scrim: Color(0x99000000),
    shadow: Color(0x1A0F172A),
  );

  static const FlashlightTheme dark = FlashlightTheme(
    isDark: true,
    scaffoldBg: Color(0xFF020617),
    surface: Color(0xFF0F172A),
    surfaceElevated: Color(0xFF1E293B),
    surfaceMuted: Color(0xFF0F172A),
    border: Color(0xFF1E293B),
    borderStrong: Color(0xFF334155),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF4F46E5),
    accentSoftBg: Color(0x661E1B4B),
    accentSoftBorder: Color(0x99312E81),
    accentSoftText: Color(0xFFA5B4FC),
    onAccent: Color(0xFFFFFFFF),
    torchOnBg: Color(0xFF065F46),
    torchOnBorder: Color(0xFF34D399),
    torchOnText: Color(0xFFFFFFFF),
    torchOffBg: Color(0xFF1E293B),
    torchOffBorder: Color(0xFF334155),
    torchOffText: Color(0xFF94A3B8),
    danger: Color(0xFFFB7185),
    dangerSoftBg: Color(0x804C0519),
    dangerSoftText: Color(0xFFFCA5A5),
    scrim: Color(0xCC000000),
    shadow: Color(0x4D000000),
  );

  @override
  FlashlightTheme copyWith({bool? isDark}) {
    return (isDark ?? this.isDark) ? dark : light;
  }

  @override
  FlashlightTheme lerp(ThemeExtension<FlashlightTheme>? other, double t) {
    if (other is! FlashlightTheme) return this;
    return t < 0.5 ? this : other;
  }

  static ThemeData buildThemeData(bool darkMode) {
    final tokens = darkMode ? dark : light;
    final base = darkMode ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor: tokens.scaffoldBg,
      colorScheme: ColorScheme(
        brightness: darkMode ? Brightness.dark : Brightness.light,
        primary: tokens.accent,
        onPrimary: tokens.onAccent,
        secondary: tokens.torchOnBorder,
        onSecondary: Colors.white,
        error: tokens.danger,
        onError: Colors.white,
        surface: tokens.surface,
        onSurface: tokens.textPrimary,
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}

extension FlashlightThemeBuildContext on BuildContext {
  FlashlightTheme get tokens =>
      Theme.of(this).extension<FlashlightTheme>() ?? FlashlightTheme.light;
}
