import 'package:flutter/material.dart';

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
    shellDarkText:AppColors.neutral100,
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
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 12, 0, 0);
  }
  final parts = dateKey.split('-');
  if (parts.length != 3) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 12, 0, 0);
  }
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 12, 0, 0);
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
