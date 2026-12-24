import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/apna_khata_models.dart';
const String kKhataStorageKey = 'apna_khata_pro_state_v2';
const Duration kThemeTransitionDuration = Duration(milliseconds: 260);
const Duration kSurfaceTransitionDuration = Duration(milliseconds: 300);
const Duration kToastDuration = Duration(milliseconds: 2800);
class KhataFormatters {
  static String twoDigits(int n) => n.toString().padLeft(2, '0');

  static String todayIso() {
    final now = DateTime.now();
    return '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)}';
  }

  static String daysAheadIso(int days) {
    final dt = DateTime.now().add(Duration(days: days));
    return '${dt.year}-${twoDigits(dt.month)}-${twoDigits(dt.day)}';
  }

  static String nowTimeFormatted() {
    final now = DateTime.now();
    final hour24 = now.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '${twoDigits(hour12)}:${twoDigits(now.minute)} $period';
  }

  static String formatInr(double amount, {bool showSign = false}) {
    final isNeg = amount < 0;
    final absVal = amount.abs();
    final whole = absVal % 1 == 0;
    final fixed = whole ? absVal.round().toString() : absVal.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : null;

    String grouped;
    if (intPart.length <= 3) {
      grouped = intPart;
    } else {
      final last3 = intPart.substring(intPart.length - 3);
      var rest = intPart.substring(0, intPart.length - 3);
      final chunks = <String>[];
      while (rest.length > 2) {
        chunks.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) chunks.insert(0, rest);
      grouped = '${chunks.join(',')},$last3';
    }

    final numberStr = decPart != null ? '$grouped.$decPart' : grouped;
    if (showSign && amount != 0) {
      return '${amount > 0 ? '+' : '-'}₹$numberStr';
    }
    return '${isNeg ? '-' : ''}₹$numberStr';
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static DateTime? parseIsoDate(String? iso) {
    if (iso == null || iso.trim().isEmpty) return null;
    final parts = iso.trim().split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static String formatShortDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = parseIsoDate(iso);
    if (dt == null) return iso;
    return '${twoDigits(dt.day)} ${_months[dt.month - 1]}';
  }

  static int? daysDiffFromToday(String? iso) {
    final dt = parseIsoDate(iso);
    if (dt == null) return null;
    final now = DateTime.now();
    final targetMidnight = DateTime(dt.year, dt.month, dt.day);
    final todayMidnight = DateTime(now.year, now.month, now.day);
    return targetMidnight.difference(todayMidnight).inDays;
  }

  static String csvEscape(String raw) {
    final safe = raw.replaceAll('"', '""');
    return '"$safe"';
  }
}

// ============================================================================
// DESIGN TOKENS (EMERALD LIGHT & EMERALD DARK)
// ============================================================================

class KhataThemeTokens {
  final KhataThemeMode mode;
  final bool isDark;
  final Color outerBackground;
  final Color shellBackground;
  final Color headerBackground;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color inputBackground;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentPrimary;
  final Color accentHover;
  final Color accentSoftBg;
  final Color accentSoftText;
  final Color onAccent;
  final Color positiveText;
  final Color negativeText;
  final Color negativeSoftBg;
  final Color negativeSoftText;
  final Color warningText;
  final Color warningSoftBg;
  final Color warningSoftText;
  final Color amberBadgeBg;
  final Color amberBadgeText;

  const KhataThemeTokens._({
    required this.mode,
    required this.isDark,
    required this.outerBackground,
    required this.shellBackground,
    required this.headerBackground,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.inputBackground,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentPrimary,
    required this.accentHover,
    required this.accentSoftBg,
    required this.accentSoftText,
    required this.onAccent,
    required this.positiveText,
    required this.negativeText,
    required this.negativeSoftBg,
    required this.negativeSoftText,
    required this.warningText,
    required this.warningSoftBg,
    required this.warningSoftText,
    required this.amberBadgeBg,
    required this.amberBadgeText,
  });

