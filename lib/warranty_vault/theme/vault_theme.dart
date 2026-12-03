import 'package:flutter/material.dart';

class VaultThemeTokens {
  const VaultThemeTokens({
    required this.isDark,
    required this.scaffoldBg,
    required this.outerBackdropStart,
    required this.outerBackdropEnd,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.surfaceInput,
    required this.border,
    required this.borderAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentDark,
    required this.accentSoftBg,
    required this.accentSoftText,
    required this.onAccent,
    required this.tealAccent,
    required this.tealSoftBg,
    required this.tealSoftText,
    required this.amberAccent,
    required this.amberSoftBg,
    required this.amberSoftText,
    required this.amberBorder,
    required this.roseAccent,
    required this.roseSoftBg,
    required this.roseSoftText,
    required this.roseBorder,
    required this.navBarBg,
    required this.navInactive,
    required this.heroGradient,
  });

  final bool isDark;
  final Color scaffoldBg;
  final Color outerBackdropStart;
  final Color outerBackdropEnd;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color surfaceInput;
  final Color border;
  final Color borderAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentDark;
  final Color accentSoftBg;
  final Color accentSoftText;
  final Color onAccent;
  final Color tealAccent;
  final Color tealSoftBg;
  final Color tealSoftText;
  final Color amberAccent;
  final Color amberSoftBg;
  final Color amberSoftText;
  final Color amberBorder;
  final Color roseAccent;
  final Color roseSoftBg;
  final Color roseSoftText;
  final Color roseBorder;
  final Color navBarBg;
  final Color navInactive;
  final LinearGradient heroGradient;

  static const VaultThemeTokens light = VaultThemeTokens(
    isDark: false,
    scaffoldBg: Color(0xFFF8FAF9),
    outerBackdropStart: Color(0xFFECFDF5),
    outerBackdropEnd: Color(0xFFCCFBF1),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF1F5F9),
    surfaceInput: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0),
    borderAccent: Color(0xFFA7F3D0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF059669),
    accentDark: Color(0xFF047857),
    accentSoftBg: Color(0xFFECFDF5),
    accentSoftText: Color(0xFF065F46),
    onAccent: Color(0xFFFFFFFF),
    tealAccent: Color(0xFF0D9488),
    tealSoftBg: Color(0x1F14B8A6),
    tealSoftText: Color(0xFF0F766E),
    amberAccent: Color(0xFFD97706),
    amberSoftBg: Color(0xFFFFFBEB),
    amberSoftText: Color(0xFFB45309),
    amberBorder: Color(0xFFFDE68A),
    roseAccent: Color(0xFFE11D48),
    roseSoftBg: Color(0xFFFFF1F2),
    roseSoftText: Color(0xFFBE123C),
    roseBorder: Color(0xFFFECDD3),
    navBarBg: Color(0xF2FFFFFF),
    navInactive: Color(0xFF64748B),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF047857),
        Color(0xFF059669),
        Color(0xFF0D9488),
      ],
    ),
  );

  static const VaultThemeTokens dark = VaultThemeTokens(
    isDark: true,
    scaffoldBg: Color(0xFF020617),
    outerBackdropStart: Color(0xFF020617),
    outerBackdropEnd: Color(0xFF022C22),
    surface: Color(0xFF0F172A),
    surfaceElevated: Color(0xFF1E293B),
    surfaceSubtle: Color(0xFF1E293B),
    surfaceInput: Color(0xFF020617),
    border: Color(0xFF1E293B),
    borderAccent: Color(0x4D34D399),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF10B981),
    accentDark: Color(0xFF059669),
    accentSoftBg: Color(0x2610B981),
    accentSoftText: Color(0xFF6EE7B7),
    onAccent: Color(0xFFFFFFFF),
    tealAccent: Color(0xFF2DD4BF),
    tealSoftBg: Color(0x2614B8A6),
    tealSoftText: Color(0xFF5EEAD4),
    amberAccent: Color(0xFFFBBF24),
    amberSoftBg: Color(0x26F59E0B),
    amberSoftText: Color(0xFFFCD34D),
    amberBorder: Color(0x4DFBBF24),
    roseAccent: Color(0xFFFB7185),
    roseSoftBg: Color(0x26F43F5E),
    roseSoftText: Color(0xFFFDA4AF),
    roseBorder: Color(0x4DFB7185),
    navBarBg: Color(0xF20F172A),
    navInactive: Color(0xFF94A3B8),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF0F172A),
        Color(0xFF022C22),
        Color(0xFF042F2E),
      ],
    ),
  );

  ThemeData toMaterialTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: accent,
        onPrimary: onAccent,
        secondary: tealAccent,
        onSecondary: onAccent,
        error: roseAccent,
        onError: onAccent,
        surface: surface,
        onSurface: textPrimary,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        headerBackgroundColor: accentDark,
        headerForegroundColor: onAccent,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
