import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notifications/app_notification_hub.dart';

// ============================================================================
// 1. UTF-8 Symbol Constants & Exact Tailwind Color Tokens
// ============================================================================
class AppSymbols {
  static const String bullet = '\u2022'; // •
  static const String midDot = '\u00B7'; // ·
  static const String enDash = '\u2013'; // –
  static const String emDash = '\u2014'; // —
  static const String degree = '\u00B0'; // °
  static const String om = '\u0950'; // ॐ
  static const String ellipsis = '\u2026'; // …
  static const String check = '\u2713'; // ✓
}

class AppColors {
  // Neutrals & Base Accents
  static const Color white = Color(0xFFFFFFFF);
  static const Color modalBackdrop = Color(0xFF0F172A);

  // Emerald
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald300 = Color(0xFF6EE7B7);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);
  static const Color emerald900 = Color(0xFF064E3B);
  static const Color emerald950 = Color(0xFF022C22);

  // Stone
  static const Color stone100 = Color(0xFFF5F5F4);
  static const Color stone600 = Color(0xFF57534E);
  static const Color stone800 = Color(0xFF292524);
  static const Color stone900 = Color(0xFF1C1917);
  static const Color stone950 = Color(0xFF0C0A09);

  // Slate
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate950 = Color(0xFF020617);

  // Blue (Royal Blue)
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue200 = Color(0xFFBFDBFE);
  static const Color blue300 = Color(0xFF93C5FD);
  static const Color blue400 = Color(0xFF60A5FA);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue800 = Color(0xFF1E40AF);
  static const Color blue900 = Color(0xFF1E3A8A);

  // Rose
  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose100 = Color(0xFFFFE4E6);
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose300 = Color(0xFFFDA4AF);
  static const Color rose400 = Color(0xFFFB7185);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose700 = Color(0xFFBE123C);
  static const Color rose800 = Color(0xFF9F1239);
  static const Color rose900 = Color(0xFF881337);
  static const Color rose950 = Color(0xFF4C0519);

  // Zinc
  static const Color zinc100 = Color(0xFFF4F4F5);
  static const Color zinc800 = Color(0xFF27272A);
  static const Color zinc900 = Color(0xFF18181B);
  static const Color zinc950 = Color(0xFF09090B);

  // Amber
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber600 = Color(0xFFD97706);
  static const Color amber700 = Color(0xFFB45309);
  static const Color amber800 = Color(0xFF92400E);
  static const Color amber900 = Color(0xFF78350F);
  static const Color amber950 = Color(0xFF451A03);

  // Neutral
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral800 = Color(0xFF262626);
  static const Color neutral900 = Color(0xFF171717);
  static const Color neutral950 = Color(0xFF0A0A0A);

  // Indigo, Violet, Cyan, Red
  static const Color indigo50 = Color(0xFFEEF2FF);
  static const Color indigo200 = Color(0xFFC7D2FE);
  static const Color indigo300 = Color(0xFFA5B4FC);
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo700 = Color(0xFF4338CA);

  static const Color violet50 = Color(0xFFF5F3FF);
  static const Color violet200 = Color(0xFFDDD6FE);
  static const Color violet300 = Color(0xFFC4B5FD);
  static const Color violet500 = Color(0xFF8B5CF6);
  static const Color violet700 = Color(0xFF6D28D9);

  static const Color cyan500 = Color(0xFF06B6D4);
  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red800 = Color(0xFF991B1B);
}

class HardSheetPalette {
  final Color panelBg;
  final Color panelBorder;
  final Color panelText;
  final Color cardBg;
  final Color cardBorder;
  final Color fieldBg;
  final Color fieldBorder;
  final Color fieldText;
  final Color mutedText;
  final Color accentText;
  final Color ctaBg;
  final Color ctaText;

  const HardSheetPalette({
    required this.panelBg,
    required this.panelBorder,
    required this.panelText,
    required this.cardBg,
    required this.cardBorder,
    required this.fieldBg,
    required this.fieldBorder,
    required this.fieldText,
    required this.mutedText,
    required this.accentText,
    required this.ctaBg,
    required this.ctaText,
  });
}

class AppThemeConfig {
  final String id;
  final String lightKey;
  final String darkKey;
  final String label;
  final Color swatch;
  final Color accentDark;
  final Color accentLight;
  final Color softBg;
  final Color softBorder;
  final Color activePillBg;
  final Color activePillBorder;
  final Color activePillText;
  final Color selectedDateBg;
  final Color selectedDateText;
  final Color todayDarkBg;
  final Color todayDarkText;
  final Color todayDarkBorder;
  final Color todayLightBg;
  final Color todayLightText;
  final Color todayLightBorder;
  final Color dot;
  final Color ctaBg;
  final Color ctaText;
  final Color ringColor;
  final Color shellDarkBg;
  final Color shellDarkText;
  final Color frameDarkBg;
  final Color frameDarkBorder;
  final Color cardDarkBg;
  final Color cardDarkBorder;
  final Color shellLightBg;
  final Color shellLightText;
  final Color frameLightBg;
  final Color frameLightBorder;
  final Color cardLightBg;
  final Color cardLightBorder;
  final HardSheetPalette sheetLight;
  final HardSheetPalette sheetDark;

  const AppThemeConfig({
    required this.id,
    required this.lightKey,
    required this.darkKey,
    required this.label,
    required this.swatch,
    required this.accentDark,
    required this.accentLight,
    required this.softBg,
    required this.softBorder,
    required this.activePillBg,
    required this.activePillBorder,
    required this.activePillText,
    required this.selectedDateBg,
    required this.selectedDateText,
    required this.todayDarkBg,
    required this.todayDarkText,
    required this.todayDarkBorder,
    required this.todayLightBg,
    required this.todayLightText,
    required this.todayLightBorder,
    required this.dot,
    required this.ctaBg,
    required this.ctaText,
    required this.ringColor,
    required this.shellDarkBg,
    required this.shellDarkText,
    required this.frameDarkBg,
    required this.frameDarkBorder,
    required this.cardDarkBg,
    required this.cardDarkBorder,
    required this.shellLightBg,
    required this.shellLightText,
    required this.frameLightBg,
    required this.frameLightBorder,
    required this.cardLightBg,
    required this.cardLightBorder,
    required this.sheetLight,
    required this.sheetDark,
  });

  HardSheetPalette sheet(bool darkMode) => darkMode ? sheetDark : sheetLight;
}

