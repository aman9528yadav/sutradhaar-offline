// Part 1/6: theme_and_primitives.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

// ============================================================================
// 1. UTF-8 SAFE UNICODE SYMBOL CONSTANTS
// ============================================================================

class AppSymbols {
  AppSymbols._();

  static const String rupee = '\u20B9'; // ₹
  static const String bullet = '\u2022'; // •
  static const String middleDot = '\u00B7'; // ·
  static const String degree = '\u00B0'; // °
  static const String multiply = '\u00D7'; // ×
  static const String divide = '\u00F7'; // ÷
  static const String minus = '\u2212'; // −
  static const String emDash = '\u2014'; // —
  static const String enDash = '\u2013'; // –
  static const String arrowRight = '\u2192'; // →
  static const String check = '\u2713'; // ✓
  static const String approx = '\u2248'; // ≈
  static const String sup2 = '\u00B2'; // ²
  static const String sup3 = '\u00B3'; // ³
  static const String sup5 = '\u2075'; // ⁵
  static const String sup6 = '\u2076'; // ⁶
  static const String sup7 = '\u2077'; // ⁷
  static const String sup9 = '\u2079'; // ⁹
  static const String sup12 = '\u00B9\u00B2'; // ¹²
  static const String supN = '\u207F'; // ⁿ
  static const String prime = '\u2032'; // ′
  static const String doublePrime = '\u2033'; // ″
  static const String backspace = '\u232B'; // ⌫
  static const String ellipsis = '\u2026'; // …
}

// ============================================================================
// 2. NATIVE HAPTICS & UI SOUND FEEDBACK SERVICE
// ============================================================================

enum FeedbackIntensity {
  light,
  medium,
  heavy,
}

class FeedbackService {
  FeedbackService._();

  static bool hapticsEnabled = true;
  static bool soundEnabled = true;

  static Future<void> trigger([
    FeedbackIntensity intensity = FeedbackIntensity.light,
  ]) async {
    if (hapticsEnabled) {
      try {
        switch (intensity) {
          case FeedbackIntensity.light:
            await HapticFeedback.selectionClick();
            break;
          case FeedbackIntensity.medium:
            await HapticFeedback.mediumImpact();
            break;
          case FeedbackIntensity.heavy:
            await HapticFeedback.heavyImpact();
            break;
        }
      } catch (_) {
        // Safe fallback on unsupported desktop/web platforms
      }
    }

    if (soundEnabled) {
      try {
        if (intensity == FeedbackIntensity.heavy) {
          await SystemSound.play(SystemSoundType.alert);
        } else {
          await SystemSound.play(SystemSoundType.click);
        }
      } catch (_) {
        // Safe fallback if system audio channels are muted/unavailable
      }
    }
  }
}

// ============================================================================
// 3. EXACT 5 THEME PALETTES (EMERALD, ROYAL BLUE, ROSE, SLATE, AMBER)
// ============================================================================

class ThemePaletteOption {
  final String id;
  final String name;
  final Color swatch;

  const ThemePaletteOption({
    required this.id,
    required this.name,
    required this.swatch,
  });
}

const List<ThemePaletteOption> kThemePalettes = [
  ThemePaletteOption(id: 'emerald', name: 'Emerald', swatch: Color(0xFF059669)),
  ThemePaletteOption(id: 'royal', name: 'Royal Blue', swatch: Color(0xFF2563EB)),
  ThemePaletteOption(id: 'rose', name: 'Rose', swatch: Color(0xFFE11D48)),
  ThemePaletteOption(id: 'slate', name: 'Slate', swatch: Color(0xFF475569)),
  ThemePaletteOption(id: 'amber', name: 'Amber', swatch: Color(0xFFD97706)),
];

class AppThemeTokens {
  final String paletteId;
  final bool isDark;
  final Color pageBg;
  final Color card;
  final Color cardBorder;
  final Color softSurface;
  final Color softSurfaceBorder;
  final Color pillIdle;
  final Color pillIdleBorder;
  final Color pillIdleText;
  final Color inputField;
  final Color inputFieldBorder;
  final Color headingText;
  final Color bodyText;
  final Color mutedText;
  final Color faintText;
  final Color accentText;
  final Color accentSoftBg;
  final Color accentSoftText;
  final Color accentSoftBorder;
  final Color accentSolidBtn;
  final Color accentSolidShadow;
  final Color barPrimary;
  final Color barTarget;
  final Color barTargetRing;
  final Color swapRing;
  final Color divider;
  final Color modalBg;
  final Color modalBorder;
  final Color backdrop;
  final Color toastBg;
  final Color toastBorder;
  final Color toastText;
  final Color toastIcon;

  const AppThemeTokens({
    required this.paletteId,
    required this.isDark,
    required this.pageBg,
    required this.card,
    required this.cardBorder,
    required this.softSurface,
    required this.softSurfaceBorder,
    required this.pillIdle,
    required this.pillIdleBorder,
    required this.pillIdleText,
    required this.inputField,
    required this.inputFieldBorder,
    required this.headingText,
    required this.bodyText,
    required this.mutedText,
    required this.faintText,
    required this.accentText,
    required this.accentSoftBg,
    required this.accentSoftText,
    required this.accentSoftBorder,
    required this.accentSolidBtn,
    required this.accentSolidShadow,
    required this.barPrimary,
    required this.barTarget,
    required this.barTargetRing,
    required this.swapRing,
    required this.divider,
    required this.modalBg,
    required this.modalBorder,
    required this.backdrop,
    required this.toastBg,
    required this.toastBorder,
    required this.toastText,
    required this.toastIcon,
  });
}

