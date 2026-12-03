import 'package:flutter/material.dart';
import '../models/note_models.dart';

@immutable
class NoteTintStyle {
  final Color dot;
  final Color surface;
  final Color border;

  const NoteTintStyle({
    required this.dot,
    required this.surface,
    required this.border,
  });
}

@immutable
class AppThemeTokens {
  final AppPalette palette;
  final bool isDark;

  final Color outerBackdrop;
  final Color scaffoldBg;
  final Color headerBg;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color border;
  final Color borderSubtle;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color accentSoft;
  final Color accentBorder;
  final Color accentText;
  final Color swatchDot;

  final Color amberSoft;
  final Color amberText;
  final Color amberBorder;
  final Color skySoft;
  final Color skyText;
  final Color danger;
  final Color dangerSoft;

  const AppThemeTokens({
    required this.palette,
    required this.isDark,
    required this.outerBackdrop,
    required this.scaffoldBg,
    required this.headerBg,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.border,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.accentSoft,
    required this.accentBorder,
    required this.accentText,
    required this.swatchDot,
    required this.amberSoft,
    required this.amberText,
    required this.amberBorder,
    required this.skySoft,
    required this.skyText,
    required this.danger,
    required this.dangerSoft,
  });

  NoteTintStyle cardTint(NoteTint tint) {
    if (tint == NoteTint.defaultTint) {
      return NoteTintStyle(
        dot: textMuted,
        surface: surfaceElevated,
        border: border,
      );
    }
    if (isDark) {
      switch (tint) {
        case NoteTint.emerald:
          return const NoteTintStyle(
            dot: Color(0xFF10B981),
            surface: Color(0xFF0A2620),
            border: Color(0xFF145343),
          );
        case NoteTint.amber:
          return const NoteTintStyle(
            dot: Color(0xFFF59E0B),
            surface: Color(0xFF281C0C),
            border: Color(0xFF5C3D14),
          );
        case NoteTint.sky:
          return const NoteTintStyle(
            dot: Color(0xFF0EA5E9),
            surface: Color(0xFF0C2234),
            border: Color(0xFF16486B),
          );
        case NoteTint.rose:
          return const NoteTintStyle(
            dot: Color(0xFFF43F5E),
            surface: Color(0xFF2B101A),
            border: Color(0xFF631D35),
          );
        case NoteTint.slate:
          return const NoteTintStyle(
            dot: Color(0xFF64748B),
            surface: Color(0xFF18202D),
            border: Color(0xFF313F54),
          );
        case NoteTint.defaultTint:
          break;
      }
    } else {
      switch (tint) {
        case NoteTint.emerald:
          return const NoteTintStyle(
            dot: Color(0xFF10B981),
            surface: Color(0xFFECFDF5),
            border: Color(0xFFA7F3D0),
          );
        case NoteTint.amber:
          return const NoteTintStyle(
            dot: Color(0xFFF59E0B),
            surface: Color(0xFFFFFBEB),
            border: Color(0xFFFDE68A),
          );
        case NoteTint.sky:
          return const NoteTintStyle(
            dot: Color(0xFF0EA5E9),
            surface: Color(0xFFF0F9FF),
            border: Color(0xFFBAE6FD),
          );
        case NoteTint.rose:
          return const NoteTintStyle(
            dot: Color(0xFFF43F5E),
            surface: Color(0xFFFFF1F2),
            border: Color(0xFFFECDD3),
          );
        case NoteTint.slate:
          return const NoteTintStyle(
            dot: Color(0xFF475569),
            surface: Color(0xFFF1F5F9),
            border: Color(0xFFCBD5E1),
          );
        case NoteTint.defaultTint:
          break;
      }
    }
    return NoteTintStyle(
      dot: textMuted,
      surface: surfaceElevated,
      border: border,
    );
  }