final Map<String, AppThemeConfig> kAppThemes = {
  'emerald': AppThemeConfig(
    id: 'emerald',
    lightKey: 'emerald-light',
    darkKey: 'emerald-dark',
    label: 'Emerald',
    swatch: AppColors.emerald600,
    accentDark: AppColors.emerald400,
    accentLight: AppColors.emerald700,
    softBg: AppColors.emerald500.withValues(alpha: 0.15),
    softBorder: AppColors.emerald500.withValues(alpha: 0.35),
    activePillBg: AppColors.emerald600,
    activePillBorder: AppColors.emerald600,
    activePillText: AppColors.white,
    selectedDateBg: AppColors.emerald600,
    selectedDateText: AppColors.white,
    todayDarkBg: AppColors.emerald500.withValues(alpha: 0.15),
    todayDarkText: AppColors.emerald300,
    todayDarkBorder: AppColors.emerald500.withValues(alpha: 0.30),
    todayLightBg: AppColors.emerald50,
    todayLightText: AppColors.emerald800,
    todayLightBorder: AppColors.emerald200,
    dot: AppColors.emerald400,
    ctaBg: AppColors.emerald600,
    ctaText: AppColors.white,
    ringColor: AppColors.emerald500,
    shellDarkBg: AppColors.stone950,
    shellDarkText: AppColors.stone100,
    frameDarkBg: AppColors.stone900,
    frameDarkBorder: AppColors.stone800,
    cardDarkBg: AppColors.emerald950.withValues(alpha: 0.35),
    cardDarkBorder: AppColors.emerald900.withValues(alpha: 0.50),
    shellLightBg: AppColors.emerald50.withValues(alpha: 0.60),
    shellLightText: AppColors.stone900,
    frameLightBg: AppColors.emerald50.withValues(alpha: 0.40),
    frameLightBorder: AppColors.emerald200.withValues(alpha: 0.80),
    cardLightBg: AppColors.emerald50.withValues(alpha: 0.75),
    cardLightBorder: AppColors.emerald200.withValues(alpha: 0.70),
    sheetLight: const HardSheetPalette(
      panelBg: Color(0xFFECFDF5),
      panelBorder: Color(0xFFA7F3D0),
      panelText: Color(0xFF064E3B),
      cardBg: Color(0xFFD1FAE5),
      cardBorder: Color(0xFF6EE7B7),
      fieldBg: Color(0xFFFFFFFF),
      fieldBorder: Color(0xFF34D399),
      fieldText: Color(0xFF064E3B),
      mutedText: Color(0xFF047857),
      accentText: Color(0xFF047857),
      ctaBg: Color(0xFF059669),
      ctaText: Color(0xFFFFFFFF),
    ),
    sheetDark: const HardSheetPalette(
      panelBg: Color(0xFF062E22),
      panelBorder: Color(0xFF134E4A),
      panelText: Color(0xFFECFDF5),
      cardBg: Color(0xFF0B3F30),
      cardBorder: Color(0xFF115E59),
      fieldBg: Color(0xFF042118),
      fieldBorder: Color(0xFF0D9488),
      fieldText: Color(0xFFECFDF5),
      mutedText: Color(0xFFA7F3D0),
      accentText: Color(0xFF34D399),
      ctaBg: Color(0xFF10B981),
      ctaText: Color(0xFF042118),
    ),
  ),
  'royalBlue': AppThemeConfig(
    id: 'royalBlue',
    lightKey: 'royal-blue-light',
    darkKey: 'royal-blue-dark',
    label: 'Royal Blue',
    swatch: AppColors.blue600,
    accentDark: AppColors.blue400,
    accentLight: AppColors.blue700,
    softBg: AppColors.blue500.withValues(alpha: 0.15),
    softBorder: AppColors.blue500.withValues(alpha: 0.35),
    activePillBg: AppColors.blue600,
    activePillBorder: AppColors.blue600,
    activePillText: AppColors.white,
    selectedDateBg: AppColors.blue600,
    selectedDateText: AppColors.white,
    todayDarkBg: AppColors.blue500.withValues(alpha: 0.15),
    todayDarkText: AppColors.blue300,
    todayDarkBorder: AppColors.blue500.withValues(alpha: 0.30),
    todayLightBg: AppColors.blue50,
    todayLightText: AppColors.blue800,
    todayLightBorder: AppColors.blue200,
    dot: AppColors.blue400,
    ctaBg: AppColors.blue600,
    ctaText: AppColors.white,
    ringColor: AppColors.blue500,
    shellDarkBg: AppColors.slate950,
    shellDarkText: AppColors.slate100,
    frameDarkBg: AppColors.slate900,
    frameDarkBorder: AppColors.slate800,
    cardDarkBg: AppColors.slate800.withValues(alpha: 0.70),
    cardDarkBorder: AppColors.slate700.withValues(alpha: 0.70),
    shellLightBg: AppColors.blue50.withValues(alpha: 0.60),
    shellLightText: AppColors.slate900,
    frameLightBg: AppColors.blue50.withValues(alpha: 0.40),
    frameLightBorder: AppColors.blue200.withValues(alpha: 0.80),
    cardLightBg: AppColors.blue50.withValues(alpha: 0.75),
    cardLightBorder: AppColors.blue200.withValues(alpha: 0.70),
    sheetLight: const HardSheetPalette(
      panelBg: Color(0xFFEFF6FF),
      panelBorder: Color(0xFFBFDBFE),
      panelText: Color(0xFF1E3A8A),
      cardBg: Color(0xFFDBEAFE),
      cardBorder: Color(0xFF93C5FD),
      fieldBg: Color(0xFFFFFFFF),
      fieldBorder: Color(0xFF60A5FA),
      fieldText: Color(0xFF1E3A8A),
      mutedText: Color(0xFF1D4ED8),
      accentText: Color(0xFF1D4ED8),
      ctaBg: Color(0xFF2563EB),
      ctaText: Color(0xFFFFFFFF),
    ),
    sheetDark: const HardSheetPalette(
      panelBg: Color(0xFF0F1E3D),
      panelBorder: Color(0xFF1E3A8A),
      panelText: Color(0xFFEFF6FF),
      cardBg: Color(0xFF172B54),
      cardBorder: Color(0xFF1D4ED8),
      fieldBg: Color(0xFF091329),
      fieldBorder: Color(0xFF3B82F6),
      fieldText: Color(0xFFEFF6FF),
      mutedText: Color(0xFFBFDBFE),
      accentText: Color(0xFF60A5FA),
      ctaBg: Color(0xFF3B82F6),
      ctaText: Color(0xFF091329),
    ),
  ),
  'rose': AppThemeConfig(
    id: 'rose',
    lightKey: 'rose-light',
    darkKey: 'rose-dark',
    label: 'Rose',
    swatch: AppColors.rose600,
    accentDark: AppColors.rose400,
    accentLight: AppColors.rose700,
    softBg: AppColors.rose500.withValues(alpha: 0.15),
    softBorder: AppColors.rose500.withValues(alpha: 0.35),
    activePillBg: AppColors.rose600,
    activePillBorder: AppColors.rose600,
    activePillText: AppColors.white,
    selectedDateBg: AppColors.rose600,
    selectedDateText: AppColors.white,
    todayDarkBg: AppColors.rose500.withValues(alpha: 0.15),
    todayDarkText: AppColors.rose300,
    todayDarkBorder: AppColors.rose500.withValues(alpha: 0.30),
    todayLightBg: AppColors.rose50,
    todayLightText: AppColors.rose800,
    todayLightBorder: AppColors.rose200,
    dot: AppColors.rose400,
    ctaBg: AppColors.rose600,
    ctaText: AppColors.white,
    ringColor: AppColors.rose500,
    shellDarkBg: AppColors.zinc950,
    shellDarkText: AppColors.zinc100,
    frameDarkBg: AppColors.zinc900,
    frameDarkBorder: AppColors.zinc800,
    cardDarkBg: AppColors.rose950.withValues(alpha: 0.30),
    cardDarkBorder: AppColors.rose900.withValues(alpha: 0.45),
    shellLightBg: AppColors.rose50.withValues(alpha: 0.60),
    shellLightText: AppColors.zinc900,
    frameLightBg: AppColors.rose50.withValues(alpha: 0.40),
    frameLightBorder: AppColors.rose200.withValues(alpha: 0.80),
    cardLightBg: AppColors.rose50.withValues(alpha: 0.75),
    cardLightBorder: AppColors.rose200.withValues(alpha: 0.70),
    sheetLight: const HardSheetPalette(
      panelBg: Color(0xFFFFF1F2),
      panelBorder: Color(0xFFFECDD3),
      panelText: Color(0xFF881337),
      cardBg: Color(0xFFFFE4E6),
      cardBorder: Color(0xFFFDA4AF),
      fieldBg: Color(0xFFFFFFFF),
      fieldBorder: Color(0xFFFB7185),
      fieldText: Color(0xFF881337),
      mutedText: Color(0xFFBE123C),
      accentText: Color(0xFFBE123C),
      ctaBg: Color(0xFFE11D48),
      ctaText: Color(0xFFFFFFFF),
    ),
    sheetDark: const HardSheetPalette(
      panelBg: Color(0xFF2E0D18),
      panelBorder: Color(0xFF881337),
      panelText: Color(0xFFFFF1F2),
      cardBg: Color(0xFF421323),
      cardBorder: Color(0xFF9F1239),
      fieldBg: Color(0xFF1C070E),
      fieldBorder: Color(0xFFF43F5E),
      fieldText: Color(0xFFFFF1F2),
      mutedText: Color(0xFFFECDD3),
      accentText: Color(0xFFFB7185),
      ctaBg: Color(0xFFF43F5E),
      ctaText: Color(0xFF1C070E),
    ),
  ),
  'amber': AppThemeConfig(
    id: 'amber',
    lightKey: 'amber-light',
    darkKey: 'amber-dark',
    label: 'Amber',
    swatch: AppColors.amber500,
    accentDark: AppColors.amber400,
    accentLight: AppColors.amber800,
    softBg: AppColors.amber500.withValues(alpha: 0.15),
    softBorder: AppColors.amber500.withValues(alpha: 0.35),
    activePillBg: AppColors.amber500,
    activePillBorder: AppColors.amber500,
    activePillText: AppColors.slate950,
    selectedDateBg: AppColors.amber500,
    selectedDateText: AppColors.slate950,
    todayDarkBg: AppColors.amber500.withValues(alpha: 0.15),
    todayDarkText: AppColors.amber300,
    todayDarkBorder: AppColors.amber500.withValues(alpha: 0.30),
    todayLightBg: AppColors.amber50,
    todayLightText: AppColors.amber800,
    todayLightBorder: AppColors.amber200,
    dot: AppColors.amber400,
    ctaBg: AppColors.amber500,
    ctaText: AppColors.slate950,
    ringColor: AppColors.amber500,
    shellDarkBg: AppColors.neutral950,
    shellDarkText: AppColors.neutral100,
    frameDarkBg: AppColors.neutral900,
    frameDarkBorder: AppColors.neutral800,
    cardDarkBg: AppColors.amber950.withValues(alpha: 0.30),
    cardDarkBorder: AppColors.amber900.withValues(alpha: 0.45),
    shellLightBg: AppColors.amber50.withValues(alpha: 0.65),
    shellLightText: AppColors.neutral900,
    frameLightBg: AppColors.amber50.withValues(alpha: 0.45),
    frameLightBorder: AppColors.amber200.withValues(alpha: 0.80),
    cardLightBg: AppColors.amber50.withValues(alpha: 0.80),
    cardLightBorder: AppColors.amber200.withValues(alpha: 0.75),
    sheetLight: const HardSheetPalette(
      panelBg: Color(0xFFFFFBEB),
      panelBorder: Color(0xFFFDE68A),
      panelText: Color(0xFF78350F),
      cardBg: Color(0xFFFEF3C7),
      cardBorder: Color(0xFFFCD34D),
      fieldBg: Color(0xFFFFFFFF),
      fieldBorder: Color(0xFFFBBF24),
      fieldText: Color(0xFF78350F),
      mutedText: Color(0xFFB45309),
      accentText: Color(0xFFB45309),
      ctaBg: Color(0xFFD97706),
      ctaText: Color(0xFFFFFFFF),
    ),
    sheetDark: const HardSheetPalette(
      panelBg: Color(0xFF2B1A06),
      panelBorder: Color(0xFF78350F),
      panelText: Color(0xFFFFFBEB),
      cardBg: Color(0xFF3D2509),
      cardBorder: Color(0xFF92400E),
      fieldBg: Color(0xFF1A0F03),
      fieldBorder: Color(0xFFF59E0B),
      fieldText: Color(0xFFFFFBEB),
      mutedText: Color(0xFFFDE68A),
      accentText: Color(0xFFFBBF24),
      ctaBg: Color(0xFFF59E0B),
      ctaText: Color(0xFF1A0F03),
    ),
  ),
  'slate': AppThemeConfig(
    id: 'slate',
    lightKey: 'slate-light',
    darkKey: 'slate-dark',
    label: 'Slate',
    swatch: AppColors.slate600,
    accentDark: AppColors.slate300,
    accentLight: AppColors.slate700,
    softBg: AppColors.slate500.withValues(alpha: 0.20),
    softBorder: AppColors.slate400.withValues(alpha: 0.40),
    activePillBg: AppColors.slate600,
    activePillBorder: AppColors.slate600,
    activePillText: AppColors.white,
    selectedDateBg: AppColors.slate600,
    selectedDateText: AppColors.white,
    todayDarkBg: AppColors.slate700.withValues(alpha: 0.50),
    todayDarkText: AppColors.slate200,
    todayDarkBorder: AppColors.slate500.withValues(alpha: 0.40),
    todayLightBg: AppColors.slate200.withValues(alpha: 0.80),
    todayLightText: AppColors.slate800,
    todayLightBorder: AppColors.slate300,
    dot: AppColors.slate300,
    ctaBg: AppColors.slate700,
    ctaText: AppColors.white,
    ringColor: AppColors.slate400,
    shellDarkBg: AppColors.slate950,
    shellDarkText: AppColors.slate100,
    frameDarkBg: AppColors.slate900,
    frameDarkBorder: AppColors.slate800,
    cardDarkBg: AppColors.slate800.withValues(alpha: 0.75),
    cardDarkBorder: AppColors.slate700,
    shellLightBg: AppColors.slate100.withValues(alpha: 0.80),
    shellLightText: AppColors.slate900,
    frameLightBg: AppColors.slate100.withValues(alpha: 0.60),
    frameLightBorder: AppColors.slate200,
    cardLightBg: AppColors.slate100.withValues(alpha: 0.90),
    cardLightBorder: AppColors.slate200,
    sheetLight: const HardSheetPalette(
      panelBg: Color(0xFFF8FAFC),
      panelBorder: Color(0xFFCBD5E1),
      panelText: Color(0xFF0F172A),
      cardBg: Color(0xFFE2E8F0),
      cardBorder: Color(0xFF94A3B8),
      fieldBg: Color(0xFFFFFFFF),
      fieldBorder: Color(0xFF64748B),
      fieldText: Color(0xFF0F172A),
      mutedText: Color(0xFF334155),
      accentText: Color(0xFF334155),
      ctaBg: Color(0xFF334155),
      ctaText: Color(0xFFFFFFFF),
    ),
    sheetDark: const HardSheetPalette(
      panelBg: Color(0xFF111827),
      panelBorder: Color(0xFF334155),
      panelText: Color(0xFFF8FAFC),
      cardBg: Color(0xFF1E293B),
      cardBorder: Color(0xFF475569),
      fieldBg: Color(0xFF090D16),
      fieldBorder: Color(0xFF64748B),
      fieldText: Color(0xFFF8FAFC),
      mutedText: Color(0xFFCBD5E1),
      accentText: Color(0xFF94A3B8),
      ctaBg: Color(0xFF64748B),
      ctaText: Color(0xFFFFFFFF),
    ),
  ),
};