AppThemeTokens getThemeTokens([String paletteId = 'emerald', bool isDark = false]) {
  final String safe = kThemePalettes.any((p) => p.id == paletteId) ? paletteId : 'emerald';

  if (safe == 'royal') {
    return isDark
        ? AppThemeTokens(
            paletteId: 'royal',
            isDark: true,
            pageBg: const Color(0xFF06142E),
            card: const Color(0xFF0C2147),
            cardBorder: const Color(0xFF1B3F7A),
            softSurface: const Color(0xFF081938),
            softSurfaceBorder: const Color(0xFF163569),
            pillIdle: const Color(0xFF0A1E40),
            pillIdleBorder: const Color(0xFF1B3F7A),
            pillIdleText: const Color(0xFFBFDBFE),
            inputField: const Color(0xFF081938),
            inputFieldBorder: const Color(0xFF1F498E),
            headingText: const Color(0xFFEFF6FF),
            bodyText: const Color(0xFFDBEAFE),
            mutedText: const Color(0xFF93C5FD),
            faintText: const Color(0xFF60A5FA),
            accentText: const Color(0xFF60A5FA),
            accentSoftBg: const Color(0xFF102A59),
            accentSoftText: const Color(0xFF93C5FD),
            accentSoftBorder: const Color(0x802563EB),
            accentSolidBtn: const Color(0xFF2563EB),
            accentSolidShadow: const Color(0x99040E21),
            barPrimary: const Color(0xFF2563EB),
            barTarget: const Color(0xFF3B82F6),
            barTargetRing: const Color(0x6693C5FD),
            swapRing: const Color(0xFF06142E),
            divider: const Color(0xFF153263),
            modalBg: const Color(0xFF0B1E40),
            modalBorder: const Color(0xFF1B3F7A),
            backdrop: const Color(0xBF030B1A),
            toastBg: const Color(0xFF081938),
            toastBorder: const Color(0x992563EB),
            toastText: const Color(0xFFEFF6FF),
            toastIcon: const Color(0xFF60A5FA),
          )
        : AppThemeTokens(
            paletteId: 'royal',
            isDark: false,
            pageBg: const Color(0xFFEBF2FF),
            card: const Color(0xFFF6F9FF),
            cardBorder: const Color(0xFFBFDBFE),
            softSurface: const Color(0xFFDCE8FF),
            softSurfaceBorder: const Color(0xE6BFDBFE),
            pillIdle: const Color(0xFFF3F7FF),
            pillIdleBorder: const Color(0xFFBFDBFE),
            pillIdleText: const Color(0xFF1E40AF),
            inputField: const Color(0xFFE6EFFE),
            inputFieldBorder: const Color(0xFFBFDBFE),
            headingText: const Color(0xFF172554),
            bodyText: const Color(0xFF1E3A8A),
            mutedText: const Color(0xFF1D4ED8),
            faintText: const Color(0xFF3B82F6),
            accentText: const Color(0xFF1D4ED8),
            accentSoftBg: const Color(0xFFDBEAFE),
            accentSoftText: const Color(0xFF1E40AF),
            accentSoftBorder: const Color(0xCC93C5FD),
            accentSolidBtn: const Color(0xFF2563EB),
            accentSolidShadow: const Color(0x4D2563EB),
            barPrimary: const Color(0xFF2563EB),
            barTarget: const Color(0xFF3B82F6),
            barTargetRing: const Color(0xB393C5FD),
            swapRing: const Color(0xFFEBF2FF),
            divider: const Color(0xCCBFDBFE),
            modalBg: const Color(0xFFF4F8FF),
            modalBorder: const Color(0xFFBFDBFE),
            backdrop: const Color(0x66172554),
            toastBg: const Color(0xFF172554),
            toastBorder: const Color(0xFF1D4ED8),
            toastText: const Color(0xFFEFF6FF),
            toastIcon: const Color(0xFF93C5FD),
          );
  }

  if (safe == 'rose') {
    return isDark
        ? AppThemeTokens(
            paletteId: 'rose',
            isDark: true,
            pageBg: const Color(0xFF260712),
            card: const Color(0xFF3B0D1D),
            cardBorder: const Color(0xFF661934),
            softSurface: const Color(0xFF2E0916),
            softSurfaceBorder: const Color(0xFF59152C),
            pillIdle: const Color(0xFF350B1A),
            pillIdleBorder: const Color(0xFF661934),
            pillIdleText: const Color(0xFFFECDD3),
            inputField: const Color(0xFF2E0916),
            inputFieldBorder: const Color(0xFF781E3E),
            headingText: const Color(0xFFFFF1F2),
            bodyText: const Color(0xFFFFE4E6),
            mutedText: const Color(0xFFFDA4AF),
            faintText: const Color(0xFFFB7185),
            accentText: const Color(0xFFFB7185),
            accentSoftBg: const Color(0xFF4A1025),
            accentSoftText: const Color(0xFFFDA4AF),
            accentSoftBorder: const Color(0x80E11D48),
            accentSolidBtn: const Color(0xFFE11D48),
            accentSolidShadow: const Color(0x9917030A),
            barPrimary: const Color(0xFFE11D48),
            barTarget: const Color(0xFFF43F5E),
            barTargetRing: const Color(0x66FDA4AF),
            swapRing: const Color(0xFF260712),
            divider: const Color(0xFF54142A),
            modalBg: const Color(0xFF360C1B),
            modalBorder: const Color(0xFF661934),
            backdrop: const Color(0xBF17030A),
            toastBg: const Color(0xFF2E0916),
            toastBorder: const Color(0x99E11D48),
            toastText: const Color(0xFFFFF1F2),
            toastIcon: const Color(0xFFFB7185),
          )
        : AppThemeTokens(
            paletteId: 'rose',
            isDark: false,
            pageBg: const Color(0xFFFFEBF0),
            card: const Color(0xFFFFF6F8),
            cardBorder: const Color(0xFFFECDD3),
            softSurface: const Color(0xFFFADCE4),
            softSurfaceBorder: const Color(0xE6FECDD3),
            pillIdle: const Color(0xFFFFF3F6),
            pillIdleBorder: const Color(0xFFFECDD3),
            pillIdleText: const Color(0xFF9F1239),
            inputField: const Color(0xFFFFE4EB),
            inputFieldBorder: const Color(0xFFFECDD3),
            headingText: const Color(0xFF4C0519),
            bodyText: const Color(0xFF881337),
            mutedText: const Color(0xFFBE123C),
            faintText: const Color(0xFFF43F5E),
            accentText: const Color(0xFFBE123C),
            accentSoftBg: const Color(0xFFFFE4E6),
            accentSoftText: const Color(0xFF9F1239),
            accentSoftBorder: const Color(0xCCFDA4AF),
            accentSolidBtn: const Color(0xFFE11D48),
            accentSolidShadow: const Color(0x4DE11D48),
            barPrimary: const Color(0xFFE11D48),
            barTarget: const Color(0xFFF43F5E),
            barTargetRing: const Color(0xB3FDA4AF),
            swapRing: const Color(0xFFFFEBF0),
            divider: const Color(0xCCFECDD3),
            modalBg: const Color(0xFFFFF5F7),
            modalBorder: const Color(0xFFFECDD3),
            backdrop: const Color(0x664C0519),
            toastBg: const Color(0xFF4C0519),
            toastBorder: const Color(0xFFBE123C),
            toastText: const Color(0xFFFFF1F2),
            toastIcon: const Color(0xFFFDA4AF),
          );
  }

  if (safe == 'slate') {
    return isDark
        ? AppThemeTokens(
            paletteId: 'slate',
            isDark: true,
            pageBg: const Color(0xFF0F172A),
            card: const Color(0xFF1E293B),
            cardBorder: const Color(0xFF334155),
            softSurface: const Color(0xFF162032),
            softSurfaceBorder: const Color(0xFF2C3A52),
            pillIdle: const Color(0xFF1A2538),
            pillIdleBorder: const Color(0xFF334155),
            pillIdleText: const Color(0xFFCBD5E1),
            inputField: const Color(0xFF162032),
            inputFieldBorder: const Color(0xFF3B4B63),
            headingText: const Color(0xFFF8FAFC),
            bodyText: const Color(0xFFE2E8F0),
            mutedText: const Color(0xFF94A3B8),
            faintText: const Color(0xFF64748B),
            accentText: const Color(0xFFCBD5E1),
            accentSoftBg: const Color(0xFF27354B),
            accentSoftText: const Color(0xFFE2E8F0),
            accentSoftBorder: const Color(0x99475569),
            accentSolidBtn: const Color(0xFF475569),
            accentSolidShadow: const Color(0x99070B14),
            barPrimary: const Color(0xFF475569),
            barTarget: const Color(0xFF94A3B8),
            barTargetRing: const Color(0x66CBD5E1),
            swapRing: const Color(0xFF0F172A),
            divider: const Color(0xFF293548),
            modalBg: const Color(0xFF1B2638),
            modalBorder: const Color(0xFF334155),
            backdrop: const Color(0xBF070B14),
            toastBg: const Color(0xFF162032),
            toastBorder: const Color(0xB3475569),
            toastText: const Color(0xFFF8FAFC),
            toastIcon: const Color(0xFFCBD5E1),
          )
        : AppThemeTokens(
            paletteId: 'slate',
            isDark: false,
            pageBg: const Color(0xFFE2E8F0),
            card: const Color(0xFFF1F5F9),
            cardBorder: const Color(0xFFCBD5E1),
            softSurface: const Color(0xD9CBD5E1),
            softSurfaceBorder: const Color(0xFFCBD5E1),
            pillIdle: const Color(0xFFEEF2F6),
            pillIdleBorder: const Color(0xFFCBD5E1),
            pillIdleText: const Color(0xFF334155),
            inputField: const Color(0xFFDDE4EE),
            inputFieldBorder: const Color(0xFFCBD5E1),
            headingText: const Color(0xFF0F172A),
            bodyText: const Color(0xFF1E293B),
            mutedText: const Color(0xFF475569),
            faintText: const Color(0xFF64748B),
            accentText: const Color(0xFF1E293B),
            accentSoftBg: const Color(0xFFE2E8F0),
            accentSoftText: const Color(0xFF1E293B),
            accentSoftBorder: const Color(0xB394A3B8),
            accentSolidBtn: const Color(0xFF334155),
            accentSolidShadow: const Color(0x4D334155),
            barPrimary: const Color(0xFF334155),
            barTarget: const Color(0xFF64748B),
            barTargetRing: const Color(0xB3CBD5E1),
            swapRing: const Color(0xFFE2E8F0),
            divider: const Color(0xCCCBD5E1),
            modalBg: const Color(0xFFEFF3F8),
            modalBorder: const Color(0xFFCBD5E1),
            backdrop: const Color(0x730F172A),
            toastBg: const Color(0xFF0F172A),
            toastBorder: const Color(0xFF334155),
            toastText: const Color(0xFFF8FAFC),
            toastIcon: const Color(0xFFCBD5E1),
          );
  }

  if (safe == 'amber') {
    return isDark
        ? AppThemeTokens(
            paletteId: 'amber',
            isDark: true,
            pageBg: const Color(0xFF241404),
            card: const Color(0xFF382008),
            cardBorder: const Color(0xFF5E3812),
            softSurface: const Color(0xFF2C1906),
            softSurfaceBorder: const Color(0xFF52300E),
            pillIdle: const Color(0xFF331D07),
            pillIdleBorder: const Color(0xFF5E3812),
            pillIdleText: const Color(0xFFFDE68A),
            inputField: const Color(0xFF2C1906),
            inputFieldBorder: const Color(0xFF6E4216),
            headingText: const Color(0xFFFFFBEB),
            bodyText: const Color(0xFFFEF3C7),
            mutedText: const Color(0xFFFCD34D),
            faintText: const Color(0xFFF59E0B),
            accentText: const Color(0xFFFBBF24),
            accentSoftBg: const Color(0xFF47290A),
            accentSoftText: const Color(0xFFFCD34D),
            accentSoftBorder: const Color(0x80D97706),
            accentSolidBtn: const Color(0xFFD97706),
            accentSolidShadow: const Color(0x99140B02),
            barPrimary: const Color(0xFFD97706),
            barTarget: const Color(0xFFF59E0B),
            barTargetRing: const Color(0x66FCD34D),
            swapRing: const Color(0xFF241404),
            divider: const Color(0xFF4D2D0D),
            modalBg: const Color(0xFF341E08),
            modalBorder: const Color(0xFF5E3812),
            backdrop: const Color(0xBF140B02),
            toastBg: const Color(0xFF2C1906),
            toastBorder: const Color(0x99D97706),
            toastText: const Color(0xFFFFFBEB),
            toastIcon: const Color(0xFFFBBF24),
          )
        : AppThemeTokens(
            paletteId: 'amber',
            isDark: false,
            pageBg: const Color(0xFFFEF3C7),
            card: const Color(0xFFFFFBEB),
            cardBorder: const Color(0xFFFDE68A),
            softSurface: const Color(0xBFFDE68A),
            softSurfaceBorder: const Color(0xCCFCD34D),
            pillIdle: const Color(0xFFFFF9E6),
            pillIdleBorder: const Color(0xFFFDE68A),
            pillIdleText: const Color(0xFF78350F),
            inputField: const Color(0xB3FDECA9),
            inputFieldBorder: const Color(0xCCFCD34D),
            headingText: const Color(0xFF451A03),
            bodyText: const Color(0xFF78350F),
            mutedText: const Color(0xFF92400E),
            faintText: const Color(0xFFD97706),
            accentText: const Color(0xFFB45309),
            accentSoftBg: const Color(0xFFFEF3C7),
            accentSoftText: const Color(0xFF78350F),
            accentSoftBorder: const Color(0xFFFCD34D),
            accentSolidBtn: const Color(0xFFD97706),
            accentSolidShadow: const Color(0x4DD97706),
            barPrimary: const Color(0xFFD97706),
            barTarget: const Color(0xFFF59E0B),
            barTargetRing: const Color(0xB3FCD34D),
            swapRing: const Color(0xFFFEF3C7),
            divider: const Color(0xE6FDE68A),
            modalBg: const Color(0xFFFFFDF5),
            modalBorder: const Color(0xFFFDE68A),
            backdrop: const Color(0x66451A03),
            toastBg: const Color(0xFF451A03),
            toastBorder: const Color(0xFFB45309),
            toastText: const Color(0xFFFFFBEB),
            toastIcon: const Color(0xFFFCD34D),
          );
  }

  // Default: Emerald Light & Emerald Dark
  return isDark
      ? AppThemeTokens(
          paletteId: 'emerald',
          isDark: true,
          pageBg: const Color(0xFF042117),
          card: const Color(0xFF0A3324),
          cardBorder: const Color(0xFF155740),
          softSurface: const Color(0xFF07281C),
          softSurfaceBorder: const Color(0xFF134E39),
          pillIdle: const Color(0xFF092F21),
          pillIdleBorder: const Color(0xFF155740),
          pillIdleText: const Color(0xFFA7F3D0),
          inputField: const Color(0xFF07281C),
          inputFieldBorder: const Color(0xFF186047),
          headingText: const Color(0xFFECFDF5),
          bodyText: const Color(0xFFD1FAE5),
          mutedText: const Color(0xFF86C7AC),
          faintText: const Color(0xFF5CA387),
          accentText: const Color(0xFF34D399),
          accentSoftBg: const Color(0xFF0D3D2B),
          accentSoftText: const Color(0xFF34D399),
          accentSoftBorder: const Color(0xFF1E6B4F),
          accentSolidBtn: const Color(0xFF059669),
          accentSolidShadow: const Color(0x9902140E),
          barPrimary: const Color(0xFF059669),
          barTarget: const Color(0xFF10B981),
          barTargetRing: const Color(0x6634D399),
          swapRing: const Color(0xFF042117),
          divider: const Color(0xFF124734),
          modalBg: const Color(0xFF092E20),
          modalBorder: const Color(0xFF155740),
          backdrop: const Color(0xBF02120C),
          toastBg: const Color(0xFF07281C),
          toastBorder: const Color(0xFF1E6B4F),
          toastText: const Color(0xFFECFDF5),
          toastIcon: const Color(0xFF34D399),
        )
      : AppThemeTokens(
          paletteId: 'emerald',
          isDark: false,
          pageBg: const Color(0xFFE6F7F0),
          card: const Color(0xFFF4FBF8),
          cardBorder: const Color(0xFFA7F3D0),
          softSurface: const Color(0xFFD6EFE5),
          softSurfaceBorder: const Color(0xE6A7F3D0),
          pillIdle: const Color(0xFFEFFAF5),
          pillIdleBorder: const Color(0xFFA7F3D0),
          pillIdleText: const Color(0xFF065F46),
          inputField: const Color(0xFFE1F4EC),
          inputFieldBorder: const Color(0xFFA7F3D0),
          headingText: const Color(0xFF022C22),
          bodyText: const Color(0xFF064E3B),
          mutedText: const Color(0xFF047857),
          faintText: const Color(0xCC059669),
          accentText: const Color(0xFF047857),
          accentSoftBg: const Color(0xFFD1FAE5),
          accentSoftText: const Color(0xFF065F46),
          accentSoftBorder: const Color(0xCC6EE7B7),
          accentSolidBtn: const Color(0xFF059669),
          accentSolidShadow: const Color(0x4D059669),
          barPrimary: const Color(0xFF059669),
          barTarget: const Color(0xFF10B981),
          barTargetRing: const Color(0xB36EE7B7),
          swapRing: const Color(0xFFE6F7F0),
          divider: const Color(0xCCA7F3D0),
          modalBg: const Color(0xFFF2FAF6),
          modalBorder: const Color(0xFFA7F3D0),
          backdrop: const Color(0x66022C22),
          toastBg: const Color(0xFF022C22),
          toastBorder: const Color(0xFF047857),
          toastText: const Color(0xFFECFDF5),
          toastIcon: const Color(0xFF6EE7B7),
        );
}

