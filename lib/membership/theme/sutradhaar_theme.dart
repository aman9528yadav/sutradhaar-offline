import 'package:flutter/material.dart';

@immutable
class SutradhaarTokens {
  const SutradhaarTokens({
    required this.isDark,
    required this.bgPrimary,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.surfaceInput,
    required this.borderSubtle,
    required this.borderAccent,
    required this.saffron,
    required this.saffronDeep,
    required this.gold,
    required this.goldSoft,
    required this.emerald,
    required this.emeraldBg,
    required this.crimson,
    required this.crimsonBg,
    required this.amberWarn,
    required this.amberWarnBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.onAccent,
  });

  final bool isDark;
  final Color bgPrimary;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color surfaceInput;
  final Color borderSubtle;
  final Color borderAccent;
  final Color saffron;
  final Color saffronDeep;
  final Color gold;
  final Color goldSoft;
  final Color emerald;
  final Color emeraldBg;
  final Color crimson;
  final Color crimsonBg;
  final Color amberWarn;
  final Color amberWarnBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color onAccent;

  static const SutradhaarTokens light = SutradhaarTokens(
    isDark: false,
    bgPrimary: Color(0xFFF8FAFC),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF1F5F9),
    surfaceInput: Color(0xFFF8FAFC),
    borderSubtle: Color(0xFFE2E8F0),
    borderAccent: Color(0x80D97706),
    saffron: Color(0xFFEA580C),
    saffronDeep: Color(0xFFC2410C),
    gold: Color(0xFFB45309),
    goldSoft: Color(0x1AD97706),
    emerald: Color(0xFF047857),
    emeraldBg: Color(0x1A059669),
    crimson: Color(0xFFBE123C),
    crimsonBg: Color(0x1AE11D48),
    amberWarn: Color(0xFFB45309),
    amberWarnBg: Color(0x1AD97706),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF475569),
    onAccent: Color(0xFFFFFFFF),
  );

  static const SutradhaarTokens dark = SutradhaarTokens(
    isDark: true,
    bgPrimary: Color(0xFF0B0D17),
    surfaceCard: Color(0xFF131626),
    surfaceElevated: Color(0xFF1B2036),
    surfaceInput: Color(0xFF0F1220),
    borderSubtle: Color(0xFF262C47),
    borderAccent: Color(0x66F59E0B),
    saffron: Color(0xFFF97316),
    saffronDeep: Color(0xFFEA580C),
    gold: Color(0xFFF59E0B),
    goldSoft: Color(0x26F59E0B),
    emerald: Color(0xFF10B981),
    emeraldBg: Color(0x1F10B981),
    crimson: Color(0xFFF43F5E),
    crimsonBg: Color(0x1FF43F5E),
    amberWarn: Color(0xFFFBBF24),
    amberWarnBg: Color(0x1FFBBF24),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    onAccent: Color(0xFF0B0D17),
  );

  static SutradhaarTokens of({required bool isDark}) => isDark ? dark : light;

  LinearGradient get saffronGoldGradient => isDark
      ? const LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        )
      : const LinearGradient(
          colors: [Color(0xFFEA580C), Color(0xFFD97706)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );

  LinearGradient get heroCardGradient => isDark
      ? const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF31102F), Color(0xFF131626)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFFF7ED), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

  LinearGradient get founderCardGradient => isDark
      ? const LinearGradient(
          colors: [Color(0xFF451A03), Color(0xFF78350F), Color(0xFF1E1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [Color(0xFFFEF3C7), Color(0xFFFFEDD5), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
}

class SutradhaarTheme {
  static ThemeData buildDarkTheme() {
    const tokens = SutradhaarTokens.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: tokens.bgPrimary,
      colorScheme: ColorScheme.dark(
        primary: tokens.saffron,
        secondary: tokens.gold,
        surface: tokens.surfaceCard,
        error: tokens.crimson,
        onPrimary: tokens.onAccent,
        onSecondary: tokens.onAccent,
        onSurface: tokens.textPrimary,
      ),
      fontFamily: 'Roboto',
      dividerColor: tokens.borderSubtle,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: TextStyle(
          color: tokens.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.borderSubtle),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