AppThemeConfig getAppTheme(String themeId) =>
    kAppThemes[themeId] ?? kAppThemes['emerald']!;

// ============================================================================
// 2. Safe Date & Time Helpers
// ============================================================================
String toDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime parseDateKey(String? dateKey) {
  if (dateKey == null || dateKey.isEmpty) {
    return DateTime(2026, 12, 1, 12, 0, 0);
  }
  final parts = dateKey.split('-');
  if (parts.length != 3) {
    return DateTime(2026, 12, 1, 12, 0, 0);
  }
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) {
    return DateTime(2026, 12, 1, 12, 0, 0);
  }
  final clampedYear = y.clamp(2020, 2050);
  return DateTime(clampedYear, m, d, 12, 0, 0);
}

DateTime addDaysSafe(DateTime date, int days) {
  final base = DateTime(date.year, date.month, date.day, 12, 0, 0);
  return base.add(Duration(days: days));
}

String formatTime12h(String? hhmm) {
  if (hhmm == null || !hhmm.contains(':')) return '9:00 AM';
  final parts = hhmm.split(':');
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return hhmm;
  final suffix = h >= 12 ? 'PM' : 'AM';
  final hour12 = h % 12 == 0 ? 12 : h % 12;
  return '$hour12:${m.toString().padLeft(2, '0')} $suffix';
}

int timeToMinutes(String? hhmm) {
  if (hhmm == null || !hhmm.contains(':')) return 540;
  final parts = hhmm.split(':');
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return 540;
  return h * 60 + m;
}

int jsWeekday(DateTime d) => d.weekday % 7; // Sunday = 0 .. Saturday = 6

String getOrdinalSuffix(int dayNum) {
  final mod100 = dayNum % 100;
  if (mod100 >= 11 && mod100 <= 13) return 'th';
  switch (dayNum % 10) {
    case 1:
      return 'st';
    case 2:
      return 'nd';
    case 3:
      return 'rd';
    default:
      return 'th';
  }
}

// ============================================================================
// 3. Panchang Calculator & 2020–2050 Indian Festivals Data Models
// ============================================================================
class CityOption {
  final String id;
  final String label;
  final String hi;
  final int offsetMins;

  const CityOption({
    required this.id,
    required this.label,
    required this.hi,
    required this.offsetMins,
  });
}

const List<CityOption> kCities = [
  CityOption(id: 'delhi', label: 'Delhi', hi: 'दिल्ली', offsetMins: 0),
  CityOption(id: 'mumbai', label: 'Mumbai', hi: 'मुंबई', offsetMins: 22),
  CityOption(id: 'lucknow', label: 'Lucknow', hi: 'लखनऊ', offsetMins: -15),
  CityOption(id: 'bengaluru', label: 'Bengaluru', hi: 'बेंगलुरु', offsetMins: 14),
  CityOption(id: 'chennai', label: 'Chennai', hi: 'चेन्नई', offsetMins: 5),
  CityOption(id: 'kolkata', label: 'Kolkata', hi: 'कोलकाता', offsetMins: -35),
  CityOption(
    id: 'custom',
    label: 'Custom Coordinates',
    hi: 'कस्टम निर्देशांक',
    offsetMins: 0,
  ),
];

const List<String> kTithis30 = [
  'शुक्ल प्रतिपदा', 'शुक्ल द्वितीया', 'शुक्ल तृतीया', 'शुक्ल चतुर्थी', 'शुक्ल पंचमी',
  'शुक्ल षष्ठी', 'शुक्ल सप्तमी', 'शुक्ल अष्टमी', 'शुक्ल नवमी', 'शुक्ल दशमी',
  'शुक्ल एकादशी', 'शुक्ल द्वादशी', 'शुक्ल त्रयोदशी', 'शुक्ल चतुर्दशी', 'पूर्णिमा',
  'कृष्ण प्रतिपदा', 'कृष्ण द्वितीया', 'कृष्ण तृतीया', 'कृष्ण चतुर्थी', 'कृष्ण पंचमी',
  'कृष्ण षष्ठी', 'कृष्ण सप्तमी', 'कृष्ण अष्टमी', 'कृष्ण नवमी', 'कृष्ण दशमी',
  'कृष्ण एकादशी', 'कृष्ण द्वादशी', 'कृष्ण त्रयोदशी', 'कृष्ण चतुर्दशी', 'अमावस्या',
];

const List<String> kNakshatras27 = [
  'अश्विनी', 'भरणी', 'कृत्तिका', 'रोहिणी', 'मृगशिरा', 'आर्द्रा', 'पुनर्वसु',
  'पुष्य', 'आश्लेषा', 'मघा', 'पूर्वा फाल्गुनी', 'उत्तरा फाल्गुनी', 'हस्त', 'चित्रा',
  'स्वाति', 'विशाखा', 'अनुराधा', 'ज्येष्ठा', 'मूल', 'पूर्वाषाढ़ा', 'उत्तराषाढ़ा',
  'श्रवण', 'धनिष्ठा', 'शतभिषा', 'पूर्वाभाद्रपद', 'उत्तराभाद्रपद', 'रेवती',
];

const List<String> kYogas27 = [
  'विष्कुंभ', 'प्रीति', 'आयुष्मान्', 'सौभाग्य', 'शोभन', 'अतिगंड', 'सुकर्मा',
  'धृति', 'शूल', 'गंड', 'वृद्धि', 'ध्रुव', 'व्याघात', 'हर्षण', 'वज्र',
  'सिद्धि', 'व्यतीपात', 'वरीयान', 'परिघ', 'शिव', 'सिद्ध', 'साध्य', 'शुभ',
  'शुक्ल', 'ब्रह्म', 'इंद्र', 'वैधृति',
];

const List<String> kKaranas11 = [
  'बव', 'बालव', 'कौलव', 'तैतिल', 'गर', 'वणिज', 'विष्टि (भद्रा)',
  'शकुनि', 'चतुष्पद', 'नाग', 'किंस्तुघ्न',
];

const List<String> kLunarMonths12 = [
  'चैत्र', 'वैशाख', 'ज्येष्ठ', 'आषाढ़', 'श्रावण', 'भाद्रपद',
  'आश्विन', 'कार्तिक', 'मार्गशीर्ष', 'पौष', 'माघ', 'फाल्गुन',
];

const Map<int, int> kRahuKaalSlot = {0: 8, 1: 2, 2: 7, 3: 5, 4: 6, 5: 4, 6: 3};
const Map<int, int> kGulikaKaalSlot = {0: 7, 1: 6, 2: 5, 3: 4, 4: 3, 5: 2, 6: 1};
const Map<int, int> kYamagandaSlot = {0: 5, 1: 4, 2: 3, 3: 2, 4: 1, 5: 7, 6: 6};

class ChoghadiyaDef {
  final String hi;
  final String en;
  final String tone;
  const ChoghadiyaDef(this.hi, this.en, this.tone);
}

const List<ChoghadiyaDef> kChoghadiyaCycle = [
  ChoghadiyaDef('उद्वेग', 'Udveg', 'ashubh'),
  ChoghadiyaDef('चर', 'Char', 'shubh'),
  ChoghadiyaDef('लाभ', 'Labh', 'shubh'),
  ChoghadiyaDef('अमृत', 'Amrit', 'shubh'),
  ChoghadiyaDef('काल', 'Kaal', 'ashubh'),
  ChoghadiyaDef('शुभ', 'Shubh', 'shubh'),
  ChoghadiyaDef('रोग', 'Rog', 'ashubh'),
];

class ChoghadiyaSlot {
  final String hiName;
  final String enName;
  final String tone;
  final String window;

  const ChoghadiyaSlot({
    required this.hiName,
    required this.enName,
    required this.tone,
    required this.window,
  });
}

class PanchangData {
  final String cityLabel;
  final String tithi;
  final String paksha;
  final String nakshatra;
  final String yoga;
  final String karana;
  final String lunarMonth;
  final int vikramSamvat;
  final String sunrise;
  final String sunset;
  final String rahuKaal;
  final String gulikaKaal;
  final String yamaganda;
  final bool isVrat;
  final String vratLabel;
  final List<ChoghadiyaSlot> choghadiyaSlots;
  final String abhijitMuhurat;

  const PanchangData({
    required this.cityLabel,
    required this.tithi,
    required this.paksha,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.lunarMonth,
    required this.vikramSamvat,
    required this.sunrise,
    required this.sunset,
    required this.rahuKaal,
    required this.gulikaKaal,
    required this.yamaganda,
    required this.isVrat,
    required this.vratLabel,
    required this.choghadiyaSlots,
    required this.abhijitMuhurat,
  });
}

