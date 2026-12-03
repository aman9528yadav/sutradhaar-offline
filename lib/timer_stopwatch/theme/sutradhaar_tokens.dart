import 'package:flutter/material.dart';

class SutradhaarTokens {
  final bool isDark;
  final Color pageBg;
  final Color cardBg;
  final Color cardBorder;
  final Color tileBg;
  final Color tileBorder;
  final Color switcherBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color ringTrack;
  final Color warning;
  final Color danger;

  const SutradhaarTokens({
    required this.isDark,
    required this.pageBg,
    required this.cardBg,
    required this.cardBorder,
    required this.tileBg,
    required this.tileBorder,
    required this.switcherBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.ringTrack,
    required this.warning,
    required this.danger,
  });

  static const Color emeraldPrimary = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color slate950 = Color(0xFF020617);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);

  factory SutradhaarTokens.fromBrightness(bool darkMode) {
    if (darkMode) {
      return const SutradhaarTokens(
        isDark: true,
        pageBg: slate950,
        cardBg: slate900,
        cardBorder: slate800,
        tileBg: Color(0xCC1E293B),
        tileBorder: slate700,
        switcherBg: slate900,
        textPrimary: slate100,
        textSecondary: slate400,
        accent: emeraldPrimary,
        accentHover: emeraldDark,
        onAccent: Colors.white,
        ringTrack: slate800,
        warning: Color(0xFFF59E0B),
        danger: Color(0xFFF43F5E),
      );
    }
    return const SutradhaarTokens(
      isDark: false,
      pageBg: slate50,
      cardBg: Colors.white,
      cardBorder: Color(0xCCE2E8F0),
      tileBg: slate50,
      tileBorder: slate200,
      switcherBg: Color(0xB3E2E8F0),
      textPrimary: slate900,
      textSecondary: slate500,
      accent: emeraldPrimary,
      accentHover: emeraldDark,
      onAccent: Colors.white,
      ringTrack: slate200,
      warning: Color(0xFFD97706),
      danger: Color(0xFFF43F5E),
    );
  }

  static Color parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      if (val != null) return Color(val);
    }
    return Colors.white;
  }
}
