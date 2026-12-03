import 'package:flutter/material.dart';

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  final bool isDark;
  final Color outerBgStart;
  final Color outerBgMid;
  final Color outerBgEnd;
  final Color frameBorder;
  final Color frameShadow;
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentHover;
  final Color accentSoftBg;
  final Color accentSoftBorder;
  final Color accentSoftText;
  final Color onAccent;
  final Color emeraldBg;
  final Color emeraldBorder;
  final Color emeraldText;
  final Color emeraldSolid;
  final Color amberBg;
  final Color amberBorder;
  final Color amberText;
  final Color roseBg;
  final Color roseBorder;
  final Color roseText;
  final Color roseSolid;

  const AppThemeTokens({
    required this.isDark,
    required this.outerBgStart,
    required this.outerBgMid,
    required this.outerBgEnd,
    required this.frameBorder,
    required this.frameShadow,
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentHover,
    required this.accentSoftBg,
    required this.accentSoftBorder,
    required this.accentSoftText,
    required this.onAccent,
    required this.emeraldBg,
    required this.emeraldBorder,
    required this.emeraldText,
    required this.emeraldSolid,
    required this.amberBg,
    required this.amberBorder,
    required this.amberText,
    required this.roseBg,
    required this.roseBorder,
    required this.roseText,
    required this.roseSolid,
  });

  static const AppThemeTokens light = AppThemeTokens(
    isDark: false,
    outerBgStart: Color(0xFFE2E8F0),
    outerBgMid: Color(0xFFEEF2FF),
    outerBgEnd: Color(0xFFE2E8F0),
    frameBorder: Color(0xFF0F172A),
    frameShadow: Color(0x2E0F172A),
    scaffoldBg: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFE2E8F0),
    surfaceSubtle: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF4F46E5),
    accentHover: Color(0xFF4338CA),
    accentSoftBg: Color(0xFFEEF2FF),
    accentSoftBorder: Color(0xFFC7D2FE),
    accentSoftText: Color(0xFF4338CA),
    onAccent: Color(0xFFFFFFFF),
    emeraldBg: Color(0xFFECFDF5),
    emeraldBorder: Color(0xFFA7F3D0),
    emeraldText: Color(0xFF065F46),
    emeraldSolid: Color(0xFF059669),
    amberBg: Color(0xFFFFFBEB),
    amberBorder: Color(0xFFFDE68A),
    amberText: Color(0xFF92400E),
    roseBg: Color(0xFFFFF1F2),
    roseBorder: Color(0xFFFECDD3),
    roseText: Color(0xFFBE123C),
    roseSolid: Color(0xFFE11D48),
  );

  static const AppThemeTokens dark = AppThemeTokens(
    isDark: true,
    outerBgStart: Color(0xFF020617),
    outerBgMid: Color(0xFF0F172A),
    outerBgEnd: Color(0xFF1E1B4B),
    frameBorder: Color(0xFF1E293B),
    frameShadow: Color(0xBF000000),
    scaffoldBg: Color(0xFF020617),
    surface: Color(0xFF0F172A),
    surfaceElevated: Color(0xFF1E293B),
    surfaceMuted: Color(0xFF0F172A),
    surfaceSubtle: Color(0xFF1E293B),
    border: Color(0xFF1E293B),
    borderStrong: Color(0xFF334155),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF4F46E5),
    accentHover: Color(0xFF6366F1),
    accentSoftBg: Color(0x661E1B4B),
    accentSoftBorder: Color(0x99312E81),
    accentSoftText: Color(0xFFA5B4FC),
    onAccent: Color(0xFFFFFFFF),
    emeraldBg: Color(0x80022C22),
    emeraldBorder: Color(0xFF065F46),
    emeraldText: Color(0xFF6EE7B7),
    emeraldSolid: Color(0xFF10B981),
    amberBg: Color(0x80451A03),
    amberBorder: Color(0xFF92400E),
    amberText: Color(0xFFFCD34D),
    roseBg: Color(0x804C0519),
    roseBorder: Color(0xFF9F1239),
    roseText: Color(0xFFFDA4AF),
    roseSolid: Color(0xFFE11D48),
  );

  @override
  AppThemeTokens copyWith({bool? isDark}) {
    return (isDark ?? this.isDark) ? dark : light;
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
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
        secondary: tokens.emeraldSolid,
        onSecondary: Colors.white,
        error: tokens.roseSolid,
        onError: Colors.white,
        surface: tokens.surface,
        onSurface: tokens.textPrimary,
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}

extension AppThemeBuildContext on BuildContext {
  AppThemeTokens get tokens =>
      Theme.of(this).extension<AppThemeTokens>() ?? AppThemeTokens.light;
}