PanchangData computePanchang(
  DateTime dateObj, {
  String cityId = 'delhi',
  String customLat = '28.6139',
  String customLng = '77.2090',
}) {
  try {
    final city = kCities.firstWhere(
      (c) => c.id == cityId,
      orElse: () => kCities.first,
    );

    int offsetMins = city.offsetMins;
    String cityLabel = '${city.hi} (${city.label})';

    if (city.id == 'custom') {
      final latNum = double.tryParse(customLat);
      final lngNum = double.tryParse(customLng);
      final validLat =
          (latNum != null && latNum >= -90 && latNum <= 90) ? latNum : 28.6139;
      final validLng =
          (lngNum != null && lngNum >= -180 && lngNum <= 180) ? lngNum : 77.209;
      offsetMins = ((82.5 - validLng) * 4).round();
      cityLabel =
          '${city.hi} (${validLat.toStringAsFixed(2)}${AppSymbols.degree}N, ${validLng.toStringAsFixed(2)}${AppSymbols.degree}E)';
    }

    final utcMidnight = DateTime.utc(dateObj.year, dateObj.month, dateObj.day);
    final refNewMoonUtc = DateTime.utc(2020, 1, 25, 21, 42, 0);
    const synodicMonth = 29.530588853;
    final daysSinceRef =
        utcMidnight.difference(refNewMoonUtc).inMilliseconds / 86400000.0;
    final lunarPos =
        ((daysSinceRef % synodicMonth) + synodicMonth) % synodicMonth;
    final tithiIndex =
        math.min(29, ((lunarPos / synodicMonth) * 30).floor());
    final tithi = kTithis30[tithiIndex];
    final paksha = tithiIndex < 14
        ? 'शुक्ल पक्ष'
        : tithiIndex == 14
            ? 'पूर्णिमा'
            : tithiIndex < 29
                ? 'कृष्ण पक्ष'
                : 'अमावस्या';

    const siderealMonth = 27.3216615;
    final nakshatraPos =
        ((daysSinceRef % siderealMonth) + siderealMonth) % siderealMonth;
    final nakshatraIndex =
        math.min(26, ((nakshatraPos / siderealMonth) * 27).floor());
    final nakshatra = kNakshatras27[nakshatraIndex];

    final yogaRaw =
        (((daysSinceRef * (1 / 27.32 + 1 / 365.2422)) % 1.0) + 1.0) % 1.0;
    final yogaIndex = math.min(26, (yogaRaw * 27).floor());
    final yoga = kYogas27[yogaIndex];
    final karana = kKaranas11[tithiIndex % kKaranas11.length];

    final monthIdx = ((dateObj.month - 1) + (tithiIndex >= 15 ? 1 : 0)) % 12;
    final lunarMonth = kLunarMonths12[monthIdx];

    final jan1Utc = DateTime.utc(dateObj.year, 1, 1);
    final dayOfYear = utcMidnight.difference(jan1Utc).inDays;
    final seasonalShift =
        math.sin(((dayOfYear - 80) / 365.25) * math.pi * 2);
    final sunriseMins = (6 * 60 + 25 - seasonalShift * 28 + offsetMins).round();
    final sunsetMins = (18 * 60 + 2 + seasonalShift * 28 + offsetMins).round();

    String fmtMins(double totalM) {
      final wrapped = ((totalM.round() % 1440) + 1440) % 1440;
      final h24 = wrapped ~/ 60;
      final m = wrapped % 60;
      final period = h24 >= 12 ? 'अपराह्न' : 'प्रातः';
      final hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
      return '$period $hour12:${m.toString().padLeft(2, '0')}';
    }

    final eighth = (sunsetMins - sunriseMins) / 8.0;
    final dow = jsWeekday(dateObj);

    final rkSlot = kRahuKaalSlot[dow] ?? 2;
    final rkStart = sunriseMins + (rkSlot - 1) * eighth;
    final rkEnd = rkStart + eighth;

    final gkSlot = kGulikaKaalSlot[dow] ?? 6;
    final gkStart = sunriseMins + (gkSlot - 1) * eighth;
    final gkEnd = gkStart + eighth;

    final ygSlot = kYamagandaSlot[dow] ?? 4;
    final ygStart = sunriseMins + (ygSlot - 1) * eighth;
    final ygEnd = ygStart + eighth;

    final noon = ((sunriseMins + sunsetMins) / 2).round();
    final vikramSamvat = dateObj.year + (dateObj.month >= 4 ? 57 : 56);

    final isVrat = tithiIndex == 10 ||
        tithiIndex == 25 ||
        tithiIndex == 14 ||
        tithiIndex == 29 ||
        tithiIndex == 7 ||
        tithiIndex == 22;

    final vratLabel = (tithiIndex == 10 || tithiIndex == 25)
        ? 'एकादशी व्रत'
        : tithiIndex == 14
            ? 'पूर्णिमा व्रत'
            : tithiIndex == 29
                ? 'अमावस्या व्रत'
                : (tithiIndex == 7 || tithiIndex == 22)
                    ? 'अष्टमी व्रत'
                    : '';

    final daySpan = math.max(240, sunsetMins - sunriseMins);
    final choghadiyaStep = daySpan / 8.0;
    final startCycleIdx = dow % kChoghadiyaCycle.length;
    final choghadiyaSlots = List<ChoghadiyaSlot>.generate(4, (idx) {
      final slotDef =
          kChoghadiyaCycle[(startCycleIdx + idx) % kChoghadiyaCycle.length];
      final sStart = sunriseMins + idx * choghadiyaStep;
      final sEnd = sStart + choghadiyaStep;
      return ChoghadiyaSlot(
        hiName: slotDef.hi,
        enName: slotDef.en,
        tone: slotDef.tone,
        window: '${fmtMins(sStart)} ${AppSymbols.enDash} ${fmtMins(sEnd)}',
      );
    });

    return PanchangData(
      cityLabel: cityLabel,
      tithi: tithi,
      paksha: paksha,
      nakshatra: nakshatra,
      yoga: yoga,
      karana: karana,
      lunarMonth: lunarMonth,
      vikramSamvat: vikramSamvat,
      sunrise: fmtMins(sunriseMins.toDouble()),
      sunset: fmtMins(sunsetMins.toDouble()),
      rahuKaal: '${fmtMins(rkStart)} ${AppSymbols.enDash} ${fmtMins(rkEnd)}',
      gulikaKaal: '${fmtMins(gkStart)} ${AppSymbols.enDash} ${fmtMins(gkEnd)}',
      yamaganda: '${fmtMins(ygStart)} ${AppSymbols.enDash} ${fmtMins(ygEnd)}',
      isVrat: isVrat,
      vratLabel: vratLabel,
      choghadiyaSlots: choghadiyaSlots,
      abhijitMuhurat:
          '${fmtMins((noon - 24).toDouble())} ${AppSymbols.enDash} ${fmtMins((noon + 24).toDouble())}',
    );
  } catch (_) {
    return const PanchangData(
      cityLabel: 'दिल्ली (Delhi)',
      tithi: 'शुक्ल प्रतिपदा',
      paksha: 'शुक्ल पक्ष',
      nakshatra: 'अश्विनी',
      yoga: 'विष्कुंभ',
      karana: 'बव',
      lunarMonth: 'चैत्र',
      vikramSamvat: 2083,
      sunrise: 'प्रातः 6:30',
      sunset: 'अपराह्न 5:45',
      rahuKaal: 'प्रातः 8:00 \u2013 प्रातः 9:30',
      gulikaKaal: 'अपराह्न 1:30 \u2013 अपराह्न 3:00',
      yamaganda: 'प्रातः 10:30 \u2013 अपराह्न 12:00',
      isVrat: false,
      vratLabel: '',
      choghadiyaSlots: [],
      abhijitMuhurat: 'प्रातः 11:45 \u2013 अपराह्न 12:33',
    );
  }
}

class CalendarEvent {
  final String id;
  final String title;
  final String date;
  final String startTime;
  final String endTime;
  final String category;
  final String colorId;
  final String location;
  final String holidayType;
  final String notes;
  final bool completed;
  final String recurrence;
  final List<int> repeatWeekdays;
  final String reminder;
  final String alertMode; // 'notification' | 'alarm'

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.category,
    required this.colorId,
    this.location = '',
    this.holidayType = '',
    this.notes = '',
    this.completed = false,
    this.recurrence = 'none',
    this.repeatWeekdays = const [],
    this.reminder = '15m',
    this.alertMode = 'notification',
  });

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? date,
    String? startTime,
    String? endTime,
    String? category,
    String? colorId,
    String? location,
    String? holidayType,
    String? notes,
    bool? completed,
    String? recurrence,
    List<int>? repeatWeekdays,
    String? reminder,
    String? alertMode,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      colorId: colorId ?? this.colorId,
      location: location ?? this.location,
      holidayType: holidayType ?? this.holidayType,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
      recurrence: recurrence ?? this.recurrence,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      reminder: reminder ?? this.reminder,
      alertMode: alertMode ?? this.alertMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'category': category,
        'colorId': colorId,
        'location': location,
        'holidayType': holidayType,
        'notes': notes,
        'completed': completed,
        'recurrence': recurrence,
        'repeatWeekdays': repeatWeekdays,
        'reminder': reminder,
        'alertMode': alertMode,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> map) {
    return CalendarEvent(
      id: map['id']?.toString() ?? 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: map['title']?.toString() ?? 'Scheduled Event',
      date: map['date']?.toString() ?? '2026-12-01',
      startTime: map['startTime']?.toString() ?? '09:00',
      endTime: map['endTime']?.toString() ?? '10:00',
      category: map['category']?.toString() ?? 'Work',
      colorId: map['colorId']?.toString() ?? 'indigo',
      location: map['location']?.toString() ?? '',
      holidayType: map['holidayType']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      completed: map['completed'] == true,
      recurrence: map['recurrence']?.toString() ?? 'none',
      repeatWeekdays: (map['repeatWeekdays'] is List)
          ? (map['repeatWeekdays'] as List)
              .map((e) => int.tryParse(e.toString()) ?? -1)
              .where((e) => e >= 0 && e <= 6)
              .toList()
          : const [],
      reminder: map['reminder']?.toString() ?? '15m',
      alertMode: map['alertMode']?.toString() ?? 'notification',
    );
  }
}

class _FixedFestivalDef {
  final String mmdd;
  final String title;
  final String icon;
  final String colorId;
  final String region;
  final String holidayType;
  final String observance;

  const _FixedFestivalDef({
    required this.mmdd,
    required this.title,
    required this.icon,
    required this.colorId,
    required this.region,
    required this.holidayType,
    required this.observance,
  });
}

class _MovableFestivalDef {
  final String id;
  final String title;
  final String anchor;
  final double cycleDays;
  final String icon;
  final String colorId;
  final String region;
  final String holidayType;
  final String observance;

