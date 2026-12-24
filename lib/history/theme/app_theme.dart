import 'package:flutter/material.dart';
import '../models/history_item.dart';

@immutable
class ToolColorTokens {
  final Color badgeBg;
  final Color badgeText;
  final Color badgeBorder;
  final Color iconBg;
  final Color iconColor;
  final Color accentText;
  final Color pillActiveBg;
  final Color pillActiveText;
  final Color pillShadow;

  const ToolColorTokens({
    required this.badgeBg,
    required this.badgeText,
    required this.badgeBorder,
    required this.iconBg,
    required this.iconColor,
    required this.accentText,
    required this.pillActiveBg,
    required this.pillActiveText,
    required this.pillShadow,
  });

  static ToolColorTokens forType(HistoryToolType type, bool isDark) {
    switch (type) {
      case HistoryToolType.calculator:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFF3B82F6).withOpacity(0.15)
              : const Color(0xFFEFF6FF),
          badgeText:
              isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          badgeBorder: isDark
              ? const Color(0xFF3B82F6).withOpacity(0.22)
              : const Color(0xFFBFDBFE).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFF3B82F6).withOpacity(0.20)
              : const Color(0xFFDBEAFE),
          iconColor:
              isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          accentText:
              isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          pillActiveBg: const Color(0xFF2563EB),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFF3B82F6).withOpacity(0.32),
        );

      case HistoryToolType.converter:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFF10B981).withOpacity(0.15)
              : const Color(0xFFECFDF5),
          badgeText:
              isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          badgeBorder: isDark
              ? const Color(0xFF10B981).withOpacity(0.22)
              : const Color(0xFFA7F3D0).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFF10B981).withOpacity(0.20)
              : const Color(0xFFD1FAE5),
          iconColor:
              isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          accentText:
              isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          pillActiveBg: const Color(0xFF059669),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFF10B981).withOpacity(0.32),
        );

      case HistoryToolType.timer:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFFF59E0B).withOpacity(0.15)
              : const Color(0xFFFFFBEB),
          badgeText:
              isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          badgeBorder: isDark
              ? const Color(0xFFF59E0B).withOpacity(0.22)
              : const Color(0xFFFDE68A).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFFF59E0B).withOpacity(0.20)
              : const Color(0xFFFEF3C7),
          iconColor:
              isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          accentText:
              isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          pillActiveBg: const Color(0xFFF59E0B),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFFF59E0B).withOpacity(0.32),
        );

      case HistoryToolType.stopwatch:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFFF43F5E).withOpacity(0.15)
              : const Color(0xFFFFF1F2),
          badgeText:
              isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          badgeBorder: isDark
              ? const Color(0xFFF43F5E).withOpacity(0.22)
              : const Color(0xFFFECDD3).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFFF43F5E).withOpacity(0.20)
              : const Color(0xFFFFE4E6),
          iconColor:
              isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          accentText:
              isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          pillActiveBg: const Color(0xFFE11D48),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFFF43F5E).withOpacity(0.32),
        );

      case HistoryToolType.datecalc:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFF8B5CF6).withOpacity(0.15)
              : const Color(0xFFF5F3FF),
          badgeText:
              isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          badgeBorder: isDark
              ? const Color(0xFF8B5CF6).withOpacity(0.22)
              : const Color(0xFFDDD6FE).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFF8B5CF6).withOpacity(0.20)
              : const Color(0xFFEDE9FE),
          iconColor:
              isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          accentText:
              isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          pillActiveBg: const Color(0xFF7C3AED),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFF8B5CF6).withOpacity(0.32),
        );

      case HistoryToolType.qrcode:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFF06B6D4).withOpacity(0.15)
              : const Color(0xFFECFEFF),
          badgeText:
              isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          badgeBorder: isDark
              ? const Color(0xFF06B6D4).withOpacity(0.22)
              : const Color(0xFFA5F3FC).withOpacity(0.75),
          iconBg: isDark
              ? const Color(0xFF06B6D4).withOpacity(0.20)
              : const Color(0xFFCFFAFE),
          iconColor:
              isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          accentText:
              isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          pillActiveBg: const Color(0xFF0891B2),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFF06B6D4).withOpacity(0.32),
        );

      case 'all':
      default:
        return ToolColorTokens(
          badgeBg: isDark
              ? const Color(0xFF6366F1).withOpacity(0.20)
              : const Color(0xFFE0E7FF),
          badgeText:
              isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA),
          badgeBorder: Colors.transparent,
          iconBg: isDark
              ? const Color(0xFF6366F1).withOpacity(0.20)
              : const Color(0xFFE0E7FF),
          iconColor:
              isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA),
          accentText:
              isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA),
          pillActiveBg: const Color(0xFF4F46E5),
          pillActiveText: Colors.white,
          pillShadow: const Color(0xFF6366F1).withOpacity(0.32),
        );
    }
  }
}

