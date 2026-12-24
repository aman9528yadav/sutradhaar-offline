import 'package:flutter/material.dart';

enum PocketPalette {
  emerald,
  rose,
  stealth,
  amber,
  royalNavy,
}

extension PocketPaletteMeta on PocketPalette {
  String get key => name;

  String get displayName {
    switch (this) {
      case PocketPalette.emerald:
        return 'Emerald Green';
      case PocketPalette.rose:
        return 'Rose';
      case PocketPalette.stealth:
        return 'Stealth';
      case PocketPalette.amber:
        return 'Amber';
      case PocketPalette.royalNavy:
        return 'Royal Navy';
    }
  }

  Color get swatchColor {
    switch (this) {
      case PocketPalette.emerald:
        return const Color(0xFF10B981);
      case PocketPalette.rose:
        return const Color(0xFFF43F5E);
      case PocketPalette.stealth:
        return const Color(0xFF64748B);
      case PocketPalette.amber:
        return const Color(0xFFF59E0B);
      case PocketPalette.royalNavy:
        return const Color(0xFF3B82F6);
    }
  }

  static PocketPalette fromKey(String? raw) {
    for (final value in PocketPalette.values) {
      if (value.name == raw) return value;
    }
    return PocketPalette.emerald;
  }
}

@immutable
class PocketThemeTokens extends ThemeExtension<PocketThemeTokens> {
  final PocketPalette palette;
  final Brightness brightness;
  final Color scaffoldBg;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color inputBg;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color accentSecondary;
  final Color positive;
  final Color warning;
  final Color danger;
  final Color navBg;
  final Color shadowColor;

  const PocketThemeTokens({
    required this.palette,
    required this.brightness,
    required this.scaffoldBg,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.inputBg,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.accentSecondary,
    required this.positive,
    required this.warning,
    required this.danger,
    required this.navBg,
    required this.shadowColor,
  });

  bool get isDark => brightness == Brightness.dark;