  const _MovableFestivalDef({
    required this.id,
    required this.title,
    required this.anchor,
    required this.cycleDays,
    required this.icon,
    required this.colorId,
    required this.region,
    required this.holidayType,
    required this.observance,
  });
}

const List<_FixedFestivalDef> _kFixedFestivals = [
  _FixedFestivalDef(
    mmdd: '01-14',
    title: 'Makar Sankranti / Pongal',
    icon: '\u{1FA81}',
    colorId: 'amber',
    region: 'Pan-India & Tamil Nadu',
    holidayType: 'Harvest & Solar Muhurat',
    observance: 'Sun Transit into Makara & Pongal Harvest',
  ),
  _FixedFestivalDef(
    mmdd: '01-26',
    title: 'Republic Day',
    icon: '\u{1F1EE}\u{1F1F3}',
    colorId: 'indigo',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Republic Day of India',
  ),
  _FixedFestivalDef(
    mmdd: '08-15',
    title: 'Independence Day',
    icon: '\u{1F1EE}\u{1F1F3}',
    colorId: 'indigo',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Independence Day of India',
  ),
  _FixedFestivalDef(
    mmdd: '10-02',
    title: 'Gandhi Jayanti',
    icon: '\u{1F54A}\uFE0F',
    colorId: 'emerald',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Birth Anniversary of Mahatma Gandhi',
  ),
  _FixedFestivalDef(
    mmdd: '12-25',
    title: 'Christmas',
    icon: '\u{1F384}',
    colorId: 'rose',
    region: 'National / Cultural',
    holidayType: 'Gazetted Holiday',
    observance: 'Christmas Celebration',
  ),
];

const List<_MovableFestivalDef> _kMovableFestivals = [
  _MovableFestivalDef(
    id: 'vasant-panchami',
    title: 'Vasant Panchami',
    anchor: '2026-01-23',
    cycleDays: 354.367,
    icon: '\u{1F33C}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Saraswati Puja & Spring',
    observance: 'Magha Shukla Panchami \u00B7 Shubh Muhurat',
  ),
  _MovableFestivalDef(
    id: 'mahashivratri',
    title: 'Maha Shivaratri',
    anchor: '2026-02-15',
    cycleDays: 354.367,
    icon: '\u{1F531}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Vrat & Night Vigil',
    observance: 'Phalguna Krishna Chaturdashi',
  ),
  _MovableFestivalDef(
    id: 'holi',
    title: 'Holi',
    anchor: '2026-03-04',
    cycleDays: 354.367,
    icon: '\u{1F3A8}',
    colorId: 'rose',
    region: 'Pan-India',
    holidayType: 'Major Cultural Holiday',
    observance: 'Phalguna Purnima Festival of Colors',
  ),
  _MovableFestivalDef(
    id: 'ugadi-gudi-padwa',
    title: 'Ugadi / Gudi Padwa',
    anchor: '2026-03-19',
    cycleDays: 354.367,
    icon: '\u{1F33F}',
    colorId: 'emerald',
    region: 'Maharashtra, Karnataka, Andhra & Telangana',
    holidayType: 'Regional New Year',
    observance: 'Chaitra Shukla Pratipada New Year',
  ),
  _MovableFestivalDef(
    id: 'ram-navami',
    title: 'Ram Navami',
    anchor: '2026-03-26',
    cycleDays: 354.367,
    icon: '\u{1F3F9}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Religious Observance',
    observance: 'Chaitra Shukla Navami',
  ),
  _MovableFestivalDef(
    id: 'mahavir-jayanti',
    title: 'Mahavir Jayanti',
    anchor: '2026-03-31',
    cycleDays: 354.367,
    icon: '\u{1F54A}\uFE0F',
    colorId: 'emerald',
    region: 'Pan-India / Jain',
    holidayType: 'Gazetted / Jain Observance',
    observance: 'Chaitra Trayodashi',
  ),
  _MovableFestivalDef(
    id: 'hanuman-jayanti',
    title: 'Hanuman Jayanti',
    anchor: '2026-04-02',
    cycleDays: 354.367,
    icon: '\u{1F412}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Religious & Vrat Observance',
    observance: 'Chaitra Purnima',
  ),
  _MovableFestivalDef(
    id: 'akshay-tritiya',
    title: 'Akshay Tritiya',
    anchor: '2026-04-20',
    cycleDays: 354.367,
    icon: '\u{1FA99}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Auspicious Muhurat Day',
    observance: 'Vaishakha Shukla Tritiya',
  ),
  _MovableFestivalDef(
    id: 'guru-purnima',
    title: 'Guru Purnima',
    anchor: '2026-07-29',
    cycleDays: 354.367,
    icon: '\u{1F64F}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Cultural & Spiritual',
    observance: 'Ashadha Purnima',
  ),
  _MovableFestivalDef(
    id: 'raksha-bandhan',
    title: 'Raksha Bandhan',
    anchor: '2026-08-28',
    cycleDays: 354.367,
    icon: '\u{1F9F5}',
    colorId: 'rose',
    region: 'Pan-India',
    holidayType: 'Cultural Festival',
    observance: 'Shravana Purnima',
  ),
  _MovableFestivalDef(
    id: 'janmashtami',
    title: 'Janmashtami',
    anchor: '2026-09-04',
    cycleDays: 354.367,
    icon: '\u{1FA88}',
    colorId: 'indigo',
    region: 'Pan-India',
    holidayType: 'Vrat & Cultural Observance',
    observance: 'Bhadrapada Krishna Ashtami',
  ),
  _MovableFestivalDef(
    id: 'ganesh-chaturthi',
    title: 'Ganesh Chaturthi',
    anchor: '2026-09-14',
    cycleDays: 354.367,
    icon: '\u{1F418}',
    colorId: 'amber',
    region: 'Maharashtra & Pan-India',
    holidayType: 'Major Cultural Festival',
    observance: 'Bhadrapada Shukla Chaturthi',
  ),
  _MovableFestivalDef(
    id: 'onam',
    title: 'Onam',
    anchor: '2026-08-26',
    cycleDays: 354.367,
    icon: '\u{1F338}',
    colorId: 'amber',
    region: 'Kerala',
    holidayType: 'State Harvest Festival',
    observance: 'Chingam Harvest Festival',
  ),
  _MovableFestivalDef(
    id: 'navratri',
    title: 'Navratri',
    anchor: '2026-10-11',
    cycleDays: 354.367,
    icon: '\u{1FA94}',
    colorId: 'rose',
    region: 'Pan-India & West Bengal',
    holidayType: 'Vrat & Cultural Festival',
    observance: 'Ashwin Shukla Pratipada',
  ),
  _MovableFestivalDef(
    id: 'dussehra',
    title: 'Dussehra',
    anchor: '2026-10-20',
    cycleDays: 354.367,
    icon: '\u{1F3F9}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Gazetted / Cultural Holiday',
    observance: 'Ashwin Shukla Dashami',
  ),
  _MovableFestivalDef(
    id: 'karwa-chauth',
    title: 'Karwa Chauth',
    anchor: '2026-10-29',
    cycleDays: 354.367,
    icon: '\u{1F315}',
    colorId: 'rose',
    region: 'North & West India',
    holidayType: 'Vrat Observance',
    observance: 'Kartika Krishna Chaturthi',
  ),
  _MovableFestivalDef(
    id: 'dhanteras',
    title: 'Dhanteras',
    anchor: '2026-11-06',
    cycleDays: 354.367,
    icon: '\u{1FA99}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Muhurat & Trade Observance',
    observance: 'Kartika Krishna Trayodashi',
  ),
  _MovableFestivalDef(
    id: 'diwali',
    title: 'Diwali',
    anchor: '2026-11-08',
    cycleDays: 354.367,
    icon: '\u{1FA94}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Major National & Cultural Holiday',
    observance: 'Kartika Amavasya Festival of Lights',
  ),
  _MovableFestivalDef(
    id: 'bhai-dooj',
    title: 'Bhai Dooj',
    anchor: '2026-11-10',
    cycleDays: 354.367,
    icon: '\u{1F389}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Cultural Festival',
    observance: 'Kartika Shukla Dvitiya',
  ),
  _MovableFestivalDef(
    id: 'chhath-puja',
    title: 'Chhath Puja',
    anchor: '2026-11-15',
    cycleDays: 354.367,
    icon: '\u{1F305}',
    colorId: 'amber',
    region: 'Bihar, Jharkhand & Eastern UP',
    holidayType: 'Surya Vrat Observance',
    observance: 'Kartika Shukla Shashthi',
  ),
  _MovableFestivalDef(
    id: 'guru-nanak-jayanti',
    title: 'Guru Nanak Jayanti',
    anchor: '2026-11-24',
    cycleDays: 354.367,
    icon: '\u{1F64F}',
    colorId: 'cyan',
    region: 'Pan-India / Sikh',
    holidayType: 'Gazetted Observance',
    observance: 'Kartika Purnima',
  ),
];

List<CalendarEvent> generateIndianFestivals2020To2050() {
  final List<CalendarEvent> items = [];
  for (int year = 2020; year <= 2050; year++) {
    for (final f in _kFixedFestivals) {
      items.add(
        CalendarEvent(
          id: 'fest-${f.mmdd}-$year',
          title: '${f.icon} ${f.title}',
          date: '$year-${f.mmdd}',
          startTime: '08:00',
          endTime: '09:00',
          category: 'Festival',
          colorId: f.colorId,
          location: f.region,
          holidayType: f.holidayType,
          notes: '${f.observance} ($year)',
          completed: false,
        ),
      );
    }
  }

  final minDate = DateTime(2020, 1, 1, 12, 0, 0);
  final maxDate = DateTime(2050, 12, 31, 12, 0, 0);

  for (final fest in _kMovableFestivals) {
    final anchor = parseDateKey(fest.anchor);
    for (int k = -8; k <= 26; k++) {
      final candidate = addDaysSafe(anchor, (k * fest.cycleDays).round());
      if (!candidate.isBefore(minDate) && !candidate.isAfter(maxDate)) {
        final key = toDateKey(candidate);
        items.add(
          CalendarEvent(
            id: 'fest-${fest.id}-$key',
            title: '${fest.icon} ${fest.title}',
            date: key,
            startTime: '08:30',
            endTime: '09:30',
            category: 'Festival',
            colorId: fest.colorId,
            location: fest.region,
            holidayType: fest.holidayType,
            notes: '${fest.observance} (${candidate.year})',
            completed: false,
          ),
        );
      }
    }
  }

  return items;
}

