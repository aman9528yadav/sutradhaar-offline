import 'package:flutter/material.dart';
import '../models/settings_models.dart';

class CategoryBadgeColors {
  final Color background;
  final Color foreground;

  const CategoryBadgeColors({
    required this.background,
    required this.foreground,
  });
}

class SutradhaarThemeTokens {
  final bool isDark;
  final Color outerBackdrop;
  final Color canvasBackground;
  final Color cardBackground;
  final Color cardElevated;
  final Color pillBackground;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color toggleTrackOff;
  final Color danger;
  final Color dangerSoft;
  final Color success;
  final Color successSoft;
  final double textScaleFactor;
  final bool compactSpacing;

  const SutradhaarThemeTokens({
    required this.isDark,
    required this.outerBackdrop,
    required this.canvasBackground,
    required this.cardBackground,
    required this.cardElevated,
    required this.pillBackground,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.toggleTrackOff,
    required this.danger,
    required this.dangerSoft,
    required this.success,
    required this.successSoft,
    required this.textScaleFactor,
    required this.compactSpacing,
  });

  double get cardVerticalPadding => compactSpacing ? 11.0 : 14.5;
  double get cardGap => compactSpacing ? 8.5 : 11.0;
  double get rowVerticalPadding => compactSpacing ? 10.0 : 13.0;