@immutable
class AppThemeTokens {
  final bool isDark;
  final List<Color> outerBackdropGradient;
  final Color deviceBg;
  final Color deviceBezel;
  final Color deviceShadow;
  final Color statusBarText;
  final Color headerBg;
  final Color headerBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color surfaceCard;
  final Color surfaceCardHover;
  final Color surfaceSubtle;
  final Color borderSubtle;
  final Color borderHover;
  final Color countBadgeBg;
  final Color countBadgeText;
  final Color pillInactiveBg;
  final Color pillInactiveText;
  final Color pillCountInactiveBg;
  final Color pillCountInactiveText;
  final Color inputBg;
  final Color inputBorder;
  final Color inputPlaceholder;
  final Color homeIndicator;
  final Color toastBg;
  final Color toastBorder;
  final Color modalSurface;
  final Color modalBorder;

  const AppThemeTokens({
    required this.isDark,
    required this.outerBackdropGradient,
    required this.deviceBg,
    required this.deviceBezel,
    required this.deviceShadow,
    required this.statusBarText,
    required this.headerBg,
    required this.headerBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.surfaceCard,
    required this.surfaceCardHover,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.borderHover,
    required this.countBadgeBg,
    required this.countBadgeText,
    required this.pillInactiveBg,
    required this.pillInactiveText,
    required this.pillCountInactiveBg,
    required this.pillCountInactiveText,
    required this.inputBg,
    required this.inputBorder,
    required this.inputPlaceholder,
    required this.homeIndicator,
    required this.toastBg,
    required this.toastBorder,
    required this.modalSurface,
    required this.modalBorder,
  });

  static const AppThemeTokens light = AppThemeTokens(
    isDark: false,
    outerBackdropGradient: [
      Color(0xFFE2E8F0),
      Color(0xFFEEF2FF),
      Color(0xFFE2E8F0),
    ],
    deviceBg: Color(0xFFF8FAFC),
    deviceBezel: Color(0xFFFFFFFF),
    deviceShadow: Color(0x6694A3B8),
    statusBarText: Color(0xFF64748B),
    headerBg: Color(0xD9F8FAFC),
    headerBorder: Color(0xB3E2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceCardHover: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF1F5F9),
    borderSubtle: Color(0xCCE2E8F0),
    borderHover: Color(0xFFC7D2FE),
    countBadgeBg: Color(0xFFE0E7FF),
    countBadgeText: Color(0xFF4338CA),
    pillInactiveBg: Color(0xFFFFFFFF),
    pillInactiveText: Color(0xFF475569),
    pillCountInactiveBg: Color(0xFFF1F5F9),
    pillCountInactiveText: Color(0xFF64748B),
    inputBg: Color(0xFFFFFFFF),
    inputBorder: Color(0xFFE2E8F0),
    inputPlaceholder: Color(0xFF94A3B8),
    homeIndicator: Color(0xFFCBD5E1),
    toastBg: Color(0xF20F172A),
    toastBorder: Color(0xFF1E293B),
    modalSurface: Color(0xFFFFFFFF),
    modalBorder: Color(0xFFE2E8F0),
  );

  static const AppThemeTokens dark = AppThemeTokens(
    isDark: true,
    outerBackdropGradient: [
      Color(0xFF020617),
      Color(0xFF0F172A),
      Color(0xFF1E1B4B),
    ],
    deviceBg: Color(0xFF020617),
    deviceBezel: Color(0xE61E293B),
    deviceShadow: Color(0xB3000000),
    statusBarText: Color(0xFF94A3B8),
    headerBg: Color(0xD9020617),
    headerBorder: Color(0xB31E293B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF64748B),
    surfaceCard: Color(0xD90F172A),
    surfaceCardHover: Color(0xFF0F172A),
    surfaceSubtle: Color(0xCC0F172A),
    borderSubtle: Color(0xE61E293B),
    borderHover: Color(0xFF334155),
    countBadgeBg: Color(0x336366F1),
    countBadgeText: Color(0xFFA5B4FC),
    pillInactiveBg: Color(0xE60F172A),
    pillInactiveText: Color(0xFFCBD5E1),
    pillCountInactiveBg: Color(0xFF1E293B),
    pillCountInactiveText: Color(0xFF94A3B8),
    inputBg: Color(0xE60F172A),
    inputBorder: Color(0xFF1E293B),
    inputPlaceholder: Color(0xFF64748B),
    homeIndicator: Color(0xFF1E293B),
    toastBg: Color(0xF21E293B),
    toastBorder: Color(0xFF334155),
    modalSurface: Color(0xFF0F172A),
    modalBorder: Color(0xFF1E293B),
  );
}