// ============================================================================
// 4. Categories, Templates, Recurrence, Reminders & Color Tags
// ============================================================================
class CategoryMeta {
  final String label;
  final IconData icon;
  final Color badgeDarkBg;
  final Color badgeDarkText;
  final Color badgeDarkBorder;
  final Color badgeLightBg;
  final Color badgeLightText;
  final Color badgeLightBorder;
  final Color dot;

  const CategoryMeta({
    required this.label,
    required this.icon,
    required this.badgeDarkBg,
    required this.badgeDarkText,
    required this.badgeDarkBorder,
    required this.badgeLightBg,
    required this.badgeLightText,
    required this.badgeLightBorder,
    required this.dot,
  });
}

final Map<String, CategoryMeta> kCategories = {
  'Festival': CategoryMeta(
    label: 'Festival',
    icon: LucideIcons.sparkles,
    badgeDarkBg: AppColors.amber500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.amber300,
    badgeDarkBorder: AppColors.amber500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.amber50,
    badgeLightText: AppColors.amber800,
    badgeLightBorder: AppColors.amber200,
    dot: AppColors.amber400,
  ),
  'Work': CategoryMeta(
    label: 'Work',
    icon: LucideIcons.briefcase,
    badgeDarkBg: AppColors.indigo500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.indigo300,
    badgeDarkBorder: AppColors.indigo500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.indigo50,
    badgeLightText: AppColors.indigo700,
    badgeLightBorder: AppColors.indigo200,
    dot: AppColors.indigo500,
  ),
  'Personal': CategoryMeta(
    label: 'Personal',
    icon: LucideIcons.user,
    badgeDarkBg: AppColors.rose500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.rose300,
    badgeDarkBorder: AppColors.rose500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.rose50,
    badgeLightText: AppColors.rose700,
    badgeLightBorder: AppColors.rose200,
    dot: AppColors.rose500,
  ),
  'Health': CategoryMeta(
    label: 'Health',
    icon: LucideIcons.heartPulse,
    badgeDarkBg: AppColors.emerald500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.emerald300,
    badgeDarkBorder: AppColors.emerald500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.emerald50,
    badgeLightText: AppColors.emerald700,
    badgeLightBorder: AppColors.emerald200,
    dot: AppColors.emerald500,
  ),
  'Focus': CategoryMeta(
    label: 'Focus',
    icon: LucideIcons.target,
    badgeDarkBg: AppColors.violet500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.violet300,
    badgeDarkBorder: AppColors.violet500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.violet50,
    badgeLightText: AppColors.violet700,
    badgeLightBorder: AppColors.violet200,
    dot: AppColors.violet500,
  ),
};

class QuickTemplate {
  final String label;
  final String title;
  final String start;
  final String end;
  final String category;
  final String colorId;

  const QuickTemplate({
    required this.label,
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    required this.colorId,
  });
}

const List<QuickTemplate> kQuickTemplates = [
  QuickTemplate(
    label: 'Focus Block',
    title: 'Deep Focus Block',
    start: '09:00',
    end: '10:30',
    category: 'Focus',
    colorId: 'violet',
  ),
  QuickTemplate(
    label: 'Meeting',
    title: 'Team Sync',
    start: '11:00',
    end: '11:45',
    category: 'Work',
    colorId: 'indigo',
  ),
  QuickTemplate(
    label: 'Workout',
    title: 'Morning Workout',
    start: '07:00',
    end: '08:00',
    category: 'Health',
    colorId: 'emerald',
  ),
  QuickTemplate(
    label: 'Reminder',
    title: 'Personal Reminder',
    start: '17:00',
    end: '17:30',
    category: 'Personal',
    colorId: 'rose',
  ),
];

class WeekdayItem {
  final int dow;
  final String short;
  final String full;
  const WeekdayItem(this.dow, this.short, this.full);
}

const List<WeekdayItem> kWeekdayItems = [
  WeekdayItem(0, 'Sun', 'Sunday'),
  WeekdayItem(1, 'Mon', 'Monday'),
  WeekdayItem(2, 'Tue', 'Tuesday'),
  WeekdayItem(3, 'Wed', 'Wednesday'),
  WeekdayItem(4, 'Thu', 'Thursday'),
  WeekdayItem(5, 'Fri', 'Friday'),
  WeekdayItem(6, 'Sat', 'Saturday'),
];

String formatSelectedWeekdaysSummary(List<int> selectedDays) {
  final sorted = selectedDays
      .where((n) => n >= 0 && n <= 6)
      .toSet()
      .toList()
    ..sort();
  if (sorted.isEmpty) return 'No days checked';
  if (sorted.length == 7) return 'Every day (Sun${AppSymbols.enDash}Sat)';
  if (sorted.length == 5 &&
      sorted[0] == 1 &&
      sorted[1] == 2 &&
      sorted[2] == 3 &&
      sorted[3] == 4 &&
      sorted[4] == 5) {
    return 'Weekdays (Mon${AppSymbols.enDash}Fri)';
  }
  if (sorted.length == 2 && sorted[0] == 0 && sorted[1] == 6) {
    return 'Weekends (Sun, Sat)';
  }
  return sorted
      .map((dow) => kWeekdayItems.firstWhere((item) => item.dow == dow).short)
      .join(', ');
}

class RecurrenceOptionMeta {
  final String id;
  final String label;
  final String detail;
  const RecurrenceOptionMeta({
    required this.id,
    required this.label,
    required this.detail,
  });
}

List<RecurrenceOptionMeta> buildRecurrenceOptionsForDate(
  String dateKey,
  List<int> selectedWeekdays,
) {
  final d = parseDateKey(dateKey);
  final weekdayName = DateFormat('EEEE').format(d);
  final shortMonth = DateFormat('MMM').format(d);
  final dayNum = d.day;
  final ordinal = '$dayNum${getOrdinalSuffix(dayNum)}';
  final customDaysSummary = formatSelectedWeekdaysSummary(selectedWeekdays);

  return [
    RecurrenceOptionMeta(
      id: 'none',
      label: 'One-time',
      detail: 'Single event on $weekdayName, $shortMonth $dayNum',
    ),
    RecurrenceOptionMeta(
      id: 'daily',
      label: 'Daily',
      detail: 'Every day starting $shortMonth $dayNum',
    ),
    RecurrenceOptionMeta(
      id: 'weekdays',
      label: 'Weekdays (Mon${AppSymbols.enDash}Fri)',
      detail: 'Every Monday through Friday (skips Sat & Sun)',
    ),
    RecurrenceOptionMeta(
      id: 'weekly',
      label: 'Weekly ($customDaysSummary)',
      detail: 'Repeats weekly on checked days: $customDaysSummary',
    ),
    RecurrenceOptionMeta(
      id: 'monthly',
      label: 'Monthly on the $ordinal',
      detail: 'Every month on the $ordinal day',
    ),
    RecurrenceOptionMeta(
      id: 'yearly',
      label: 'Yearly on $shortMonth $dayNum',
      detail: 'Every year on $shortMonth $dayNum',
    ),
  ];
}

class ReminderOption {
  final String id;
  final String label;
  const ReminderOption(this.id, this.label);
}

const List<ReminderOption> kReminderOptions = [
  ReminderOption('0m', 'On time'),
  ReminderOption('1m', '1 min before'),
  ReminderOption('5m', '5 min before'),
  ReminderOption('10m', '10 min before'),
  ReminderOption('15m', '15 min before'),
  ReminderOption('1h', '1 hour before'),
  ReminderOption('1d', '1 day before'),
  ReminderOption('none', 'No alert'),
];

class ColorTagOption {
  final String id;
  final String label;
  final Color bar;
  const ColorTagOption(this.id, this.label, this.bar);
}

const List<ColorTagOption> kColorTags = [
  ColorTagOption('indigo', 'Indigo', AppColors.indigo500),
  ColorTagOption('emerald', 'Emerald', AppColors.emerald500),
  ColorTagOption('rose', 'Rose', AppColors.rose500),
  ColorTagOption('amber', 'Amber', AppColors.amber500),
  ColorTagOption('violet', 'Violet', AppColors.violet500),
  ColorTagOption('cyan', 'Cyan', AppColors.cyan500),
];

ColorTagOption getColorTag(String colorId) =>
    kColorTags.firstWhere((t) => t.id == colorId, orElse: () => kColorTags.first);

// ============================================================================
// 5. Custom Spring Physics Button, Floating Overlay Dropdown & Custom Dialogs
// ============================================================================
class SpringPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final HitTestBehavior behavior;

  const SpringPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<SpringPressable> createState() => _SpringPressableState();
}

class _SpringPressableState extends State<SpringPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const SpringDescription _spring = SpringDescription(
    mass: 1.0,
    stiffness: 550.0,
    damping: 28.0,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    final simulation = SpringSimulation(
      _spring,
      _controller.value,
      target,
      0.0,
    );
    _controller.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: widget.onTap == null
          ? null
          : (_) => _animateTo(widget.pressedScale),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _animateTo(1.0);
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => _animateTo(1.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _controller.value.clamp(0.88, 1.04),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class AppDropdownItem<T> {
  final T value;
  final String label;
  const AppDropdownItem({required this.value, required this.label});
}

/// Floating OverlayEntry Dropdown — floats cleanly over content without shifting layout
class AppFloatingDropdown<T> extends StatefulWidget {
  final T value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T> onChanged;
  final Color fieldBg;
  final Color fieldBorder;
  final Color fieldText;
  final Color menuBg;
  final Color menuBorder;
  final Color activeItemBg;
  final Color activeItemText;
  final Color mutedText;
  final double? minMenuWidth;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final FontWeight fontWeight;
  final double borderRadius;

  const AppFloatingDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.fieldBg,
    required this.fieldBorder,
    required this.fieldText,
    required this.menuBg,
    required this.menuBorder,
    required this.activeItemBg,
    required this.activeItemText,
    required this.mutedText,
    this.minMenuWidth,
    this.padding = const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
    this.fontSize = 12.0,
    this.fontWeight = FontWeight.w600,
    this.borderRadius = 12.0,
  });

  @override
  State<AppFloatingDropdown<T>> createState() => _AppFloatingDropdownState<T>();
}