  static PocketThemeTokens resolve(PocketPalette palette, bool isDark) {
    if (isDark) {
      switch (palette) {
        case PocketPalette.emerald:
          return const PocketThemeTokens(
            palette: PocketPalette.emerald,
            brightness: Brightness.dark,
            scaffoldBg: Color(0xFF090F0D),
            surfaceCard: Color(0xFF101916),
            surfaceElevated: Color(0xFF16231E),
            surfaceMuted: Color(0xFF1C2C26),
            inputBg: Color(0xFF0D1512),
            borderSubtle: Color(0xFF22362F),
            borderStrong: Color(0xFF2F4D42),
            textPrimary: Color(0xFFECFDF5),
            textSecondary: Color(0xFFA7C4B8),
            textMuted: Color(0xFF6E8F82),
            accent: Color(0xFF10B981),
            accentSoft: Color(0x2610B981),
            onAccent: Color(0xFF042218),
            accentSecondary: Color(0xFF34D399),
            positive: Color(0xFF34D399),
            warning: Color(0xFFFBBF24),
            danger: Color(0xFFF87171),
            navBg: Color(0xFF0D1512),
            shadowColor: Color(0x66000000),
          );
        case PocketPalette.rose:
          return const PocketThemeTokens(
            palette: PocketPalette.rose,
            brightness: Brightness.dark,
            scaffoldBg: Color(0xFF110A0D),
            surfaceCard: Color(0xFF1B1115),
            surfaceElevated: Color(0xFF26171D),
            surfaceMuted: Color(0xFF311E26),
            inputBg: Color(0xFF150D10),
            borderSubtle: Color(0xFF3D242E),
            borderStrong: Color(0xFF573241),
            textPrimary: Color(0xFFFFF1F2),
            textSecondary: Color(0xFFD6B0B9),
            textMuted: Color(0xFF966E78),
            accent: Color(0xFFF43F5E),
            accentSoft: Color(0x26F43F5E),
            onAccent: Color(0xFFFFFFFF),
            accentSecondary: Color(0xFFFB7185),
            positive: Color(0xFF34D399),
            warning: Color(0xFFFBBF24),
            danger: Color(0xFFFB7185),
            navBg: Color(0xFF160D11),
            shadowColor: Color(0x66000000),
          );
        case PocketPalette.stealth:
          return const PocketThemeTokens(
            palette: PocketPalette.stealth,
            brightness: Brightness.dark,
            scaffoldBg: Color(0xFF0A0B0D),
            surfaceCard: Color(0xFF121418),
            surfaceElevated: Color(0xFF191C22),
            surfaceMuted: Color(0xFF22262E),
            inputBg: Color(0xFF0E1013),
            borderSubtle: Color(0xFF282D37),
            borderStrong: Color(0xFF3A414F),
            textPrimary: Color(0xFFF1F5F9),
            textSecondary: Color(0xFFA8B3C2),
            textMuted: Color(0xFF6B7687),
            accent: Color(0xFF94A3B8),
            accentSoft: Color(0x2694A3B8),
            onAccent: Color(0xFF0B0E13),
            accentSecondary: Color(0xFFCBD5E1),
            positive: Color(0xFF34D399),
            warning: Color(0xFFFBBF24),
            danger: Color(0xFFF87171),
            navBg: Color(0xFF0E1014),
            shadowColor: Color(0x73000000),
          );
        case PocketPalette.amber:
          return const PocketThemeTokens(
            palette: PocketPalette.amber,
            brightness: Brightness.dark,
            scaffoldBg: Color(0xFF110D08),
            surfaceCard: Color(0xFF1B150E),
            surfaceElevated: Color(0xFF261E14),
            surfaceMuted: Color(0xFF32271A),
            inputBg: Color(0xFF15100B),
            borderSubtle: Color(0xFF3F3120),
            borderStrong: Color(0xFF5A462D),
            textPrimary: Color(0xFFFFFBEB),
            textSecondary: Color(0xFFD6C3A3),
            textMuted: Color(0xFF948062),
            accent: Color(0xFFF59E0B),
            accentSoft: Color(0x26F59E0B),
            onAccent: Color(0xFF1F1302),
            accentSecondary: Color(0xFFFBBF24),
            positive: Color(0xFF34D399),
            warning: Color(0xFFFBBF24),
            danger: Color(0xFFF87171),
            navBg: Color(0xFF16110B),
            shadowColor: Color(0x66000000),
          );
        case PocketPalette.royalNavy:
          return const PocketThemeTokens(
            palette: PocketPalette.royalNavy,
            brightness: Brightness.dark,
            scaffoldBg: Color(0xFF080D17),
            surfaceCard: Color(0xFF0F172A),
            surfaceElevated: Color(0xFF16223D),
            surfaceMuted: Color(0xFF1E2E52),
            inputBg: Color(0xFF0B1221),
            borderSubtle: Color(0xFF243761),
            borderStrong: Color(0xFF334E87),
            textPrimary: Color(0xFFEFF6FF),
            textSecondary: Color(0xFFA7BBE0),
            textMuted: Color(0xFF687FA8),
            accent: Color(0xFF3B82F6),
            accentSoft: Color(0x263B82F6),
            onAccent: Color(0xFFFFFFFF),
            accentSecondary: Color(0xFF60A5FA),
            positive: Color(0xFF34D399),
            warning: Color(0xFFFBBF24),
            danger: Color(0xFFF87171),
            navBg: Color(0xFF0C1324),
            shadowColor: Color(0x66000000),
          );
      }
    } else {
      switch (palette) {
        case PocketPalette.emerald:
          return const PocketThemeTokens(
            palette: PocketPalette.emerald,
            brightness: Brightness.light,
            scaffoldBg: Color(0xFFDCE7E2),
            surfaceCard: Color(0xFFE6EFEA),
            surfaceElevated: Color(0xFFDAE5DF),
            surfaceMuted: Color(0xFFCEDCD5),
            inputBg: Color(0xFFD5E2DC),
            borderSubtle: Color(0xFFB7CBC1),
            borderStrong: Color(0xFF96B3A5),
            textPrimary: Color(0xFF0D241C),
            textSecondary: Color(0xFF325246),
            textMuted: Color(0xFF56786B),
            accent: Color(0xFF059669),
            accentSoft: Color(0x22059669),
            onAccent: Color(0xFFF0FDF4),
            accentSecondary: Color(0xFF047857),
            positive: Color(0xFF059669),
            warning: Color(0xFFB45309),
            danger: Color(0xFFDC2626),
            navBg: Color(0xFFD7E4DE),
            shadowColor: Color(0x1F0D241C),
          );
        case PocketPalette.rose:
          return const PocketThemeTokens(
            palette: PocketPalette.rose,
            brightness: Brightness.light,
            scaffoldBg: Color(0xFFE9DCE0),
            surfaceCard: Color(0xFFF0E5E8),
            surfaceElevated: Color(0xFFE6D7DC),
            surfaceMuted: Color(0xFFDECAD0),
            inputBg: Color(0xFFE3D4D9),
            borderSubtle: Color(0xFFCDB4BC),
            borderStrong: Color(0xFFB3929D),
            textPrimary: Color(0xFF290F17),
            textSecondary: Color(0xFF59313E),
            textMuted: Color(0xFF7D5361),
            accent: Color(0xFFE11D48),
            accentSoft: Color(0x22E11D48),
            onAccent: Color(0xFFFFF1F2),
            accentSecondary: Color(0xFFBE123C),
            positive: Color(0xFF059669),
            warning: Color(0xFFB45309),
            danger: Color(0xFFBE123C),
            navBg: Color(0xFFE5D6DB),
            shadowColor: Color(0x1F290F17),
          );
        case PocketPalette.stealth:
          return const PocketThemeTokens(
            palette: PocketPalette.stealth,
            brightness: Brightness.light,
            scaffoldBg: Color(0xFFDCE0E6),
            surfaceCard: Color(0xFFE5E9EE),
            surfaceElevated: Color(0xFFD9DEE5),
            surfaceMuted: Color(0xFFCDD4DD),
            inputBg: Color(0xFFD4DAE2),
            borderSubtle: Color(0xFFB6C0CC),
            borderStrong: Color(0xFF94A1B2),
            textPrimary: Color(0xFF11161F),
            textSecondary: Color(0xFF394352),
            textMuted: Color(0xFF5D6878),
            accent: Color(0xFF334155),
            accentSoft: Color(0x22334155),
            onAccent: Color(0xFFF1F5F9),
            accentSecondary: Color(0xFF1E293B),
            positive: Color(0xFF059669),
            warning: Color(0xFFB45309),
            danger: Color(0xFFDC2626),
            navBg: Color(0xFFD6DCE3),
            shadowColor: Color(0x1F11161F),
          );
        case PocketPalette.amber:
          return const PocketThemeTokens(
            palette: PocketPalette.amber,
            brightness: Brightness.light,
            scaffoldBg: Color(0xFFE8E0D4),
            surfaceCard: Color(0xFFEFE8DD),
            surfaceElevated: Color(0xFFE4DACB),
            surfaceMuted: Color(0xFFDBD0BE),
            inputBg: Color(0xFFE1D7C7),
            borderSubtle: Color(0xFFC8B9A2),
            borderStrong: Color(0xFFAC997C),
            textPrimary: Color(0xFF261A09),
            textSecondary: Color(0xFF574224),
            textMuted: Color(0xFF7B6443),
            accent: Color(0xFFD97706),
            accentSoft: Color(0x22D97706),
            onAccent: Color(0xFFFFFBEB),
            accentSecondary: Color(0xFFB45309),
            positive: Color(0xFF059669),
            warning: Color(0xFFB45309),
            danger: Color(0xFFDC2626),
            navBg: Color(0xFFE3D9CA),
            shadowColor: Color(0x1F261A09),
          );
        case PocketPalette.royalNavy:
          return const PocketThemeTokens(
            palette: PocketPalette.royalNavy,
            brightness: Brightness.light,
            scaffoldBg: Color(0xFFD9E1EE),
            surfaceCard: Color(0xFFE3EAF4),
            surfaceElevated: Color(0xFFD5DFED),
            surfaceMuted: Color(0xFFC8D4E6),
            inputBg: Color(0xFFD0DCEB),
            borderSubtle: Color(0xFFB0C1DA),
            borderStrong: Color(0xFF8CA3C4),
            textPrimary: Color(0xFF0D1B33),
            textSecondary: Color(0xFF2E4469),
            textMuted: Color(0xFF526A91),
            accent: Color(0xFF2563EB),
            accentSoft: Color(0x222563EB),
            onAccent: Color(0xFFEFF6FF),
            accentSecondary: Color(0xFF1D4ED8),
            positive: Color(0xFF059669),
            warning: Color(0xFFB45309),
            danger: Color(0xFFDC2626),
            navBg: Color(0xFFD3DDEC),
            shadowColor: Color(0x1F0D1B33),
          );
      }
    }
  }