  static Color resolveAccentColor(AccentPreset preset, bool isDark) {
    switch (preset) {
      case AccentPreset.indigo:
        return isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
      case AccentPreset.terracotta:
        return isDark ? const Color(0xFFF97316) : const Color(0xFFD95D39);
      case AccentPreset.emerald:
        return isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
      case AccentPreset.slate:
        return isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155);
    }
  }

  static String accentLabel(AccentPreset preset) {
    switch (preset) {
      case AccentPreset.indigo:
        return 'Indigo';
      case AccentPreset.terracotta:
        return 'Terracotta';
      case AccentPreset.emerald:
        return 'Emerald';
      case AccentPreset.slate:
        return 'Slate';
    }
  }

  factory SutradhaarThemeTokens.fromState(SutradhaarSettingsState state) {
    final bool isDark = state.colorMode == AppColorMode.dark;
    final Color accent = resolveAccentColor(state.accentPreset, isDark);
    final Color onAccent =
        (isDark && state.accentPreset == AccentPreset.slate)
            ? const Color(0xFF0F172A)
            : Colors.white;

    final double scale = switch (state.textScale) {
      TextScalePreset.small => 0.92,
      TextScalePreset.standard => 1.0,
      TextScalePreset.large => 1.08,
    };

    if (!isDark) {
      final (Color canvas, Color card, Color elevated, Color pill, Color border) =
          switch (state.lightPreset) {
        LightSurfacePreset.crispLight => (
            const Color(0xFFF8F9FA),
            const Color(0xFFFFFFFF),
            const Color(0xFFF1F5F9),
            const Color(0xFFF1F5F9),
            const Color(0xFFE2E8F0),
          ),
        LightSurfacePreset.warmPaper => (
            const Color(0xFFFAF7F2),
            const Color(0xFFFFFDF9),
            const Color(0xFFF3EDE2),
            const Color(0xFFF3EDE2),
            const Color(0xFFE6DEC8),
          ),
        LightSurfacePreset.pureWhite => (
            const Color(0xFFFFFFFF),
            const Color(0xFFF8FAFC),
            const Color(0xFFF1F5F9),
            const Color(0xFFF1F5F9),
            const Color(0xFFE2E8F0),
          ),
      };

      return SutradhaarThemeTokens(
        isDark: false,
        outerBackdrop: const Color(0xFFEAECEF),
        canvasBackground: canvas,
        cardBackground: card,
        cardElevated: elevated,
        pillBackground: pill,
        borderSubtle: border,
        borderStrong: const Color(0xFFCBD5E1),
        textPrimary: const Color(0xFF0F172A),
        textSecondary: const Color(0xFF475569),
        textMuted: const Color(0xFF64748B),
        accent: accent,
        accentSoft: accent.withValues(alpha: 0.11),
        onAccent: onAccent,
        toggleTrackOff: const Color(0xFFCBD5E1),
        danger: const Color(0xFFDC2626),
        dangerSoft: const Color(0xFFFEE2E2),
        success: const Color(0xFF059669),
        successSoft: const Color(0xFFD1FAE5),
        textScaleFactor: scale,
        compactSpacing: state.compactSpacing,
      );
    } else {
      final (Color canvas, Color card, Color elevated, Color pill, Color border) =
          switch (state.darkPreset) {
        DarkSurfacePreset.midnightSlate => (
            const Color(0xFF0B0F19),
            const Color(0xFF131A29),
            const Color(0xFF1B2438),
            const Color(0xFF1E293B),
            const Color(0xFF232E44),
          ),
        DarkSurfacePreset.pureOled => (
            const Color(0xFF000000),
            const Color(0xFF0D1015),
            const Color(0xFF161B22),
            const Color(0xFF161B22),
            const Color(0xFF21262D),
          ),
        DarkSurfacePreset.deepIndigo => (
            const Color(0xFF0D0F21),
            const Color(0xFF161936),
            const Color(0xFF1F2347),
            const Color(0xFF22274D),
            const Color(0xFF2A305E),
          ),
      };

      return SutradhaarThemeTokens(
        isDark: true,
        outerBackdrop: const Color(0xFF06080F),
        canvasBackground: canvas,
        cardBackground: card,
        cardElevated: elevated,
        pillBackground: pill,
        borderSubtle: border,
        borderStrong: const Color(0xFF334155),
        textPrimary: const Color(0xFFF8FAFC),
        textSecondary: const Color(0xFF94A3B8),
        textMuted: const Color(0xFF64748B),
        accent: accent,
        accentSoft: accent.withValues(alpha: 0.18),
        onAccent: onAccent,
        toggleTrackOff: const Color(0xFF334155),
        danger: const Color(0xFFF87171),
        dangerSoft: const Color(0xFF7F1D1D).withValues(alpha: 0.35),
        success: const Color(0xFF34D399),
        successSoft: const Color(0xFF065F46).withValues(alpha: 0.35),
        textScaleFactor: scale,
        compactSpacing: state.compactSpacing,
      );
    }
  }

  CategoryBadgeColors categoryColors(SettingsCategoryId id) {
    if (!isDark) {
      switch (id) {
        case SettingsCategoryId.general:
          return const CategoryBadgeColors(
            background: Color(0xFFEEF2FF),
            foreground: Color(0xFF4F46E5),
          );
        case SettingsCategoryId.appearance:
          return const CategoryBadgeColors(
            background: Color(0xFFECFDF5),
            foreground: Color(0xFF059669),
          );
        case SettingsCategoryId.notifications:
          return const CategoryBadgeColors(
            background: Color(0xFFFEF3C7),
            foreground: Color(0xFFD97706),
          );
        case SettingsCategoryId.privacy:
          return const CategoryBadgeColors(
            background: Color(0xFFF3E8FF),
            foreground: Color(0xFF7C3AED),
          );
        case SettingsCategoryId.storage:
          return const CategoryBadgeColors(
            background: Color(0xFFF1F5F9),
            foreground: Color(0xFF334155),
          );
        case SettingsCategoryId.appUpdate:
          return const CategoryBadgeColors(
            background: Color(0xFFE0F2FE),
            foreground: Color(0xFF0369A1),
          );
        case SettingsCategoryId.hidden:
          return const CategoryBadgeColors(
            background: Color(0xFFFEF2F2),
            foreground: Color(0xFFDC2626),
          );
      }
    } else {
      switch (id) {
        case SettingsCategoryId.general:
          return CategoryBadgeColors(
            background: const Color(0xFF4F46E5).withValues(alpha: 0.22),
            foreground: const Color(0xFF818CF8),
          );
        case SettingsCategoryId.appearance:
          return CategoryBadgeColors(
            background: const Color(0xFF059669).withValues(alpha: 0.22),
            foreground: const Color(0xFF34D399),
          );
        case SettingsCategoryId.notifications:
          return CategoryBadgeColors(
            background: const Color(0xFFD97706).withValues(alpha: 0.22),
            foreground: const Color(0xFFFBBF24),
          );
        case SettingsCategoryId.privacy:
          return CategoryBadgeColors(
            background: const Color(0xFF7C3AED).withValues(alpha: 0.22),
            foreground: const Color(0xFFA78BFA),
          );
        case SettingsCategoryId.storage:
          return CategoryBadgeColors(
            background: const Color(0xFF475569).withValues(alpha: 0.28),
            foreground: const Color(0xFFCBD5E1),
          );
        case SettingsCategoryId.appUpdate:
          return CategoryBadgeColors(
            background: const Color(0xFF0EA5E9).withValues(alpha: 0.22),
            foreground: const Color(0xFF38BDF8),
          );
        case SettingsCategoryId.hidden:
          return CategoryBadgeColors(
            background: const Color(0xFFDC2626).withValues(alpha: 0.22),
            foreground: const Color(0xFFF87171),
          );
      }
    }
  }

  TextStyle headingStyle(double size, {FontWeight weight = FontWeight.w700}) {
    return TextStyle(
      fontSize: size * textScaleFactor,
      fontWeight: weight,
      color: textPrimary,
      letterSpacing: -0.3,
      height: 1.25,
    );
  }

  TextStyle bodyStyle(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) {
    return TextStyle(
      fontSize: size * textScaleFactor,
      fontWeight: weight,
      color: color ?? textPrimary,
      height: 1.35,
    );
  }
}