class _AppFloatingDropdownState<T> extends State<AppFloatingDropdown<T>>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
    );
  }

  @override
  void dispose() {
    _removeOverlay(immediate: true);
    _animController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_overlayEntry != null) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _removeOverlay({bool immediate = false}) {
    if (_overlayEntry == null) return;
    if (immediate) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      return;
    }
    _animController.reverse().whenComplete(() {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  void _showOverlay() {
    final renderBox =
        _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.sizeOf(context);
    final menuWidth = math.max(widget.minMenuWidth ?? size.width, size.width);
    final openUpward = offset.dy > screenSize.height * 0.62;
    final alignRight = (offset.dx + menuWidth) > (screenSize.width - 12.0);

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: openUpward
                  ? (alignRight ? Alignment.topRight : Alignment.topLeft)
                  : (alignRight ? Alignment.bottomRight : Alignment.bottomLeft),
              followerAnchor: openUpward
                  ? (alignRight ? Alignment.bottomRight : Alignment.bottomLeft)
                  : (alignRight ? Alignment.topRight : Alignment.topLeft),
              offset: Offset(0, openUpward ? -6.0 : 6.0),
              child: Material(
                type: MaterialType.transparency,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _animController,
                    curve: Curves.easeOut,
                  ),
                  child: SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: _animController,
                      curve: Curves.easeOutCubic,
                    ),
                    axisAlignment: openUpward ? 1.0 : -1.0,
                    child: Container(
                      width: menuWidth,
                      constraints: const BoxConstraints(maxHeight: 230.0),
                      decoration: BoxDecoration(
                        color: widget.menuBg,
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius),
                        border:
                            Border.all(color: widget.menuBorder, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slate950.withValues(alpha: 0.25),
                            blurRadius: 16.0,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius - 1.5),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: List.generate(widget.items.length, (i) {
                              final item = widget.items[i];
                              final isSelected = item.value == widget.value;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SpringPressable(
                                    pressedScale: 0.98,
                                    onTap: () {
                                      widget.onChanged(item.value);
                                      _removeOverlay();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                        vertical: 9.0,
                                      ),
                                      color: isSelected
                                          ? widget.activeItemBg
                                          : widget.menuBg,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: widget.fontSize,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: isSelected
                                                    ? widget.activeItemText
                                                    : widget.fieldText,
                                              ),
                                            ),
                                          ),
                                          if (isSelected) ...[
                                            const SizedBox(width: 6.0),
                                            Icon(
                                              LucideIcons.check,
                                              size: 13.0,
                                              color: widget.activeItemText,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (i < widget.items.length - 1)
                                    Container(
                                      height: 1.0,
                                      color: widget.menuBorder
                                          .withValues(alpha: 0.45),
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    _animController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.items.firstWhere(
      (it) => it.value == widget.value,
      orElse: () => widget.items.first,
    );
    return CompositedTransformTarget(
      link: _layerLink,
      child: SpringPressable(
        key: _anchorKey,
        pressedScale: 0.97,
        onTap: _toggleMenu,
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.fieldBg,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: widget.fieldBorder, width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  current.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: widget.fontWeight,
                    color: widget.fieldText,
                  ),
                ),
              ),
              const SizedBox(width: 6.0),
              Icon(
                LucideIcons.chevronDown,
                size: 14.0,
                color: widget.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Bottom Sheet Dialog via showGeneralDialog (NO Material showModalBottomSheet)
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss sheet',
    barrierColor: AppColors.modalBackdrop.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {},
                child: builder(dialogContext),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: child,
        ),
      );
    },
  );
}

// ============================================================================
// 6. Complete State & Business Logic Controller (ChangeNotifier + Persistence)
// ============================================================================
class CalendarController extends ChangeNotifier {
  static const String _storageKey = 'mobile_calendar_state_v2';

  final DateTime today = DateTime.now();
  late final String todayKey = toDateKey(today);

  bool darkMode = false;
  String themeId = 'emerald';
  String cityId = 'delhi';
  String customLat = '28.6139';
  String customLng = '77.2090';

  String viewMode = 'day'; // 'day' | 'month'
  String activeTab = 'day'; // 'day' | 'month' | 'timeline' | 'panchang' | 'search'
  late String selectedDateKey = todayKey;
  late DateTime monthCursor = DateTime(today.year, today.month, 1, 12, 0, 0);

  List<CalendarEvent> events = [];
  String selectedCategory = 'All';
  String searchQuery = '';

  bool panchangExpanded = false;
  bool showPanchang = true;
  bool bilingualPanchang = false;
  bool hideCompleted = false;
  String defaultCategory = 'Work';
  bool monthPickerOpen = false;

  int scrollToSelectedToken = 0;

  CalendarController() {
    events = generateIndianFestivals2020To2050();
    _loadSavedState();
  }

  AppThemeConfig get activeTheme => getAppTheme(themeId);
  String get activeThemeKey =>
      darkMode ? activeTheme.darkKey : activeTheme.lightKey;
  DateTime get selectedDateObj => parseDateKey(selectedDateKey);

  PanchangData get panchang => computePanchang(
        selectedDateObj,
        cityId: cityId,
        customLat: customLat,
        customLng: customLng,
      );

  CalendarEvent? get nextFestival {
    final upcoming = events
        .where((e) => e.category == 'Festival' && e.date.compareTo(selectedDateKey) >= 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  List<CalendarEvent> get categoryAndSearchFiltered {
    final q = searchQuery.trim().toLowerCase();
    return events.where((evt) {
      if (selectedCategory != 'All' && evt.category != selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return evt.title.toLowerCase().contains(q) ||
          evt.location.toLowerCase().contains(q) ||
          evt.notes.toLowerCase().contains(q) ||
          evt.category.toLowerCase().contains(q);
    }).toList();
  }

  Map<String, List<CalendarEvent>> get eventsByDate {
    final Map<String, List<CalendarEvent>> map = {};
    for (final evt in categoryAndSearchFiltered) {
      map.putIfAbsent(evt.date, () => []).add(evt);
    }
    return map;
  }

  List<CalendarEvent> get selectedDayEvents {
    final list = (eventsByDate[selectedDateKey] ?? [])
        .where((evt) => !hideCompleted || !evt.completed)
        .toList()
      ..sort((a, b) => timeToMinutes(a.startTime).compareTo(timeToMinutes(b.startTime)));
    return list;
  }

  List<CalendarEvent> get dayFestivals {
    return (eventsByDate[selectedDateKey] ?? [])
        .where((evt) => evt.category == 'Festival')
        .toList();
  }

  String get headerTitle {
    if (activeTab == 'search') return 'Search Calendar';
    if (activeTab == 'timeline') return 'Day Timeline';
    if (activeTab == 'panchang') {
      return 'भारतीय पंचांग ${AppSymbols.midDot} Panchang';
    }
    final target = viewMode == 'month' ? monthCursor : selectedDateObj;
    return DateFormat('MMMM yyyy').format(target);
  }

  String get selectedDateHeading {
    final label = DateFormat('EEEE, MMM d').format(selectedDateObj);
    if (selectedDateKey == todayKey) {
      return 'Today ${AppSymbols.midDot} $label';
    }
    final tomorrowKey = toDateKey(addDaysSafe(today, 1));
    if (selectedDateKey == tomorrowKey) {
      return 'Tomorrow ${AppSymbols.midDot} $label';
    }
    return label;
  }

  Future<void> _loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      if (decoded['darkMode'] is bool) darkMode = decoded['darkMode'] as bool;
      final key = decoded['themeKey']?.toString();
      if (key != null) {
        for (final t in kAppThemes.values) {
          if (t.lightKey == key || t.darkKey == key) {
            themeId = t.id;
            break;
          }
        }
      } else if (decoded['themeId'] != null &&
          kAppThemes.containsKey(decoded['themeId'])) {
        themeId = decoded['themeId'].toString();
      }

      if (decoded['cityId'] != null &&
          kCities.any((c) => c.id == decoded['cityId'])) {
        cityId = decoded['cityId'].toString();
      }
      if (decoded['customCoords'] is Map) {
        final cc = decoded['customCoords'] as Map;
        customLat = cc['lat']?.toString() ?? '28.6139';
        customLng = cc['lng']?.toString() ?? '77.2090';
      }
      if (decoded['showPanchang'] is bool) {
        showPanchang = decoded['showPanchang'] as bool;
      }
      if (decoded['bilingualPanchang'] is bool) {
        bilingualPanchang = decoded['bilingualPanchang'] as bool;
      }
      if (decoded['hideCompleted'] is bool) {
        hideCompleted = decoded['hideCompleted'] as bool;
      }
      if (decoded['defaultCategory'] != null &&
          kCategories.containsKey(decoded['defaultCategory'])) {
        defaultCategory = decoded['defaultCategory'].toString();
      }
      if (decoded['customEvents'] is List) {
        final custom = (decoded['customEvents'] as List)
            .whereType<Map>()
            .map((m) => CalendarEvent.fromJson(Map<String, dynamic>.from(m)))
            .where((evt) => evt.category != 'Festival')
            .toList();
        events = [...generateIndianFestivals2020To2050(), ...custom];
      }
      notifyListeners();
    } catch (_) {
      // Ignore storage read errors
    }
  }

  Future<void> _persistState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customEvents = events
          .where((evt) => evt.category != 'Festival')
          .map((e) => e.toJson())
          .toList();
      await prefs.setString(
        _storageKey,
        jsonEncode({
          'darkMode': darkMode,
          'themeId': themeId,
          'themeKey': activeThemeKey,
          'cityId': cityId,
          'customCoords': {'lat': customLat, 'lng': customLng},
          'showPanchang': showPanchang,
          'bilingualPanchang': bilingualPanchang,
          'hideCompleted': hideCompleted,
          'defaultCategory': defaultCategory,
          'customEvents': customEvents,
        }),
      );
    } catch (_) {
      // Ignore storage write errors
    }
  }

  void setDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
    _persistState();
  }

  void setThemeId(String value) {
    if (!kAppThemes.containsKey(value)) return;
    themeId = value;
    notifyListeners();
    _persistState();
  }

  void setCityId(String value) {
    if (!kCities.any((c) => c.id == value)) return;
    cityId = value;
    notifyListeners();
    _persistState();
  }

  void setCustomCoords({String? lat, String? lng}) {
    if (lat != null) customLat = lat;
    if (lng != null) customLng = lng;
    notifyListeners();
    _persistState();
  }

  void setShowPanchang(bool value) {
    showPanchang = value;
    notifyListeners();
    _persistState();
  }

  void setBilingualPanchang(bool value) {
    bilingualPanchang = value;
    notifyListeners();
    _persistState();
  }

  void toggleBilingualPanchang() {
    setBilingualPanchang(!bilingualPanchang);
  }

  void togglePanchangExpanded() {
    panchangExpanded = !panchangExpanded;
    notifyListeners();
  }

  void setHideCompleted(bool value) {
    hideCompleted = value;
    notifyListeners();
    _persistState();
  }

  void setDefaultCategory(String value) {
    if (!kCategories.containsKey(value)) return;
    defaultCategory = value;
    notifyListeners();
    _persistState();
  }

  void setSelectedCategory(String value) {
    selectedCategory = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    if (value.trim().isNotEmpty && activeTab != 'search') {
      activeTab = 'search';
    }
    notifyListeners();
  }

  void setViewAndTab(String mode, String tab) {
    viewMode = mode;
    activeTab = tab;
    notifyListeners();
  }

  void setActiveTabOnly(String tab) {
    activeTab = tab;
    notifyListeners();
  }

  void toggleMonthPicker() {
    monthPickerOpen = !monthPickerOpen;
    notifyListeners();
  }

  void closeMonthPicker() {
    if (!monthPickerOpen) return;
    monthPickerOpen = false;
    notifyListeners();
  }

  void selectDate(String key, {bool shouldCenter = false}) {
    selectedDateKey = key;
    final d = parseDateKey(key);
    monthCursor = DateTime(d.year, d.month, 1, 12, 0, 0);
    if (shouldCenter) {
      scrollToSelectedToken++;
    }
    notifyListeners();
  }

  void jumpToYearMonth(int targetYear, int targetMonth) {
    final clampedYear = targetYear.clamp(2020, 2050);
    final clampedMonth = targetMonth.clamp(1, 12);
    monthCursor = DateTime(clampedYear, clampedMonth, 1, 12, 0, 0);
    final maxDay = DateTime(clampedYear, clampedMonth + 1, 0).day;
    final dayToPick = math.min(selectedDateObj.day, maxDay);
    selectedDateKey =
        toDateKey(DateTime(clampedYear, clampedMonth, dayToPick, 12, 0, 0));
    scrollToSelectedToken++;
    notifyListeners();
  }

  void stepMonth(int delta) {
    final totalMonths =
        (monthCursor.year * 12 + (monthCursor.month - 1)) + delta;
    final nextYear = (totalMonths ~/ 12).clamp(2020, 2050);
    final nextMonth = (totalMonths % 12) + 1;
    jumpToYearMonth(nextYear, nextMonth);
  }

  void jumpToToday() {
    selectedDateKey = todayKey;
    monthCursor = DateTime(today.year, today.month, 1, 12, 0, 0);
    viewMode = 'day';
    activeTab = 'day';
    scrollToSelectedToken++;
    notifyListeners();
  }

  void handleBackButton() {
    if (activeTab == 'search' ||
        activeTab == 'timeline' ||
        activeTab == 'panchang') {
      searchQuery = '';
      activeTab = viewMode == 'month' ? 'month' : 'day';
      notifyListeners();
      return;
    }
    if (viewMode == 'month') {
      viewMode = 'day';
      activeTab = 'day';
      notifyListeners();
      return;
    }
    if (selectedDateKey != todayKey) {
      jumpToToday();
    }
  }

  void saveEvent({
    String? editingId,
    required String title,
    required String date,
    required String startTime,
    required String endTime,
    required String category,
    required String colorId,
    required String recurrence,
    required List<int> repeatWeekdays,
    required String reminder,
    required String location,
    required String notes,
  }) {
    final baseDate = parseDateKey(date);
    final resolvedWeekdays = (recurrence == 'weekly')
        ? (repeatWeekdays.isNotEmpty
            ? repeatWeekdays
            : [jsWeekday(baseDate)])
        : repeatWeekdays;

    if (editingId != null) {
      events = events.map((item) {
        if (item.id != editingId) return item;
        return item.copyWith(
          title: title,
          date: date,
          startTime: startTime,
          endTime: endTime,
          category: category,
          colorId: colorId,
          recurrence: recurrence,
          repeatWeekdays: resolvedWeekdays,
          reminder: reminder,
          location: location,
          notes: notes,
        );
      }).toList();
    } else {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final List<CalendarEvent> instances = [
        CalendarEvent(
          id: 'evt-$stamp',
          title: title,
          date: date,
          startTime: startTime,
          endTime: endTime,
          category: category,
          colorId: colorId,
          recurrence: recurrence,
          repeatWeekdays: resolvedWeekdays,
          reminder: reminder,
          location: location,
          notes: notes,
          completed: false,
        ),
      ];

      if (recurrence != 'none') {
        final activeWeekdays = repeatWeekdays.isNotEmpty
            ? repeatWeekdays
            : [jsWeekday(baseDate)];
        final seenDates = <String>{date};

        if (recurrence == 'weekly') {
          for (int dayOffset = 1; dayOffset <= 28; dayOffset++) {
            final candidate = addDaysSafe(baseDate, dayOffset);
            if (candidate.year > 2050) break;
            final nextKey = toDateKey(candidate);
            if (activeWeekdays.contains(jsWeekday(candidate)) &&
                !seenDates.contains(nextKey)) {
              seenDates.add(nextKey);
              instances.add(
                CalendarEvent(
                  id: 'evt-$stamp-wk-$dayOffset',
                  title: title,
                  date: nextKey,
                  startTime: startTime,
                  endTime: endTime,
                  category: category,
                  colorId: colorId,
                  recurrence: recurrence,
                  repeatWeekdays: resolvedWeekdays,
                  reminder: reminder,
                  location: location,
                  notes: notes,
                  completed: false,
                ),
              );
            }
          }
        } else {
          final count = recurrence == 'daily' ? 7 : 4;
          for (int step = 1; step <= count; step++) {
            DateTime nextD = baseDate;
            if (recurrence == 'daily') {
              nextD = addDaysSafe(baseDate, step);
            } else if (recurrence == 'weekdays') {
              int offset = step;
              DateTime cursor = baseDate;
              while (offset > 0) {
                cursor = addDaysSafe(cursor, 1);
                final dow = jsWeekday(cursor);
                if (dow != 0 && dow != 6) {
                  offset -= 1;
                }
              }
              nextD = cursor;
            } else if (recurrence == 'monthly') {
              nextD = DateTime(
                baseDate.year,
                baseDate.month + step,
                baseDate.day,
                12,
                0,
                0,
              );
            } else if (recurrence == 'yearly') {
              nextD = DateTime(
                math.min(2050, baseDate.year + step),
                baseDate.month,
                baseDate.day,
                12,
                0,
                0,
              );
            }
            final nextKey = toDateKey(nextD);
            if (nextD.year <= 2050 && !seenDates.contains(nextKey)) {
              seenDates.add(nextKey);
              instances.add(
                CalendarEvent(
                  id: 'evt-$stamp-$step',
                  title: title,
                  date: nextKey,
                  startTime: startTime,
                  endTime: endTime,
                  category: category,
                  colorId: colorId,
                  recurrence: recurrence,
                  repeatWeekdays: resolvedWeekdays,
                  reminder: reminder,
                  location: location,
                  notes: notes,
                  completed: false,
                ),
              );
            }
          }
        }
      }

      events = [...events, ...instances];
    }

    if (selectedCategory != 'All' && selectedCategory != category) {
      selectedCategory = 'All';
    }
    selectDate(date, shouldCenter: true);
    _persistState();
    _rescheduleUpcomingEvents();
  }

  int _notifIdForEvent(String id) => 100000 + (id.hashCode.abs() % 80000);

  int _reminderOffsetMinutes(String reminder) {
    switch (reminder) {
      case '0m':
      case 'at_time':
        return 0;
      case '1m':
        return 1;
      case '5m':
        return 5;
      case '10m':
        return 10;
      case '15m':
        return 15;
      case '30m':
        return 30;
      case '1h':
      case '60m':
        return 60;
      case '1d':
        return 1440;
      default:
        return -1; // 'none'
    }
  }

  Future<void> _rescheduleUpcomingEvents() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleCalendar);
    if (!enabled) return;
    final now = DateTime.now();
    for (final evt in events) {
      final nid = _notifIdForEvent(evt.id);
      final offsetMin = _reminderOffsetMinutes(evt.reminder);
      if (evt.completed || offsetMin < 0) {
        await AppNotificationHub.instance.cancel(nid);
        continue;
      }
      final dateParts = evt.date.split('-');
      final timeParts = evt.startTime.split(':');
      if (dateParts.length != 3 || timeParts.length < 2) continue;
      final y = int.tryParse(dateParts[0]);
      final m = int.tryParse(dateParts[1]);
      final d = int.tryParse(dateParts[2]);
      final hh = int.tryParse(timeParts[0]);
      final mm = int.tryParse(timeParts[1]);
      if (y == null || m == null || d == null || hh == null || mm == null) continue;
      final startDt = DateTime(y, m, d, hh, mm);
      final triggerDt = startDt.subtract(Duration(minutes: offsetMin));
      if (triggerDt.isAfter(now)) {
        await AppNotificationHub.instance.scheduleExact(
          id: nid,
          title: evt.title,
          body: offsetMin == 0
              ? 'Starting now (${evt.startTime})'
              : 'Starts in $offsetMin min (${evt.startTime})',
          scheduledTime: triggerDt,
          channelId: AppNotificationHub.channelCalendar,
          channelName: 'Calendar & Panchang',
          mode: evt.alertMode == 'alarm' ? AlertMode.alarm : AlertMode.notification,
          payload: 'calendar:${evt.id}',
        );
      }
    }
  }

  void deleteEvent(String id) {
    events = events.where((item) => item.id != id).toList();
    AppNotificationHub.instance.cancel(_notifIdForEvent(id));
    notifyListeners();
    _persistState();
  }

  void duplicateEvent(CalendarEvent evt) {
    final copy = evt.copyWith(
      id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: '${evt.title} (Copy)',
      completed: false,
    );
    events = [...events, copy];
    notifyListeners();
    _persistState();
  }

  void toggleComplete(String id) {
    events = events
        .map((item) =>
            item.id == id ? item.copyWith(completed: !item.completed) : item)
        .toList();
    notifyListeners();
    _persistState();
  }

  void resetPreferences() {
    darkMode = false;
    themeId = 'emerald';
    cityId = 'delhi';
    customLat = '28.6139';
    customLng = '77.2090';
    showPanchang = true;
    bilingualPanchang = false;
    panchangExpanded = false;
    hideCompleted = false;
    defaultCategory = 'Work';
    selectedCategory = 'All';
    searchQuery = '';
    notifyListeners();
    _persistState();
  }
}