// ============================================================================
// 4. EXACT VECTOR ICON HELPER (ALL 33 ICON_PATHS VIA CUSTOMPAINT)
// ============================================================================

class AppSvgIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final bool filled;

  const AppSvgIcon({
    super.key,
    required this.name,
    this.size = 16.0,
    required this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SvgVectorPainter(
          iconName: name,
          color: color,
          filled: filled,
        ),
      ),
    );
  }
}

class _SvgVectorPainter extends CustomPainter {
  final String iconName;
  final Color color;
  final bool filled;

  const _SvgVectorPainter({
    required this.iconName,
    required this.color,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    void drawDot(double x, double y) {
      canvas.drawCircle(Offset(x, y), 1.0, fillPaint);
    }

    switch (iconName) {
      case 'arrowLeft':
        canvas.drawLine(const Offset(19, 12), const Offset(5, 12), strokePaint);
        final p = Path()
          ..moveTo(12, 19)
          ..lineTo(5, 12)
          ..lineTo(12, 5);
        canvas.drawPath(p, strokePaint);
        break;

      case 'swap':
        final p1 = Path()
          ..moveTo(7, 16)
          ..lineTo(7, 4)
          ..moveTo(3, 8)
          ..lineTo(7, 4)
          ..lineTo(11, 8);
        final p2 = Path()
          ..moveTo(17, 8)
          ..lineTo(17, 20)
          ..moveTo(21, 16)
          ..lineTo(17, 20)
          ..lineTo(13, 16);
        canvas.drawPath(p1, strokePaint);
        canvas.drawPath(p2, strokePaint);
        break;

      case 'upDown':
        final p1 = Path()
          ..moveTo(7, 3)
          ..lineTo(7, 21)
          ..moveTo(3, 7)
          ..lineTo(7, 3)
          ..lineTo(11, 7);
        final p2 = Path()
          ..moveTo(17, 21)
          ..lineTo(17, 3)
          ..moveTo(21, 17)
          ..lineTo(17, 21)
          ..lineTo(13, 17);
        canvas.drawPath(p1, strokePaint);
        canvas.drawPath(p2, strokePaint);
        break;

      case 'star':
        final p = Path()
          ..moveTo(12, 2)
          ..lineTo(14.9, 8.26)
          ..lineTo(22, 9.27)
          ..lineTo(17, 14.14)
          ..lineTo(18.18, 21.02)
          ..lineTo(12, 17.77)
          ..lineTo(5.82, 21.02)
          ..lineTo(7, 14.14)
          ..lineTo(2, 9.27)
          ..lineTo(9.1, 8.26)
          ..close();
        if (filled) canvas.drawPath(p, fillPaint);
        canvas.drawPath(p, strokePaint);
        break;

      case 'sliders':
        canvas.drawLine(const Offset(4, 21), const Offset(4, 14), strokePaint);
        canvas.drawLine(const Offset(4, 10), const Offset(4, 3), strokePaint);
        canvas.drawLine(const Offset(12, 21), const Offset(12, 12), strokePaint);
        canvas.drawLine(const Offset(12, 8), const Offset(12, 3), strokePaint);
        canvas.drawLine(const Offset(20, 21), const Offset(20, 16), strokePaint);
        canvas.drawLine(const Offset(20, 12), const Offset(20, 3), strokePaint);
        canvas.drawLine(const Offset(1, 14), const Offset(7, 14), strokePaint);
        canvas.drawLine(const Offset(9, 8), const Offset(15, 8), strokePaint);
        canvas.drawLine(const Offset(17, 16), const Offset(23, 16), strokePaint);
        break;

      case 'chevronDown':
        final p = Path()
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
        canvas.drawPath(p, strokePaint);
        break;

      case 'copy':
        final p1 = Path()
          ..moveTo(8, 4)
          ..lineTo(6, 4)
          ..arcToPoint(const Offset(4, 6), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(4, 18)
          ..arcToPoint(const Offset(6, 20), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(16, 20)
          ..arcToPoint(const Offset(18, 18), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(18, 16);
        final r2 = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 4, 10, 10),
          const Radius.circular(2),
        );
        canvas.drawPath(p1, strokePaint);
        canvas.drawRRect(r2, strokePaint);
        break;

      case 'check':
        final p = Path()
          ..moveTo(20, 6)
          ..lineTo(9, 17)
          ..lineTo(4, 12);
        canvas.drawPath(p, strokePaint);
        break;

      case 'info':
        canvas.drawCircle(const Offset(12, 12), 10, strokePaint);
        canvas.drawLine(const Offset(12, 16), const Offset(12, 12), strokePaint);
        drawDot(12, 8);
        break;

      case 'grid':
        canvas.drawRect(const Rect.fromLTWH(3, 3, 7, 7), strokePaint);
        canvas.drawRect(const Rect.fromLTWH(14, 3, 7, 7), strokePaint);
        canvas.drawRect(const Rect.fromLTWH(14, 14, 7, 7), strokePaint);
        canvas.drawRect(const Rect.fromLTWH(3, 14, 7, 7), strokePaint);
        break;

      case 'history':
        final arc = Path()
          ..moveTo(3, 12)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 12), radius: 9),
            math.pi,
            1.75 * math.pi,
            false,
          );
        final arrow = Path()
          ..moveTo(3, 3)
          ..lineTo(3, 8)
          ..lineTo(8, 8);
        final hands = Path()
          ..moveTo(12, 7)
          ..lineTo(12, 12)
          ..lineTo(16, 14);
        canvas.drawPath(arc, strokePaint);
        canvas.drawPath(arrow, strokePaint);
        canvas.drawPath(hands, strokePaint);
        break;

      case 'eye':
        final p = Path()
          ..moveTo(1, 12)
          ..cubicTo(4, 5, 8, 4, 12, 4)
          ..cubicTo(16, 4, 20, 5, 23, 12)
          ..cubicTo(20, 19, 16, 20, 12, 20)
          ..cubicTo(8, 20, 4, 19, 1, 12)
          ..close();
        canvas.drawPath(p, strokePaint);
        canvas.drawCircle(const Offset(12, 12), 3, strokePaint);
        break;

      case 'calculator':
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(4, 2, 16, 20), const Radius.circular(2)),
          strokePaint,
        );
        canvas.drawRect(const Rect.fromLTWH(8, 6, 8, 4), strokePaint);
        drawDot(8, 14);
        drawDot(12, 14);
        drawDot(16, 14);
        drawDot(8, 18);
        drawDot(12, 18);
        drawDot(16, 18);
        break;

      case 'table':
        canvas.drawRect(const Rect.fromLTWH(3, 3, 18, 18), strokePaint);
        canvas.drawLine(const Offset(3, 9), const Offset(21, 9), strokePaint);
        canvas.drawLine(const Offset(3, 15), const Offset(21, 15), strokePaint);
        canvas.drawLine(const Offset(9, 3), const Offset(9, 21), strokePaint);
        canvas.drawLine(const Offset(15, 3), const Offset(15, 21), strokePaint);
        break;

      case 'ruler':
        final p = Path()
          ..moveTo(21.3, 15.3)
          ..arcToPoint(const Offset(21.3, 18.7), radius: const Radius.circular(2.4))
          ..lineTo(18.7, 21.3)
          ..arcToPoint(const Offset(15.3, 21.3), radius: const Radius.circular(2.4))
          ..lineTo(2.7, 8.7)
          ..arcToPoint(const Offset(2.7, 5.3), radius: const Radius.circular(2.4))
          ..lineTo(5.3, 2.7)
          ..arcToPoint(const Offset(8.7, 2.7), radius: const Radius.circular(2.4))
          ..close();
        canvas.drawPath(p, strokePaint);
        canvas.drawLine(const Offset(14.5, 12.5), const Offset(16.5, 10.5), strokePaint);
        canvas.drawLine(const Offset(11.5, 9.5), const Offset(13.5, 7.5), strokePaint);
        canvas.drawLine(const Offset(8.5, 6.5), const Offset(10.5, 4.5), strokePaint);
        canvas.drawLine(const Offset(17.5, 15.5), const Offset(19.5, 13.5), strokePaint);
        break;

      case 'scale':
        canvas.drawLine(const Offset(12, 3), const Offset(12, 21), strokePaint);
        canvas.drawLine(const Offset(5, 7), const Offset(19, 7), strokePaint);
        final panL = Path()
          ..moveTo(3, 14)
          ..lineTo(6, 7)
          ..lineTo(9, 14)
          ..close();
        final panR = Path()
          ..moveTo(15, 14)
          ..lineTo(18, 7)
          ..lineTo(21, 14)
          ..close();
        canvas.drawPath(panL, strokePaint);
        canvas.drawPath(panR, strokePaint);
        break;

      case 'thermometer':
        final p = Path()
          ..moveTo(14, 14.76)
          ..lineTo(14, 3.5)
          ..arcToPoint(const Offset(9, 3.5), radius: const Radius.circular(2.5), clockwise: false)
          ..lineTo(9, 14.76)
          ..arcToPoint(
            const Offset(14, 14.76),
            radius: const Radius.circular(4.5),
            largeArc: true,
            clockwise: false,
          );
        canvas.drawPath(p, strokePaint);
        break;

      case 'clock':
        canvas.drawCircle(const Offset(12, 12), 10, strokePaint);
        final p = Path()
          ..moveTo(12, 6)
          ..lineTo(12, 12)
          ..lineTo(16, 14);
        canvas.drawPath(p, strokePaint);
        break;

      case 'utensils':
        final fork = Path()
          ..moveTo(3, 2)
          ..lineTo(3, 9)
          ..arcToPoint(const Offset(5, 11), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(9, 11)
          ..arcToPoint(const Offset(11, 9), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(11, 2)
          ..moveTo(7, 2)
          ..lineTo(7, 22);
        final knife = Path()
          ..moveTo(21, 15)
          ..lineTo(21, 2)
          ..arcToPoint(const Offset(16, 7), radius: const Radius.circular(5), clockwise: false)
          ..lineTo(16, 13)
          ..arcToPoint(const Offset(18, 15), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(21, 15)
          ..lineTo(21, 22);
        canvas.drawPath(fork, strokePaint);
        canvas.drawPath(knife, strokePaint);
        break;

      case 'fuel':
        canvas.drawLine(const Offset(3, 22), const Offset(15, 22), strokePaint);
        canvas.drawLine(const Offset(4, 9), const Offset(14, 9), strokePaint);
        final body = Path()
          ..moveTo(14, 22)
          ..lineTo(14, 4)
          ..arcToPoint(const Offset(12, 2), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(6, 2)
          ..arcToPoint(const Offset(4, 4), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(4, 22);
        final hose = Path()
          ..moveTo(14, 13)
          ..lineTo(16, 13)
          ..arcToPoint(const Offset(18, 15), radius: const Radius.circular(2))
          ..lineTo(18, 17)
          ..arcToPoint(const Offset(22, 17), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(22, 9.83)
          ..lineTo(21.41, 8.41)
          ..lineTo(18, 5);
        canvas.drawPath(body, strokePaint);
        canvas.drawPath(hose, strokePaint);
        break;

      case 'activity':
        final p = Path()
          ..moveTo(22, 12)
          ..lineTo(18, 12)
          ..lineTo(15, 21)
          ..lineTo(9, 3)
          ..lineTo(6, 12)
          ..lineTo(2, 12);
        canvas.drawPath(p, strokePaint);
        break;

      case 'hardDrive':
        canvas.drawLine(const Offset(22, 12), const Offset(2, 12), strokePaint);
        final p = Path()
          ..moveTo(5.45, 5.11)
          ..lineTo(2, 12)
          ..lineTo(2, 18)
          ..arcToPoint(const Offset(4, 20), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(20, 20)
          ..arcToPoint(const Offset(22, 18), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(22, 12)
          ..lineTo(18.55, 5.11)
          ..arcToPoint(const Offset(16.76, 4), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(7.24, 4)
          ..arcToPoint(const Offset(5.45, 5.11), radius: const Radius.circular(2), clockwise: false);
        canvas.drawPath(p, strokePaint);
        drawDot(6, 16);
        drawDot(10, 16);
        break;

      case 'gauge':
        canvas.drawLine(const Offset(12, 14), const Offset(16, 10), strokePaint);
        final arc = Path()
          ..moveTo(3.34, 19)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 14), radius: 10),
            2.618,
            3.927,
            false,
          );
        canvas.drawPath(arc, strokePaint);
        break;

      case 'coins':
        canvas.drawOval(const Rect.fromLTWH(8, 6, 12, 6), strokePaint);
        final c1 = Path()
          ..moveTo(4, 14)
          ..lineTo(4, 17)
          ..arcToPoint(const Offset(20, 17), radius: const Radius.circular(8), clockwise: false)
          ..lineTo(20, 14);
        final c2 = Path()
          ..moveTo(4, 10)
          ..lineTo(4, 14)
          ..arcToPoint(const Offset(20, 14), radius: const Radius.circular(8), clockwise: false)
          ..lineTo(20, 10);
        canvas.drawPath(c1, strokePaint);
        canvas.drawPath(c2, strokePaint);
        break;

      case 'maximize':
        final p = Path()
          ..moveTo(15, 3)
          ..lineTo(21, 3)
          ..lineTo(21, 9)
          ..moveTo(9, 21)
          ..lineTo(3, 21)
          ..lineTo(3, 15)
          ..moveTo(21, 3)
          ..lineTo(14, 10)
          ..moveTo(3, 21)
          ..lineTo(10, 14);
        canvas.drawPath(p, strokePaint);
        break;

      case 'search':
        canvas.drawCircle(const Offset(11, 11), 8, strokePaint);
        canvas.drawLine(const Offset(21, 21), const Offset(16.65, 16.65), strokePaint);
        break;

      case 'x':
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), strokePaint);
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), strokePaint);
        break;

      case 'rotateCcw':
        final arc = Path()
          ..moveTo(3, 12)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 12), radius: 9),
            math.pi,
            1.75 * math.pi,
            false,
          );
        final arrow = Path()
          ..moveTo(3, 3)
          ..lineTo(3, 8)
          ..lineTo(8, 8);
        canvas.drawPath(arc, strokePaint);
        canvas.drawPath(arrow, strokePaint);
        break;

      case 'mapPin':
        final pin = Path()
          ..moveTo(21, 10)
          ..cubicTo(21, 17, 12, 23, 12, 23)
          ..cubicTo(12, 23, 3, 17, 3, 10)
          ..arcToPoint(const Offset(21, 10), radius: const Radius.circular(9));
        canvas.drawPath(pin, strokePaint);
        canvas.drawCircle(const Offset(12, 10), 3, strokePaint);
        break;

      case 'layers':
        final l1 = Path()
          ..moveTo(12, 2)
          ..lineTo(2, 7)
          ..lineTo(12, 12)
          ..lineTo(22, 7)
          ..close();
        final l2 = Path()
          ..moveTo(2, 17)
          ..lineTo(12, 22)
          ..lineTo(22, 17);
        final l3 = Path()
          ..moveTo(2, 12)
          ..lineTo(12, 17)
          ..lineTo(22, 12);
        canvas.drawPath(l1, strokePaint);
        canvas.drawPath(l2, strokePaint);
        canvas.drawPath(l3, strokePaint);
        break;

      case 'plus':
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), strokePaint);
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), strokePaint);
        break;

      case 'paste':
        final p = Path()
          ..moveTo(16, 4)
          ..lineTo(18, 4)
          ..arcToPoint(const Offset(20, 6), radius: const Radius.circular(2))
          ..lineTo(20, 20)
          ..arcToPoint(const Offset(18, 22), radius: const Radius.circular(2))
          ..lineTo(6, 22)
          ..arcToPoint(const Offset(4, 20), radius: const Radius.circular(2))
          ..lineTo(4, 6)
          ..arcToPoint(const Offset(6, 4), radius: const Radius.circular(2))
          ..lineTo(8, 4);
        canvas.drawPath(p, strokePaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(8, 2, 8, 4), const Radius.circular(1)),
          strokePaint,
        );
        break;

      case 'edit':
        final box = Path()
          ..moveTo(11, 4)
          ..lineTo(4, 4)
          ..arcToPoint(const Offset(2, 6), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(2, 20)
          ..arcToPoint(const Offset(4, 22), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(18, 22)
          ..arcToPoint(const Offset(20, 20), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(20, 13);
        final pen = Path()
          ..moveTo(18.5, 2.5)
          ..arcToPoint(const Offset(21.5, 5.5), radius: const Radius.circular(2.121))
          ..lineTo(12, 15)
          ..lineTo(8, 16)
          ..lineTo(9, 12)
          ..close();
        canvas.drawPath(box, strokePaint);
        canvas.drawPath(pen, strokePaint);
        break;

      case 'trash':
        canvas.drawLine(const Offset(3, 6), const Offset(21, 6), strokePaint);
        final body = Path()
          ..moveTo(19, 6)
          ..lineTo(19, 20)
          ..arcToPoint(const Offset(17, 22), radius: const Radius.circular(2))
          ..lineTo(7, 22)
          ..arcToPoint(const Offset(5, 20), radius: const Radius.circular(2))
          ..lineTo(5, 6);
        final lid = Path()
          ..moveTo(8, 6)
          ..lineTo(8, 4)
          ..arcToPoint(const Offset(10, 2), radius: const Radius.circular(2))
          ..lineTo(14, 2)
          ..arcToPoint(const Offset(16, 4), radius: const Radius.circular(2))
          ..lineTo(16, 6);
        canvas.drawPath(body, strokePaint);
        canvas.drawPath(lid, strokePaint);
        break;

      case 'sun':
        canvas.drawCircle(const Offset(12, 12), 5, strokePaint);
        canvas.drawLine(const Offset(12, 1), const Offset(12, 3), strokePaint);
        canvas.drawLine(const Offset(12, 21), const Offset(12, 23), strokePaint);
        canvas.drawLine(const Offset(4.22, 4.22), const Offset(5.64, 5.64), strokePaint);
        canvas.drawLine(const Offset(18.36, 18.36), const Offset(19.78, 19.78), strokePaint);
        canvas.drawLine(const Offset(1, 12), const Offset(3, 12), strokePaint);
        canvas.drawLine(const Offset(21, 12), const Offset(23, 12), strokePaint);
        canvas.drawLine(const Offset(4.22, 19.78), const Offset(5.64, 18.36), strokePaint);
        canvas.drawLine(const Offset(18.36, 5.64), const Offset(19.78, 4.22), strokePaint);
        break;

      case 'moon':
        final p = Path()
          ..moveTo(21, 12.79)
          ..arcToPoint(
            const Offset(11.21, 3),
            radius: const Radius.circular(9),
            largeArc: true,
          )
          ..arcToPoint(
            const Offset(21, 12.79),
            radius: const Radius.circular(7),
            clockwise: false,
          );
        canvas.drawPath(p, strokePaint);
        break;

      case 'wifi':
        final w1 = Path()
          ..moveTo(5, 12.55)
          ..arcToPoint(const Offset(19.08, 12.55), radius: const Radius.circular(11));
        final w2 = Path()
          ..moveTo(1.42, 9)
          ..arcToPoint(const Offset(22.58, 9), radius: const Radius.circular(16));
        final w3 = Path()
          ..moveTo(8.53, 16.11)
          ..arcToPoint(const Offset(15.48, 16.11), radius: const Radius.circular(6));
        canvas.drawPath(w1, strokePaint);
        canvas.drawPath(w2, strokePaint);
        canvas.drawPath(w3, strokePaint);
        drawDot(12, 20);
        break;

      case 'refreshCw':
        final top = Path()
          ..moveTo(23, 4)
          ..lineTo(23, 10)
          ..lineTo(17, 10)
          ..moveTo(3.51, 9)
          ..arcToPoint(const Offset(18.36, 5.64), radius: const Radius.circular(9))
          ..lineTo(23, 10);
        final bot = Path()
          ..moveTo(1, 20)
          ..lineTo(1, 14)
          ..lineTo(7, 14)
          ..moveTo(1, 14)
          ..lineTo(5.64, 18.36)
          ..arcToPoint(const Offset(20.49, 15), radius: const Radius.circular(9), clockwise: false);
        canvas.drawPath(top, strokePaint);
        canvas.drawPath(bot, strokePaint);
        break;

      case 'sparkles':
        final p = Path()
          ..moveTo(12, 3)
          ..lineTo(13.912, 8.813)
          ..lineTo(15.187, 10.088)
          ..lineTo(21, 12)
          ..lineTo(15.187, 13.912)
          ..lineTo(13.912, 15.187)
          ..lineTo(12, 21)
          ..lineTo(10.088, 15.187)
          ..lineTo(8.813, 13.912)
          ..lineTo(3, 12)
          ..lineTo(8.813, 10.088)
          ..lineTo(10.088, 8.813)
          ..close();
        canvas.drawPath(p, strokePaint);
        break;

      case 'gem':
        final outer = Path()
          ..moveTo(6, 3)
          ..lineTo(18, 3)
          ..lineTo(22, 9)
          ..lineTo(12, 22)
          ..lineTo(2, 9)
          ..close();
        final facet = Path()
          ..moveTo(11, 3)
          ..lineTo(8, 9)
          ..lineTo(12, 22)
          ..lineTo(16, 9)
          ..lineTo(13, 3);
        canvas.drawPath(outer, strokePaint);
        canvas.drawPath(facet, strokePaint);
        canvas.drawLine(const Offset(2, 9), const Offset(22, 9), strokePaint);
        break;

      case 'hash':
        canvas.drawLine(const Offset(4, 9), const Offset(20, 9), strokePaint);
        canvas.drawLine(const Offset(4, 15), const Offset(20, 15), strokePaint);
        canvas.drawLine(const Offset(10, 3), const Offset(8, 21), strokePaint);
        canvas.drawLine(const Offset(16, 3), const Offset(14, 21), strokePaint);
        break;

      case 'keyboard':
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(2, 4, 20, 16), const Radius.circular(2)),
          strokePaint,
        );
        drawDot(6, 8);
        drawDot(10, 8);
        drawDot(14, 8);
        drawDot(18, 8);
        drawDot(6, 12);
        drawDot(10, 12);
        drawDot(14, 12);
        drawDot(18, 12);
        canvas.drawLine(const Offset(8, 16), const Offset(16, 16), strokePaint);
        break;

      case 'compass':
      default:
        canvas.drawCircle(const Offset(12, 12), 10, strokePaint);
        final needle = Path()
          ..moveTo(16.24, 7.76)
          ..lineTo(14.12, 14.12)
          ..lineTo(7.76, 16.24)
          ..lineTo(9.88, 9.88)
          ..close();
        canvas.drawPath(needle, strokePaint);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SvgVectorPainter oldDelegate) {
    return oldDelegate.iconName != iconName ||
        oldDelegate.color != color ||
        oldDelegate.filled != filled;
  }
}