  ThemeData toThemeData() {
    final base =
        isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: onAccent,
        secondary: accentSecondary,
        onSecondary: onAccent,
        error: danger,
        onError: onAccent,
        surface: surfaceCard,
        onSurface: textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      iconTheme: IconThemeData(color: textPrimary),
      dividerColor: borderSubtle,
      extensions: [this],
    );
  }

  @override
  PocketThemeTokens copyWith({
    PocketPalette? palette,
    Brightness? brightness,
    Color? scaffoldBg,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? inputBg,
    Color? borderSubtle,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? accentSecondary,
    Color? positive,
    Color? warning,
    Color? danger,
    Color? navBg,
    Color? shadowColor,
  }) {
    return PocketThemeTokens(
      palette: palette ?? this.palette,
      brightness: brightness ?? this.brightness,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inputBg: inputBg ?? this.inputBg,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      positive: positive ?? this.positive,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      navBg: navBg ?? this.navBg,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  PocketThemeTokens lerp(ThemeExtension<PocketThemeTokens>? other, double t) {
    if (other is! PocketThemeTokens) return this;
    return PocketThemeTokens(
      palette: t < 0.5 ? palette : other.palette,
      brightness: t < 0.5 ? brightness : other.brightness,
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      inputBg: Color.lerp(inputBg, other.inputBg, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension PocketThemeBuildContext on BuildContext {
  PocketThemeTokens get tokens =>
      Theme.of(this).extension<PocketThemeTokens>() ??
      PocketThemeTokens.resolve(PocketPalette.emerald, true);
}
