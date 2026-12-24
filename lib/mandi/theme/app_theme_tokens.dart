import 'package:flutter/material.dart';

enum AppThemeMode { light, darkEmerald }

@immutable
class AppThemeTokens {
  final AppThemeMode mode;
  final Color outerBg;
  final Color shellBg;
  final Color headerBg;
  final Color headerText;
  final Color headerSubText;
  final Color cardBg;
  final Color cardBorder;
  final Color softSurface;
  final Color softBorder;
  final Color inputBg;
  final Color inputBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentPrice;
  final Color accentPillBg;
  final Color accentPillBorder;
  final Color accentPillText;
  final Color activeChipBg;
  final Color activeChipText;
  final Color activeChipBorder;
  final Color navBg;
  final Color navBorder;
  final Color navActiveBg;
  final Color navActiveText;
  final Color navInactiveText;

  // Semantic accents used across badges, alerts, and highlights
  final Color amberBadgeBg;
  final Color amberBadgeText;
  final Color amberBorder;
  final Color indigoChipBg;
  final Color indigoChipText;
  final Color indigoChipBorder;
  final Color roseText;
  final Color roseSurfaceBg;
  final Color roseSurfaceBorder;
  final Color advisoryBg;
  final Color advisoryBorder;
  final Color advisoryText;

  const AppThemeTokens({
    required this.mode,
    required this.outerBg,
    required this.shellBg,
    required this.headerBg,
    required this.headerText,
    required this.headerSubText,
    required this.cardBg,
    required this.cardBorder,
    required this.softSurface,
    required this.softBorder,
    required this.inputBg,
    required this.inputBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentPrice,
    required this.accentPillBg,
    required this.accentPillBorder,
    required this.accentPillText,
    required this.activeChipBg,
    required this.activeChipText,
    required this.activeChipBorder,
    required this.navBg,
    required this.navBorder,
    required this.navActiveBg,
    required this.navActiveText,
    required this.navInactiveText,
    required this.amberBadgeBg,
    required this.amberBadgeText,
    required this.amberBorder,
    required this.indigoChipBg,
    required this.indigoChipText,
    required this.indigoChipBorder,
    required this.roseText,
    required this.roseSurfaceBg,
    required this.roseSurfaceBorder,
    required this.advisoryBg,
    required this.advisoryBorder,
    required this.advisoryText,
  });

  bool get isDarkEmerald => mode == AppThemeMode.darkEmerald;

  static const AppThemeTokens light = AppThemeTokens(
    mode: AppThemeMode.light,
    outerBg: Color(0xFFE2E8F0),
    shellBg: Color(0xFFF8FAFC),
    headerBg: Color(0xFF064E3B),
    headerText: Color(0xFFFFFFFF),
    headerSubText: Color(0xFFD1FAE5),
    cardBg: Color(0xFFFFFFFF),
    cardBorder: Color(0xE6E2E8F0),
    softSurface: Color(0xFFF8FAFC),
    softBorder: Color(0xCCE2E8F0),
    inputBg: Color(0xFFF8FAFC),
    inputBorder: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    accentPrice: Color(0xFF047857),
    accentPillBg: Color(0xFFECFDF5),
    accentPillBorder: Color(0xFFA7F3D0),
    accentPillText: Color(0xFF065F46),
    activeChipBg: Color(0xFF065F46),
    activeChipText: Color(0xFFFFFFFF),
    activeChipBorder: Color(0xFF065F46),
    navBg: Color(0xFFFFFFFF),
    navBorder: Color(0xFFE2E8F0),
    navActiveBg: Color(0xFFECFDF5),
    navActiveText: Color(0xFF064E3B),
    navInactiveText: Color(0xFF64748B),
    amberBadgeBg: Color(0xFFFCD34D),
    amberBadgeText: Color(0xFF022C22),
    amberBorder: Color(0xFFFDE68A),
    indigoChipBg: Color(0xFFEEF2FF),
    indigoChipText: Color(0xFF3730A3),
    indigoChipBorder: Color(0xCCC7D2FE),
    roseText: Color(0xFFE11D48),
    roseSurfaceBg: Color(0xB3FFF1F2),
    roseSurfaceBorder: Color(0xFFFFE4E6),
    advisoryBg: Color(0xE6F0FDFA),
    advisoryBorder: Color(0xE699F6E4),
    advisoryText: Color(0xFF042F2E),
  );

  static const AppThemeTokens darkEmerald = AppThemeTokens(
    mode: AppThemeMode.darkEmerald,
    outerBg: Color(0xFF03140E),
    shellBg: Color(0xFF06281E),
    headerBg: Color(0xFF073125),
    headerText: Color(0xFFECFDF5),
    headerSubText: Color(0xCCA7F3D0),
    cardBg: Color(0xFF0D4233),
    cardBorder: Color(0xFF165B47),
    softSurface: Color(0xFF083428),
    softBorder: Color(0xFF165B47),
    inputBg: Color(0xFF06281E),
    inputBorder: Color(0xFF1E6F57),
    textPrimary: Color(0xFFECFDF5),
    textSecondary: Color(0xE6D1FAE5),
    textMuted: Color(0xB3A7F3D0),
    accentPrice: Color(0xFF34D399),
    accentPillBg: Color(0xFF083428),
    accentPillBorder: Color(0xFF1E6F57),
    accentPillText: Color(0xFF34D399),
    activeChipBg: Color(0xFF10B981),
    activeChipText: Color(0xFF041F17),
    activeChipBorder: Color(0xFF34D399),
    navBg: Color(0xFF073125),
    navBorder: Color(0xFF165B47),
    navActiveBg: Color(0xFF125240),
    navActiveText: Color(0xFF34D399),
    navInactiveText: Color(0xB3A7F3D0),
    amberBadgeBg: Color(0xFFFCD34D),
    amberBadgeText: Color(0xFF022C22),
    amberBorder: Color(0x80FBBF24),
    indigoChipBg: Color(0xFF125240),
    indigoChipText: Color(0xFFA7F3D0),
    indigoChipBorder: Color(0xFF1E6F57),
    roseText: Color(0xFFFB7185),
    roseSurfaceBg: Color(0xFF2B1219),
    roseSurfaceBorder: Color(0x66F43F5E),
    advisoryBg: Color(0xFF0D4233),
    advisoryBorder: Color(0xFF165B47),
    advisoryText: Color(0xFFD1FAE5),
  );

  static AppThemeTokens of(AppThemeMode mode) =>
      mode == AppThemeMode.darkEmerald ? darkEmerald : light;
}