// ============================================================================
// 5. SPRING PRESSABLE PHYSICS WIDGET
// ============================================================================

class SpringPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final FeedbackIntensity feedback;
  final bool enabled;

  const SpringPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.feedback = FeedbackIntensity.light,
    this.enabled = true,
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
    final bool active = widget.enabled && widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _animateTo(widget.pressedScale) : null,
      onTapUp: active
          ? (_) {
              _animateTo(1.0);
              FeedbackService.trigger(widget.feedback);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: active ? () => _animateTo(1.0) : null,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _controller.value.clamp(0.88, 1.04),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

// ============================================================================
// 6. CUSTOM MODAL DIALOG & FLOATING DROPDOWN POPOVER HELPERS
// ============================================================================

Future<T?> showAppCustomDialog<T>({
  required BuildContext context,
  required AppThemeTokens ui,
  required WidgetBuilder builder,
  String barrierLabel = 'Dismiss dialog',
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: ui.backdrop,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Material(
              type: MaterialType.transparency,
              child: builder(dialogContext),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class AppPopupDropdownRoute<T> extends PopupRoute<T> {
  final Rect anchorRect;
  final double menuWidth;
  final Alignment alignment;
  final WidgetBuilder menuBuilder;

  AppPopupDropdownRoute({
    required this.anchorRect,
    required this.menuWidth,
    this.alignment = Alignment.topRight,
    required this.menuBuilder,
  });

  @override
  Color? get barrierColor => Colors.transparent;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Close menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final screen = MediaQuery.sizeOf(context);
    final double left = alignment == Alignment.topRight
        ? (anchorRect.right - menuWidth).clamp(12.0, screen.width - menuWidth - 12.0)
        : anchorRect.left.clamp(12.0, screen.width - menuWidth - 12.0);
    final double top = (anchorRect.bottom + 6.0).clamp(12.0, screen.height - 260.0);

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeIn,
    );

    return Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          width: menuWidth,
          child: FadeTransition(
            opacity: curved,
            child: SizeTransition(
              sizeFactor: curved,
              axisAlignment: -1.0,
              child: Material(
                type: MaterialType.transparency,
                child: menuBuilder(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void showAnchoredPopover({
  required BuildContext anchorContext,
  required double width,
  Alignment alignment = Alignment.topRight,
  required WidgetBuilder builder,
}) {
  final renderBox = anchorContext.findRenderObject() as RenderBox?;
  if (renderBox == null || !renderBox.hasSize) return;
  final offset = renderBox.localToGlobal(Offset.zero);
  final rect = offset & renderBox.size;

  Navigator.of(anchorContext).push(
    AppPopupDropdownRoute<void>(
      anchorRect: rect,
      menuWidth: width,
      alignment: alignment,
      menuBuilder: builder,
    ),
  );
}
