import 'package:flutter/material.dart';

@immutable
class VaultTokens extends ThemeExtension<VaultTokens> {
  final Color canvasBg;
  final Color shellBg;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceHover;
  final Color border;
  final Color borderSubtle;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final Color accentBorder;
  final Color onAccent;

  final Color successBg;
  final Color successText;
  final Color successBorder;
  final Color successBar;

  final Color warningBg;
  final Color warningText;
  final Color warningBorder;
  final Color warningBar;
  final Color starFill;

  final Color dangerBg;
  final Color dangerText;
  final Color dangerBorder;
  final Color dangerBar;

  const VaultTokens({
    required this.canvasBg,
    required this.shellBg,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceHover,
    required this.border,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.accentBorder,
    required this.onAccent,
    required this.successBg,
    required this.successText,
    required this.successBorder,
    required this.successBar,
    required this.warningBg,
    required this.warningText,
    required this.warningBorder,
    required this.warningBar,
    required this.starFill,
    required this.dangerBg,
    required this.dangerText,
    required this.dangerBorder,
    required this.dangerBar,
  });

  static const VaultTokens light = VaultTokens(
    canvasBg: Color(0xFFF1F5F9),
    shellBg: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF8FAFC),
    surfaceHover: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    borderSubtle: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF4F46E5),
    accentDark: Color(0xFF4338CA),
    accentSoft: Color(0xFFEEF2FF),
    accentBorder: Color(0xFFC7D2FE),
    onAccent: Color(0xFFFFFFFF),
    successBg: Color(0xFFECFDF5),
    successText: Color(0xFF047857),
    successBorder: Color(0xFFA7F3D0),
    successBar: Color(0xFF10B981),
    warningBg: Color(0xFFFFFBEB),
    warningText: Color(0xFFB45309),
    warningBorder: Color(0xFFFDE68A),
    warningBar: Color(0xFFF59E0B),
    starFill: Color(0xFFFBBF24),
    dangerBg: Color(0xFFFFF1F2),
    dangerText: Color(0xFFBE123C),
    dangerBorder: Color(0xFFFECDD3),
    dangerBar: Color(0xFFF43F5E),
  );

  static const VaultTokens dark = VaultTokens(
    canvasBg: Color(0xFF090D16),
    shellBg: Color(0xFF0F172A),
    surface: Color(0xFF111827),
    surfaceSubtle: Color(0xFF1E293B),
    surfaceHover: Color(0xFF1F2937),
    border: Color(0xFF1F2937),
    borderSubtle: Color(0xFF1E293B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF6366F1),
    accentDark: Color(0xFF4F46E5),
    accentSoft: Color(0x266366F1),
    accentBorder: Color(0x4D6366F1),
    onAccent: Color(0xFFFFFFFF),
    successBg: Color(0x1F10B981),
    successText: Color(0xFF34D399),
    successBorder: Color(0x4D10B981),
    successBar: Color(0xFF10B981),
    warningBg: Color(0x1FF59E0B),
    warningText: Color(0xFFFBBF24),
    warningBorder: Color(0x4DF59E0B),
    warningBar: Color(0xFFF59E0B),
    starFill: Color(0xFFFBBF24),
    dangerBg: Color(0x1FEF4444),
    dangerText: Color(0xFFFB7185),
    dangerBorder: Color(0x4DEF4444),
    dangerBar: Color(0xFFF43F5E),
  );

  static VaultTokens of(BuildContext context) {
    return Theme.of(context).extension<VaultTokens>() ?? VaultTokens.light;
  }

  @override
  VaultTokens copyWith({
    Color? canvasBg,
    Color? shellBg,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceHover,
    Color? border,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentDark,
    Color? accentSoft,
    Color? accentBorder,
    Color? onAccent,
    Color? successBg,
    Color? successText,
    Color? successBorder,
    Color? successBar,
    Color? warningBg,
    Color? warningText,
    Color? warningBorder,
    Color? warningBar,
    Color? starFill,
    Color? dangerBg,
    Color? dangerText,
    Color? dangerBorder,
    Color? dangerBar,
  }) {
    return VaultTokens(
      canvasBg: canvasBg ?? this.canvasBg,
      shellBg: shellBg ?? this.shellBg,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      accentSoft: accentSoft ?? this.accentSoft,
      accentBorder: accentBorder ?? this.accentBorder,
      onAccent: onAccent ?? this.onAccent,
      successBg: successBg ?? this.successBg,
      successText: successText ?? this.successText,
      successBorder: successBorder ?? this.successBorder,
      successBar: successBar ?? this.successBar,
      warningBg: warningBg ?? this.warningBg,
      warningText: warningText ?? this.warningText,
      warningBorder: warningBorder ?? this.warningBorder,
      warningBar: warningBar ?? this.warningBar,
      starFill: starFill ?? this.starFill,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerText: dangerText ?? this.dangerText,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      dangerBar: dangerBar ?? this.dangerBar,
    );
  }

  @override
  VaultTokens lerp(ThemeExtension<VaultTokens>? other, double t) {
    if (other is! VaultTokens) return this;
    return VaultTokens(
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      shellBg: Color.lerp(shellBg, other.shellBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      successBar: Color.lerp(successBar, other.successBar, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      warningBar: Color.lerp(warningBar, other.warningBar, t)!,
      starFill: Color.lerp(starFill, other.starFill, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      dangerBar: Color.lerp(dangerBar, other.dangerBar, t)!,
    );
  }
}