  factory KhataThemeTokens.fromMode(KhataThemeMode mode) {
    if (mode == KhataThemeMode.emeraldDark) {
      return const KhataThemeTokens._(
        mode: KhataThemeMode.emeraldDark,
        isDark: true,
        outerBackground: Color(0xFF03140E),
        shellBackground: Color(0xFF06281E),
        headerBackground: Color(0xFF073125),
        surfaceCard: Color(0xFF09382B),
        surfaceElevated: Color(0xFF0D4233),
        surfaceMuted: Color(0xFF051F17),
        inputBackground: Color(0xFF051F17),
        borderSubtle: Color(0xFF134E3C),
        borderStrong: Color(0xFF1D6B53),
        textPrimary: Color(0xFFECFDF5),
        textSecondary: Color(0xFFA7F3D0),
        textMuted: Color(0xFF6EE7B7),
        accentPrimary: Color(0xFF059669),
        accentHover: Color(0xFF047857),
        accentSoftBg: Color(0xFF0D4233),
        accentSoftText: Color(0xFFA7F3D0),
        onAccent: Color(0xFFFFFFFF),
        positiveText: Color(0xFF10B981),
        negativeText: Color(0xFFF43F5E),
        negativeSoftBg: Color(0xFF4C0519),
        negativeSoftText: Color(0xFFFDA4AF),
        warningText: Color(0xFFFBBF24),
        warningSoftBg: Color(0xFF451A03),
        warningSoftText: Color(0xFFFCD34D),
        amberBadgeBg: Color(0xFF451A03),
        amberBadgeText: Color(0xFFFCD34D),
      );
    }

    return const KhataThemeTokens._(
      mode: KhataThemeMode.emeraldLight,
      isDark: false,
      outerBackground: Color(0xFFF0FDF4),
      shellBackground: Color(0xFFFFFFFF),
      headerBackground: Color(0xFFFFFFFF),
      surfaceCard: Color(0xFFFFFFFF),
      surfaceElevated: Color(0xFFF0FDF4),
      surfaceMuted: Color(0xFFDCFCE7),
      inputBackground: Color(0xFFFFFFFF),
      borderSubtle: Color(0xFFD1FAE5),
      borderStrong: Color(0xFFA7F3D0),
      textPrimary: Color(0xFF022C22),
      textSecondary: Color(0xFF065F46),
      textMuted: Color(0xFF047857),
      accentPrimary: Color(0xFF059669),
      accentHover: Color(0xFF047857),
      accentSoftBg: Color(0xFFECFDF5),
      accentSoftText: Color(0xFF065F46),
      onAccent: Color(0xFFFFFFFF),
      positiveText: Color(0xFF059669),
      negativeText: Color(0xFFE11D48),
      negativeSoftBg: Color(0xFFFFE4E6),
      negativeSoftText: Color(0xFFBE123C),
      warningText: Color(0xFFD97706),
      warningSoftBg: Color(0xFFFEF3C7),
      warningSoftText: Color(0xFF92400E),
      amberBadgeBg: Color(0xFFFEF3C7),
      amberBadgeText: Color(0xFF92400E),
    );
  }

  ThemeData toMaterialTheme() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: outerBackground,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accentPrimary,
        onPrimary: onAccent,
        secondary: accentSoftText,
        onSecondary: shellBackground,
        error: negativeText,
        onError: Colors.white,
        surface: shellBackground,
        onSurface: textPrimary,
      ),
      fontFamily: 'Roboto',
    );
  }
}

// ============================================================================
// SAFE NON-BLOCKING SOUND & HAPTIC HELPER
// ============================================================================

class KhataFeedback {
  static Future<void> tapSelection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> tapLight() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> success() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> warningOrDelete() async {
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {
      try {
        await HapticFeedback.vibrate();
      } catch (_) {}
    }
  }
}

// ============================================================================
// UNIVERSAL ICON RESOLVER (LUCIDE FIRST + FALLBACK)
// ============================================================================