  static AppThemeTokens resolve(AppPalette palette, bool isDark) {
    const amberSoftDark = Color(0x29F59E0B);
    const amberTextDark = Color(0xFFFBBF24);
    const amberBorderDark = Color(0x66D97706);

    const amberSoftLight = Color(0x26F59E0B);
    const amberTextLight = Color(0xFFB45309);
    const amberBorderLight = Color(0x80FCD34D);

    const skySoftDark = Color(0x290EA5E9);
    const skyTextDark = Color(0xFF7DD3FC);
    const skySoftLight = Color(0x240EA5E9);
    const skyTextLight = Color(0xFF0369A1);

    const danger = Color(0xFFF43F5E);
    const dangerSoft = Color(0x1FF43F5E);

    switch (palette) {
      case AppPalette.emerald:
        return isDark
            ? const AppThemeTokens(
                palette: AppPalette.emerald,
                isDark: true,
                outerBackdrop: Color(0xFF04120F),
                scaffoldBg: Color(0xFF071A16),
                headerBg: Color(0xFF0A221D),
                surfaceElevated: Color(0xFF0E2B24),
                surfaceSubtle: Color(0xFF13362E),
                border: Color(0xFF1B4A3F),
                borderSubtle: Color(0xFF153B32),
                textPrimary: Color(0xFFECFDF5),
                textSecondary: Color(0xFFA7F3D0),
                textMuted: Color(0xFF6EE7B7),
                accent: Color(0xFF10B981),
                accentHover: Color(0xFF34D399),
                onAccent: Color(0xFF031913),
                accentSoft: Color(0x2910B981),
                accentBorder: Color(0x5934D399),
                accentText: Color(0xFF34D399),
                swatchDot: Color(0xFF10B981),
                amberSoft: amberSoftDark,
                amberText: amberTextDark,
                amberBorder: amberBorderDark,
                skySoft: skySoftDark,
                skyText: skyTextDark,
                danger: danger,
                dangerSoft: dangerSoft,
              )
            : const AppThemeTokens(
                palette: AppPalette.emerald,
                isDark: false,
                outerBackdrop: Color(0xFFD5EDE3),
                scaffoldBg: Color(0xFFE7F6EF),
                headerBg: Color(0xFFF0FAF5),
                surfaceElevated: Color(0xFFF5FCF8),
                surfaceSubtle: Color(0xFFDDF2E8),
                border: Color(0xFFB3E3CE),
                borderSubtle: Color(0xFFC8ECE0),
                textPrimary: Color(0xFF062C22),
                textSecondary: Color(0xFF145342),
                textMuted: Color(0xFF2E7D67),
                accent: Color(0xFF059669),
                accentHover: Color(0xFF10B981),
                onAccent: Color(0xFFF4FBF8),
                accentSoft: Color(0x22059669),
                accentBorder: Color(0x66059669),
                accentText: Color(0xFF047857),
                swatchDot: Color(0xFF059669),
                amberSoft: amberSoftLight,
                amberText: amberTextLight,
                amberBorder: amberBorderLight,
                skySoft: skySoftLight,
                skyText: skyTextLight,
                danger: danger,
                dangerSoft: dangerSoft,
              );

      case AppPalette.rose:
        return isDark
            ? const AppThemeTokens(
                palette: AppPalette.rose,
                isDark: true,
                outerBackdrop: Color(0xFF15070D),
                scaffoldBg: Color(0xFF1E0B13),
                headerBg: Color(0xFF260F19),
                surfaceElevated: Color(0xFF301420),
                surfaceSubtle: Color(0xFF3C1928),
                border: Color(0xFF57243A),
                borderSubtle: Color(0xFF471D2F),
                textPrimary: Color(0xFFFFF1F2),
                textSecondary: Color(0xFFFECDD3),
                textMuted: Color(0xFFFDA4AF),
                accent: Color(0xFFF43F5E),
                accentHover: Color(0xFFFB7185),
                onAccent: Color(0xFFFFF5F6),
                accentSoft: Color(0x29F43F5E),
                accentBorder: Color(0x59FB7185),
                accentText: Color(0xFFFB7185),
                swatchDot: Color(0xFFF43F5E),
                amberSoft: amberSoftDark,
                amberText: amberTextDark,
                amberBorder: amberBorderDark,
                skySoft: skySoftDark,
                skyText: skyTextDark,
                danger: danger,
                dangerSoft: dangerSoft,
              )
            : const AppThemeTokens(
                palette: AppPalette.rose,
                isDark: false,
                outerBackdrop: Color(0xFFF7D6DE),
                scaffoldBg: Color(0xFFFCE8ED),
                headerBg: Color(0xFFFDF0F3),
                surfaceElevated: Color(0xFFFEF5F7),
                surfaceSubtle: Color(0xFFF8DCE3),
                border: Color(0xFFF4B8C6),
                borderSubtle: Color(0xFFF7CAD4),
                textPrimary: Color(0xFF3B0A19),
                textSecondary: Color(0xFF6E1731),
                textMuted: Color(0xFF9F3352),
                accent: Color(0xFFE11D48),
                accentHover: Color(0xFFF43F5E),
                onAccent: Color(0xFFFFF5F7),
                accentSoft: Color(0x22E11D48),
                accentBorder: Color(0x66E11D48),
                accentText: Color(0xFFBE123C),
                swatchDot: Color(0xFFE11D48),
                amberSoft: amberSoftLight,
                amberText: amberTextLight,
                amberBorder: amberBorderLight,
                skySoft: skySoftLight,
                skyText: skyTextLight,
                danger: danger,
                dangerSoft: dangerSoft,
              );

      case AppPalette.royalBlue:
        return isDark
            ? const AppThemeTokens(
                palette: AppPalette.royalBlue,
                isDark: true,
                outerBackdrop: Color(0xFF070D1D),
                scaffoldBg: Color(0xFF0B142B),
                headerBg: Color(0xFF0F1B38),
                surfaceElevated: Color(0xFF142347),
                surfaceSubtle: Color(0xFF1A2D59),
                border: Color(0xFF25407A),
                borderSubtle: Color(0xFF1E3566),
                textPrimary: Color(0xFFEFF6FF),
                textSecondary: Color(0xFFBFDBFE),
                textMuted: Color(0xFF93C5FD),
                accent: Color(0xFF3B82F6),
                accentHover: Color(0xFF60A5FA),
                onAccent: Color(0xFFF5F9FF),
                accentSoft: Color(0x293B82F6),
                accentBorder: Color(0x5960A5FA),
                accentText: Color(0xFF60A5FA),
                swatchDot: Color(0xFF3B82F6),
                amberSoft: amberSoftDark,
                amberText: amberTextDark,
                amberBorder: amberBorderDark,
                skySoft: skySoftDark,
                skyText: skyTextDark,
                danger: danger,
                dangerSoft: dangerSoft,
              )
            : const AppThemeTokens(
                palette: AppPalette.royalBlue,
                isDark: false,
                outerBackdrop: Color(0xFFD5E3FA),
                scaffoldBg: Color(0xFFE8F0FE),
                headerBg: Color(0xFFF0F5FF),
                surfaceElevated: Color(0xFFF5F9FF),
                surfaceSubtle: Color(0xFFDBE7FD),
                border: Color(0xFFB4CEFB),
                borderSubtle: Color(0xFFC8DCFC),
                textPrimary: Color(0xFF0D1F4A),
                textSecondary: Color(0xFF1D3B7A),
                textMuted: Color(0xFF3B61AD),
                accent: Color(0xFF2563EB),
                accentHover: Color(0xFF3B82F6),
                onAccent: Color(0xFFF4F8FF),
                accentSoft: Color(0x222563EB),
                accentBorder: Color(0x662563EB),
                accentText: Color(0xFF1D4ED8),
                swatchDot: Color(0xFF2563EB),
                amberSoft: amberSoftLight,
                amberText: amberTextLight,
                amberBorder: amberBorderLight,
                skySoft: skySoftLight,
                skyText: skyTextLight,
                danger: danger,
                dangerSoft: dangerSoft,
              );

      case AppPalette.stealth:
        return isDark
            ? const AppThemeTokens(
                palette: AppPalette.stealth,
                isDark: true,
                outerBackdrop: Color(0xFF0C0F14),
                scaffoldBg: Color(0xFF12161D),
                headerBg: Color(0xFF171C25),
                surfaceElevated: Color(0xFF1D232E),
                surfaceSubtle: Color(0xFF242C3A),
                border: Color(0xFF323D4F),
                borderSubtle: Color(0xFF293242),
                textPrimary: Color(0xFFF1F5F9),
                textSecondary: Color(0xFFCBD5E1),
                textMuted: Color(0xFF94A3B8),
                accent: Color(0xFF6366F1),
                accentHover: Color(0xFF818CF8),
                onAccent: Color(0xFFF5F6FF),
                accentSoft: Color(0x296366F1),
                accentBorder: Color(0x59818CF8),
                accentText: Color(0xFF818CF8),
                swatchDot: Color(0xFF6366F1),
                amberSoft: amberSoftDark,
                amberText: amberTextDark,
                amberBorder: amberBorderDark,
                skySoft: skySoftDark,
                skyText: skyTextDark,
                danger: danger,
                dangerSoft: dangerSoft,
              )
            : const AppThemeTokens(
                palette: AppPalette.stealth,
                isDark: false,
                outerBackdrop: Color(0xFFD6DCE5),
                scaffoldBg: Color(0xFFE6EAF0),
                headerBg: Color(0xFFEEF1F5),
                surfaceElevated: Color(0xFFF4F6F9),
                surfaceSubtle: Color(0xFFDCE1E9),
                border: Color(0xFFBCC5D3),
                borderSubtle: Color(0xFFCCD3DF),
                textPrimary: Color(0xFF18202C),
                textSecondary: Color(0xFF334155),
                textMuted: Color(0xFF52637A),
                accent: Color(0xFF4F46E5),
                accentHover: Color(0xFF6366F1),
                onAccent: Color(0xFFF5F6FF),
                accentSoft: Color(0x224F46E5),
                accentBorder: Color(0x664F46E5),
                accentText: Color(0xFF4338CA),
                swatchDot: Color(0xFF4F46E5),
                amberSoft: amberSoftLight,
                amberText: amberTextLight,
                amberBorder: amberBorderLight,
                skySoft: skySoftLight,
                skyText: skyTextLight,
                danger: danger,
                dangerSoft: dangerSoft,
              );

      case AppPalette.amber:
        return isDark
            ? const AppThemeTokens(
                palette: AppPalette.amber,
                isDark: true,
                outerBackdrop: Color(0xFF150E05),
                scaffoldBg: Color(0xFF1E1508),
                headerBg: Color(0xFF261B0B),
                surfaceElevated: Color(0xFF30220E),
                surfaceSubtle: Color(0xFF3C2B13),
                border: Color(0xFF59401C),
                borderSubtle: Color(0xFF4A3517),
                textPrimary: Color(0xFFFFFBEB),
                textSecondary: Color(0xFFFDE68A),
                textMuted: Color(0xFFFCD34D),
                accent: Color(0xFFF59E0B),
                accentHover: Color(0xFFFBBF24),
                onAccent: Color(0xFF231604),
                accentSoft: Color(0x29F59E0B),
                accentBorder: Color(0x59FBBF24),
                accentText: Color(0xFFFBBF24),
                swatchDot: Color(0xFFF59E0B),
                amberSoft: amberSoftDark,
                amberText: amberTextDark,
                amberBorder: amberBorderDark,
                skySoft: skySoftDark,
                skyText: skyTextDark,
                danger: danger,
                dangerSoft: dangerSoft,
              )
            : const AppThemeTokens(
                palette: AppPalette.amber,
                isDark: false,
                outerBackdrop: Color(0xFFF5E3C2),
                scaffoldBg: Color(0xFFFCF1DC),
                headerBg: Color(0xFFFDF6E7),
                surfaceElevated: Color(0xFFFEF9EE),
                surfaceSubtle: Color(0xFFF7E7C8),
                border: Color(0xFFEDD09B),
                borderSubtle: Color(0xFFF3DCB2),
                textPrimary: Color(0xFF382106),
                textSecondary: Color(0xFF6B410D),
                textMuted: Color(0xFF99621C),
                accent: Color(0xFFD97706),
                accentHover: Color(0xFFF59E0B),
                onAccent: Color(0xFFFFFBF2),
                accentSoft: Color(0x22D97706),
                accentBorder: Color(0x66D97706),
                accentText: Color(0xFFB45309),
                swatchDot: Color(0xFFD97706),
                amberSoft: amberSoftLight,
                amberText: amberTextLight,
                amberBorder: amberBorderLight,
                skySoft: skySoftLight,
                skyText: skyTextLight,
                danger: danger,
                dangerSoft: dangerSoft,
              );
    }
  }
}
