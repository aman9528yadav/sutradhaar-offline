import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/date_calc_models.dart';

// --- Theme Tokens & Palettes ---
class DateCalcColorTokens {
  final Color outerBg;
  final Color appBg;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHover;
  final Color border;
  final Color borderSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentHover;
  final Color accentSoft;
  final Color accentText;
  final Color resultFrom;
  final Color resultTo;
  final Color resultBorder;
  final Color toastBg;
  final Color toastText;

  const DateCalcColorTokens({
    required this.outerBg,
    required this.appBg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHover,
    required this.border,
    required this.borderSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentHover,
    required this.accentSoft,
    required this.accentText,
    required this.resultFrom,
    required this.resultTo,
    required this.resultBorder,
    required this.toastBg,
    required this.toastText,
  });
}

class DateCalcThemePalette {
  final ColorThemeKey key;
  final String label;
  final Color swatch;
  final DateCalcColorTokens light;
  final DateCalcColorTokens dark;

  const DateCalcThemePalette({
    required this.key,
    required this.label,
    required this.swatch,
    required this.light,
    required this.dark,
  });
}

class DateCalcTheme {
  static const Map<ColorThemeKey, DateCalcThemePalette> palettes = {
    ColorThemeKey.emerald: DateCalcThemePalette(
      key: ColorThemeKey.emerald,
      label: 'Emerald Green',
      swatch: Color(0xFF059669),
      light: DateCalcColorTokens(
        outerBg: Color(0xFFE6F2EC),
        appBg: Color(0xFFEFF7F3),
        surface: Color(0xFFF6FBF8),
        surfaceAlt: Color(0xFFE3EFE9),
        surfaceHover: Color(0xFFD8E8E0),
        border: Color(0xFFC6DDD1),
        borderSoft: Color(0xFFD5E7DD),
        textPrimary: Color(0xFF0F261E),
        textSecondary: Color(0xFF2C4C40),
        textMuted: Color(0xFF58786C),
        accent: Color(0xFF059669),
        accentHover: Color(0xFF047857),
        accentSoft: Color(0xFFDDF2E8),
        accentText: Color(0xFF065F46),
        resultFrom: Color(0xFFE6F5EE),
        resultTo: Color(0xFFD6EDE3),
        resultBorder: Color(0xFFB7DEC9),
        toastBg: Color(0xFF122B22),
        toastText: Color(0xFFE8F5EE),
      ),
      dark: DateCalcColorTokens(
        outerBg: Color(0xFF091410),
        appBg: Color(0xFF0E1E18),
        surface: Color(0xFF142921),
        surfaceAlt: Color(0xFF1B352B),
        surfaceHover: Color(0xFF224236),
        border: Color(0xFF284C3E),
        borderSoft: Color(0xFF1F3E32),
        textPrimary: Color(0xFFE3F2EC),
        textSecondary: Color(0xFFB3D1C5),
        textMuted: Color(0xFF7B9F90),
        accent: Color(0xFF10B981),
        accentHover: Color(0xFF34D399),
        accentSoft: Color(0xFF173B2E),
        accentText: Color(0xFF6EE7B7),
        resultFrom: Color(0xFF153127),
        resultTo: Color(0xFF112820),
        resultBorder: Color(0xFF244A3C),
        toastBg: Color(0xFF1B382D),
        toastText: Color(0xFFE6F5EE),
      ),
    ),
    ColorThemeKey.rose: DateCalcThemePalette(
      key: ColorThemeKey.rose,
      label: 'Rose',
      swatch: Color(0xFFE11D48),
      light: DateCalcColorTokens(
        outerBg: Color(0xFFF6E8EC),
        appBg: Color(0xFFFAF0F3),
        surface: Color(0xFFFCF6F8),
        surfaceAlt: Color(0xFFF3E3E8),
        surfaceHover: Color(0xFFEAD6DD),
        border: Color(0xFFDEC2CC),
        borderSoft: Color(0xFFE8D2DA),
        textPrimary: Color(0xFF2B1119),
        textSecondary: Color(0xFF542735),
        textMuted: Color(0xFF7E4F5E),
        accent: Color(0xFFE11D48),
        accentHover: Color(0xFFBE123C),
        accentSoft: Color(0xFFFCE2E8),
        accentText: Color(0xFF9F1239),
        resultFrom: Color(0xFFFBE8EE),
        resultTo: Color(0xFFF5D9E2),
        resultBorder: Color(0xFFE9BAC8),
        toastBg: Color(0xFF2E131C),
        toastText: Color(0xFFFBE9EF),
      ),
      dark: DateCalcColorTokens(
        outerBg: Color(0xFF16090E),
        appBg: Color(0xFF210E15),
        surface: Color(0xFF2C141D),
        surfaceAlt: Color(0xFF381A25),
        surfaceHover: Color(0xFF45212E),
        border: Color(0xFF522838),
        borderSoft: Color(0xFF411F2C),
        textPrimary: Color(0xFFF7E6EC),
        textSecondary: Color(0xFFDFB6C4),
        textMuted: Color(0xFFA87A8A),
        accent: Color(0xFFF43F5E),
        accentHover: Color(0xFFFB7185),
        accentSoft: Color(0xFF3D1826),
        accentText: Color(0xFFFDA4AF),
        resultFrom: Color(0xFF331621),
        resultTo: Color(0xFF271119),
        resultBorder: Color(0xFF522637),
        toastBg: Color(0xFF3A1925),
        toastText: Color(0xFFF9E8EE),
      ),
    ),
    ColorThemeKey.amber: DateCalcThemePalette(
      key: ColorThemeKey.amber,
      label: 'Amber',
      swatch: Color(0xFFD97706),
      light: DateCalcColorTokens(
        outerBg: Color(0xFFF5EFE2),
        appBg: Color(0xFFFAF5EA),
        surface: Color(0xFFFDF9F1),
        surfaceAlt: Color(0xFFF2E8D5),
        surfaceHover: Color(0xFFE8DEC7),
        border: Color(0xFFD9CBB0),
        borderSoft: Color(0xFFE4D8C1),
        textPrimary: Color(0xFF291D0B),
        textSecondary: Color(0xFF523C1A),
        textMuted: Color(0xFF7D6134),
        accent: Color(0xFFD97706),
        accentHover: Color(0xFFB45309),
        accentSoft: Color(0xFFFAECD4),
        accentText: Color(0xFF92400E),
        resultFrom: Color(0xFFFAF0DA),
        resultTo: Color(0xFFF4E5C4),
        resultBorder: Color(0xFFE5CFA3),
        toastBg: Color(0xFF2B1F0C),
        toastText: Color(0xFFFAF1DC),
      ),
      dark: DateCalcColorTokens(
        outerBg: Color(0xFF161108),
        appBg: Color(0xFF21190C),
        surface: Color(0xFF2C2212),
        surfaceAlt: Color(0xFF382C18),
        surfaceHover: Color(0xFF45361E),
        border: Color(0xFF524024),
        borderSoft: Color(0xFF40321B),
        textPrimary: Color(0xFFF6EDE0),
        textSecondary: Color(0xFFDFC9A8),
        textMuted: Color(0xFFA88E68),
        accent: Color(0xFFF59E0B),
        accentHover: Color(0xFFFBBF24),
        accentSoft: Color(0xFF3B2D16),
        accentText: Color(0xFFFCD34D),
        resultFrom: Color(0xFF332714),
        resultTo: Color(0xFF271E0F),
        resultBorder: Color(0xFF523F21),
        toastBg: Color(0xFF392C17),
        toastText: Color(0xFFF8EFE0),
      ),
    ),
    ColorThemeKey.navy: DateCalcThemePalette(
      key: ColorThemeKey.navy,
      label: 'Royal Navy',
      swatch: Color(0xFF1E40AF),
      light: DateCalcColorTokens(
        outerBg: Color(0xFFE5EBF5),
        appBg: Color(0xFFEEF2FA),
        surface: Color(0xFFF5F8FD),
        surfaceAlt: Color(0xFFE2E9F5),
        surfaceHover: Color(0xFFD6E0F0),
        border: Color(0xFFC1CEE4),
        borderSoft: Color(0xFFD0DBEC),
        textPrimary: Color(0xFF101B36),
        textSecondary: Color(0xFF273A66),
        textMuted: Color(0xFF516694),
        accent: Color(0xFF1E40AF),
        accentHover: Color(0xFF1D4ED8),
        accentSoft: Color(0xFFDCE6FA),
        accentText: Color(0xFF1E3A8A),
        resultFrom: Color(0xFFE6EEFC),
        resultTo: Color(0xFFD7E3F9),
        resultBorder: Color(0xFFB8CAEC),
        toastBg: Color(0xFF121E3A),
        toastText: Color(0xFFE8EFFC),
      ),
      dark: DateCalcColorTokens(
        outerBg: Color(0xFF080E1C),
        appBg: Color(0xFF0D162B),
        surface: Color(0xFF13203D),
        surfaceAlt: Color(0xFF1A2B50),
        surfaceHover: Color(0xFF213663),
        border: Color(0xFF284175),
        borderSoft: Color(0xFF1E325C),
        textPrimary: Color(0xFFE3ECFC),
        textSecondary: Color(0xFFB3C6E8),
        textMuted: Color(0xFF7B92BF),
        accent: Color(0xFF3B82F6),
        accentHover: Color(0xFF60A5FA),
        accentSoft: Color(0xFF182B52),
        accentText: Color(0xFF93C5FD),
        resultFrom: Color(0xFF152547),
        resultTo: Color(0xFF101D38),
        resultBorder: Color(0xFF263F73),
        toastBg: Color(0xFF192B52),
        toastText: Color(0xFFE6EEFC),
      ),
    ),
    ColorThemeKey.stealth: DateCalcThemePalette(
      key: ColorThemeKey.stealth,
      label: 'Stealth',
      swatch: Color(0xFF475569),
      light: DateCalcColorTokens(
        outerBg: Color(0xFFE7E9ED),
        appBg: Color(0xFFEFF1F4),
        surface: Color(0xFFF6F7F9),
        surfaceAlt: Color(0xFFE4E7EC),
        surfaceHover: Color(0xFFD9DDE3),
        border: Color(0xFFC6CBD4),
        borderSoft: Color(0xFFD4D9E1),
        textPrimary: Color(0xFF181C24),
        textSecondary: Color(0xFF394150),
        textMuted: Color(0xFF636D7E),
        accent: Color(0xFF334155),
        accentHover: Color(0xFF1E293B),
        accentSoft: Color(0xFFE2E6EC),
        accentText: Color(0xFF1E293B),
        resultFrom: Color(0xFFE8EBF0),
        resultTo: Color(0xFFDCE1E8),
        resultBorder: Color(0xFFC0C6D0),
        toastBg: Color(0xFF1B2028),
        toastText: Color(0xFFECEEF2),
      ),
      dark: DateCalcColorTokens(
        outerBg: Color(0xFF0C0E12),
        appBg: Color(0xFF13161C),
        surface: Color(0xFF1B1F27),
        surfaceAlt: Color(0xFF242934),
        surfaceHover: Color(0xFF2D3340),
        border: Color(0xFF373E4E),
        borderSoft: Color(0xFF2A303D),
        textPrimary: Color(0xFFE6E9EF),
        textSecondary: Color(0xFFB9C0CE),
        textMuted: Color(0xFF80899B),
        accent: Color(0xFF94A3B8),
        accentHover: Color(0xFFCBD5E1),
        accentSoft: Color(0xFF252B37),
        accentText: Color(0xFFCBD5E1),
        resultFrom: Color(0xFF1E232D),
        resultTo: Color(0xFF171B23),
        resultBorder: Color(0xFF353C4B),
        toastBg: Color(0xFF232833),
        toastText: Color(0xFFE7EAF0),
      ),
    ),
  };

  static DateCalcColorTokens resolveTokens(ColorThemeKey key, AppearanceMode mode) {
    final palette = palettes[key] ?? palettes[ColorThemeKey.emerald]!;
    return mode == AppearanceMode.dark ? palette.dark : palette.light;
  }

  static ThemeData buildMaterialTheme(DateCalcColorTokens tokens, AppearanceMode mode) {
    final brightness = mode == AppearanceMode.dark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.surface,
      secondary: tokens.textSecondary,
      onSecondary: tokens.surface,
      error: const Color(0xFFDC2626),
      onError: const Color(0xFFFEF2F2),
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      outline: tokens.border,
      outlineVariant: tokens.borderSoft,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.appBg,
      fontFamily: 'sans-serif',
      textTheme: const TextTheme().apply(
        bodyColor: tokens.textPrimary,
        displayColor: tokens.textPrimary,
      ),
    );
  }
}

// --- Non-Blocking Haptics & System Sound Service ---
class FeedbackService {
  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> tapLight() async {
    try {
      await HapticFeedback.lightImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> tapMedium() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> actionConfirm() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> destructiveAlert() async {
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }
}
