import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Enums & Domain Models ---
enum AppMode { addsub, difference, age, schedules }

enum OperationType { add, sub }

enum DateDisplayFormat { dmy, mdy, ymd }

enum WeekendRule { satSun, sunOnly }

enum MonthEndRule { clamp, overflow }

enum ColorThemeKey { emerald, rose, amber, navy, stealth }

enum AppearanceMode { light, dark }

enum SchedulesSubTab { milestones, recurring }

enum RecurSubTab { recurring, countdown }

enum RecurringRuleType { weekly, biweekly, monthly, monthEnd, firstMonday }

enum AppIconName {
  calendar,
  plusMinus,
  diff,
  plan,
  plus,
  minus,
  copy,
  reset,
  swap,
  briefcase,
  history,
  chain,
  bookmark,
  cake,
  trash,
  check,
  download,
  close,
  arrowLeft,
  sparkles,
  share,
  chevronLeft,
  chevronRight,
  eye,
  users,
  sliders,
  moreHorizontal,
}

class HolidayItem {
  final String id;
  final String date; // YYYY-MM-DD
  final String name;
  final String region;
  final bool enabled;

  const HolidayItem({
    required this.id,
    required this.date,
    required this.name,
    required this.region,
    required this.enabled,
  });

  HolidayItem copyWith({
    String? id,
    String? date,
    String? name,
    String? region,
    bool? enabled,
  }) {
    return HolidayItem(
      id: id ?? this.id,
      date: date ?? this.date,
      name: name ?? this.name,
      region: region ?? this.region,
      enabled: enabled ?? this.enabled,
    );
  }
}

class MilestoneItem {
  final String id;
  final String title;
  final int offsetDays;
  final bool completed;

  const MilestoneItem({
    required this.id,
    required this.title,
    required this.offsetDays,
    required this.completed,
  });

  MilestoneItem copyWith({
    String? id,
    String? title,
    int? offsetDays,
    bool? completed,
  }) {
    return MilestoneItem(
      id: id ?? this.id,
      title: title ?? this.title,
      offsetDays: offsetDays ?? this.offsetDays,
      completed: completed ?? this.completed,
    );
  }
}

class ComputedMilestone {
  final MilestoneItem item;
  final DateTime targetDate;
  final String iso;
  final String formatted;
  final String weekdayShort;

  const ComputedMilestone({
    required this.item,
    required this.targetDate,
    required this.iso,
    required this.formatted,
    required this.weekdayShort,
  });
}

class PinnedEventItem {
  final String id;
  final String title;
  final String date; // YYYY-MM-DD

  const PinnedEventItem({
    required this.id,
    required this.title,
    required this.date,
  });
}

class RecurringOccurrence {
  final int index;
  final String iso;
  final DateTime dateObj;
  final String formatted;
  final String numeric;
  final String weekday;
  final String isoWeek;

  const RecurringOccurrence({
    required this.index,
    required this.iso,
    required this.dateObj,
    required this.formatted,
    required this.numeric,
    required this.weekday,
    required this.isoWeek,
  });
}

class BatchStepItem {
  final int step;
  final String deltaLabel;
  final String numeric;
  final String weekday;
  final String isoWeek;

  const BatchStepItem({
    required this.step,
    required this.deltaLabel,
    required this.numeric,
    required this.weekday,
    required this.isoWeek,
  });
}

class HistoryEntry {
  final String id;
  final AppMode mode;
  final String title;
  final String subtitle;
  final Map<String, dynamic> payload;

  const HistoryEntry({
    required this.id,
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.payload,
  });
}

class OffsetPreset {
  final String label;
  final int years;
  final int months;
  final int weeks;
  final int days;

  const OffsetPreset({
    required this.label,
    this.years = 0,
    this.months = 0,
    this.weeks = 0,
    this.days = 0,
  });
}

class TimeZoneSpec {
  final String id;
  final String label;
  final int offsetMinutes;

  const TimeZoneSpec({
    required this.id,
    required this.label,
    required this.offsetMinutes,
  });
}

class DateMetadata {
  final String isoWeek;
  final String dayOfYear;
  final String quarter;
  final bool isLeapYear;

  const DateMetadata({
    required this.isoWeek,
    required this.dayOfYear,
    required this.quarter,
    required this.isLeapYear,
  });
}

class AddSubComputation {
  final DateTime date;
  final String iso;
  final String formatted;
  final String numericFormatted;
  final String weekday;
  final DateMetadata metadata;
  final String summaryLine;

  const AddSubComputation({
    required this.date,
    required this.iso,
    required this.formatted,
    required this.numericFormatted,
    required this.weekday,
    required this.metadata,
    required this.summaryLine,
  });
}

class CalendarDiffBreakdown {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;

  const CalendarDiffBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
  });
}

class DiffComputation {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;
  final int businessDays;
  final int nonWorkingDays;
  final Map<int, int> weekdayCounts;
  final DateMetadata endMeta;

  const DiffComputation({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
    required this.businessDays,
    required this.nonWorkingDays,
    required this.weekdayCounts,
    required this.endMeta,
  });
}

class AgeComputation {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int remWeekDays;
  final bool isReverse;
  final bool isFutureBirth;
  final String zodiac;
  final String bornWeekday;
  final String nextBdayFormatted;
  final String nextBdayWeekday;
  final int daysUntilNextBday;
  final int yearProgressPct;
  final int safeTargetAge;
  final String milestoneFormatted;
  final String milestoneNumeric;
  final String milestoneWeekday;
  final int milestoneDiffDays;
  final CalendarDiffBreakdown gapBreakdown;
  final String olderLabel;

  const AgeComputation({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.remWeekDays,
    required this.isReverse,
    required this.isFutureBirth,
    required this.zodiac,
    required this.bornWeekday,
    required this.nextBdayFormatted,
    required this.nextBdayWeekday,
    required this.daysUntilNextBday,
    required this.yearProgressPct,
    required this.safeTargetAge,
    required this.milestoneFormatted,
    required this.milestoneNumeric,
    required this.milestoneWeekday,
    required this.milestoneDiffDays,
    required this.gapBreakdown,
    required this.olderLabel,
  });
}

class ParsedNaturalCommand {
  final AppMode mode;
  final String label;
  final String? startDate;
  final OperationType? operation;
  final int years;
  final int months;
  final int weeks;
  final int days;
  final bool excludeNonWorking;
  final String? diffStart;
  final String? diffEnd;
  final String? birthDate;
  final String? asOfDate;

  const ParsedNaturalCommand({
    required this.mode,
    required this.label,
    this.startDate,
    this.operation,
    this.years = 0,
    this.months = 0,
    this.weeks = 0,
    this.days = 0,
    this.excludeNonWorking = false,
    this.diffStart,
    this.diffEnd,
    this.birthDate,
    this.asOfDate,
  });
}

class HolidayPackData {
  final String label;
  final List<HolidayItem> items;

  const HolidayPackData({required this.label, required this.items});
}

class MilestoneTemplateData {
  final String label;
  final List<MilestoneItem> items;

  const MilestoneTemplateData({required this.label, required this.items});
}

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

// --- Pure Date & Calendar Calculation Engine ---
class DateCalcEngine {
  static const String todayIso = '2026-12-02';
  static const String todayHeaderBadge = 'WED · 02 DEC 2026 · IST';

  static const List<String> monthsFull = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const List<String> monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String weekdayFull(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
      default:
        return 'Sunday';
    }
  }

  static String weekdayShort(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
      default:
        return 'Sun';
    }
  }

  static const List<TimeZoneSpec> timeZoneOffsets = [
    TimeZoneSpec(id: 'IST', label: 'IST', offsetMinutes: 330),
    TimeZoneSpec(id: 'UTC', label: 'UTC', offsetMinutes: 0),
    TimeZoneSpec(id: 'EST', label: 'EST', offsetMinutes: -300),
    TimeZoneSpec(id: 'PST', label: 'PST', offsetMinutes: -480),
    TimeZoneSpec(id: 'JST', label: 'JST', offsetMinutes: 540),
  ];

  static const List<OffsetPreset> quickPresets = [
    OffsetPreset(label: '+1W', weeks: 1),
    OffsetPreset(label: '+2W', weeks: 2),
    OffsetPreset(label: '+11W', weeks: 11),
    OffsetPreset(label: '+30D', days: 30),
    OffsetPreset(label: '+90D', days: 90),
    OffsetPreset(label: '+1M', months: 1),
    OffsetPreset(label: '+1Y', years: 1),
  ];

  static const Map<String, HolidayPackData> holidayPacks = {
    'india': HolidayPackData(
      label: 'India 26/27',
      items: [
        HolidayItem(id: 'in-1', date: '2026-12-25', name: 'Christmas Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-2', date: '2027-01-01', name: "New Year's Day", region: 'India', enabled: true),
        HolidayItem(id: 'in-3', date: '2027-01-26', name: 'Republic Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-4', date: '2027-03-24', name: 'Holi', region: 'India', enabled: true),
        HolidayItem(id: 'in-5', date: '2027-08-15', name: 'Independence Day', region: 'India', enabled: true),
        HolidayItem(id: 'in-6', date: '2027-10-02', name: 'Gandhi Jayanti', region: 'India', enabled: true),
      ],
    ),
    'us': HolidayPackData(
      label: 'US Federal',
      items: [
        HolidayItem(id: 'us-1', date: '2026-12-25', name: 'Christmas Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-2', date: '2027-01-01', name: "New Year's Day", region: 'US', enabled: true),
        HolidayItem(id: 'us-3', date: '2027-01-18', name: 'MLK Jr. Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-4', date: '2027-02-15', name: "Presidents' Day", region: 'US', enabled: true),
        HolidayItem(id: 'us-5', date: '2027-05-31', name: 'Memorial Day', region: 'US', enabled: true),
        HolidayItem(id: 'us-6', date: '2027-07-05', name: 'Independence Day (Obs.)', region: 'US', enabled: true),
      ],
    ),
    'uk': HolidayPackData(
      label: 'UK Bank',
      items: [
        HolidayItem(id: 'uk-1', date: '2026-12-25', name: 'Christmas Day', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-2', date: '2026-12-28', name: 'Boxing Day (Sub)', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-3', date: '2027-01-01', name: "New Year's Day", region: 'UK', enabled: true),
        HolidayItem(id: 'uk-4', date: '2027-03-26', name: 'Good Friday', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-5', date: '2027-03-29', name: 'Easter Monday', region: 'UK', enabled: true),
        HolidayItem(id: 'uk-6', date: '2027-05-03', name: 'Early May Bank Holiday', region: 'UK', enabled: true),
      ],
    ),
    'sprint': HolidayPackData(
      label: 'Sprint Blackout',
      items: [
        HolidayItem(id: 'sp-1', date: '2026-12-18', name: 'Code Freeze Window', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-2', date: '2026-12-24', name: 'Year-End Release Freeze', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-3', date: '2026-12-25', name: 'Holiday Blackout', region: 'Sprint', enabled: true),
        HolidayItem(id: 'sp-4', date: '2027-01-01', name: 'New Year Freeze', region: 'Sprint', enabled: true),
      ],
    ),
  };

  static const Map<String, MilestoneTemplateData> milestoneTemplates = {
    'sprint': MilestoneTemplateData(
      label: '2-Wk Sprint',
      items: [
        MilestoneItem(id: 't-sp-1', title: 'Sprint Kickoff & Grooming', offsetDays: 1, completed: false),
        MilestoneItem(id: 't-sp-2', title: 'Core Build & PRs', offsetDays: 6, completed: false),
        MilestoneItem(id: 't-sp-3', title: 'QA Regression & Demo', offsetDays: 9, completed: false),
        MilestoneItem(id: 't-sp-4', title: 'Sprint Release & Retro', offsetDays: 10, completed: false),
      ],
    ),
    'plan306090': MilestoneTemplateData(
      label: '30-60-90 Plan',
      items: [
        MilestoneItem(id: 't-90-1', title: '30-Day Audit & Onboarding', offsetDays: 30, completed: false),
        MilestoneItem(id: 't-90-2', title: '60-Day Process Rollout', offsetDays: 60, completed: false),
        MilestoneItem(id: 't-90-3', title: '90-Day KPI Review', offsetDays: 90, completed: false),
      ],
    ),
    'launch': MilestoneTemplateData(
      label: 'Launch Checklist',
      items: [
        MilestoneItem(id: 't-ln-1', title: 'Asset & Copy Lock', offsetDays: 3, completed: false),
        MilestoneItem(id: 't-ln-2', title: 'Beta & Staging Sign-off', offsetDays: 7, completed: false),
        MilestoneItem(id: 't-ln-3', title: 'Public Go-Live', offsetDays: 10, completed: false),
        MilestoneItem(id: 't-ln-4', title: 'Post-Launch Metrics Check', offsetDays: 14, completed: false),
      ],
    ),
  };

  static const Map<String, int> _monthMap = {
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
  };

  static String ordinalSuffix(int day) {
    if (day > 3 && day < 21) return 'th';
    switch (day % 10) {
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

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime parseIsoDate(String? isoStr) {
    if (isoStr == null || isoStr.isEmpty) return DateTime(2026, 12, 2);
    final parts = isoStr.split('-');
    if (parts.length != 3) return DateTime(2026, 12, 2);
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return DateTime(2026, 12, 2);
    return DateTime(y, m, d);
  }

  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String shiftIsoDateByDays(String isoStr, int deltaDays) {
    final d = parseIsoDate(isoStr);
    return toIsoDate(DateTime(d.year, d.month, d.day + deltaDays));
  }

  static String formatDateByPref(String isoStr, DateDisplayFormat format) {
    final d = parseIsoDate(isoStr);
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    switch (format) {
      case DateDisplayFormat.mdy:
        return '$month-$day-$year';
      case DateDisplayFormat.ymd:
        return '$year-$month-$day';
      case DateDisplayFormat.dmy:
      default:
        return '$day-$month-$year';
    }
  }

  static String formatLongDateWithOrdinal(DateTime date) {
    final month = monthsFull[date.month - 1];
    final day = date.day;
    final year = date.year;
    return '$month $day${ordinalSuffix(day)}, $year';
  }

  static String formatShortSummaryDate(DateTime date) {
    return '${weekdayShort(date)}, ${monthsShort[date.month - 1]} ${date.day}, ${date.year}';
  }

  static bool checkLeapYear(int year) => (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static DateMetadata getDateMetadata(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day);
    final dayNum = utcDate.weekday;
    final thursday = utcDate.add(Duration(days: 4 - dayNum));
    final yearStart = DateTime.utc(thursday.year, 1, 1);
    final isoWeekNum = ((thursday.difference(yearStart).inDays + 1) / 7).ceil();

    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYearNum = dateOnly(date).difference(startOfYear).inDays + 1;
    final leap = checkLeapYear(date.year);
    final totalDaysInYear = leap ? 366 : 365;
    final quarter = ((date.month - 1) ~/ 3) + 1;

    return DateMetadata(
      isoWeek: 'W${isoWeekNum.toString().padLeft(2, '0')}',
      dayOfYear: '$dayOfYearNum/$totalDaysInYear',
      quarter: 'Q$quarter',
      isLeapYear: leap,
    );
  }

  static DateTime getNextWeekdayDate(DateTime date, int targetWeekday) {
    final d = dateOnly(date);
    var diff = (targetWeekday - d.weekday + 7) % 7;
    if (diff == 0) diff = 7;
    return DateTime(d.year, d.month, d.day + diff);
  }

  static DateTime getLastWeekdayOfMonth(DateTime date, int targetWeekday) {
    final lastDay = DateTime(date.year, date.month + 1, 0);
    final offset = (lastDay.weekday - targetWeekday + 7) % 7;
    return DateTime(lastDay.year, lastDay.month, lastDay.day - offset);
  }

  static DateTime getMonthEndDate(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  static Map<int, int> countSpecificWeekdaysBetween(
    DateTime startDate,
    DateTime endDate, {
    bool inclusive = false,
    List<int> targetWeekdays = const [DateTime.monday, DateTime.friday, DateTime.saturday, DateTime.sunday],
  }) {
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    final minDate = end.isAfter(start) || end.isAtSameMomentAs(start) ? start : end;
    final maxDate = end.isAfter(start) || end.isAtSameMomentAs(start) ? end : start;

    final counts = <int, int>{};
    for (final w in targetWeekdays) {
      counts[w] = 0;
    }

    var cursor = minDate;
    while (inclusive ? !cursor.isAfter(maxDate) : cursor.isBefore(maxDate)) {
      if (counts.containsKey(cursor.weekday)) {
        counts[cursor.weekday] = (counts[cursor.weekday] ?? 0) + 1;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return counts;
  }

  static String formatConvertedClock(int baseMinutesFromMidnightIST, int targetOffsetMin) {
    const istOffsetMin = 330;
    final diffFromIST = targetOffsetMin - istOffsetMin;
    var total = baseMinutesFromMidnightIST + diffFromIST;
    var dayShift = 0;
    while (total < 0) {
      total += 1440;
      dayShift -= 1;
    }
    while (total >= 1440) {
      total -= 1440;
      dayShift += 1;
    }
    final hh = (total ~/ 60).toString().padLeft(2, '0');
    final mm = (total % 60).toString().padLeft(2, '0');
    final shiftTag = dayShift > 0
        ? ' +${dayShift}d'
        : dayShift < 0
            ? ' ${dayShift}d'
            : '';
    return '$hh:$mm$shiftTag';
  }

  static String getZodiacSign(DateTime date) {
    final m = date.month;
    final d = date.day;
    if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return 'Aquarius';
    if ((m == 2 && d >= 19) || (m == 3 && d <= 20)) return 'Pisces';
    if ((m == 3 && d >= 21) || (m == 4 && d <= 19)) return 'Aries';
    if ((m == 4 && d >= 20) || (m == 5 && d <= 20)) return 'Taurus';
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 'Gemini';
    if ((m == 6 && d >= 21) || (m == 7 && d <= 22)) return 'Cancer';
    if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return 'Leo';
    if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return 'Virgo';
    if ((m == 9 && d >= 23) || (m == 10 && d <= 22)) return 'Libra';
    if ((m == 10 && d >= 23) || (m == 11 && d <= 21)) return 'Scorpio';
    if ((m == 11 && d >= 22) || (m == 12 && d <= 21)) return 'Sagittarius';
    return 'Capricorn';
  }

  static DateTime addMonthsClamped(DateTime date, int monthsDelta) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsDelta;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDaysInTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = math.min(date.day, maxDaysInTargetMonth);
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  static DateTime addMonthsWithRule(DateTime date, int monthsDelta, MonthEndRule rule) {
    if (rule == MonthEndRule.overflow) {
      return DateTime(date.year, date.month + monthsDelta, date.day);
    }
    return addMonthsClamped(date, monthsDelta);
  }

  static bool isNonWorkingDay(DateTime date, WeekendRule weekendRule, Set<String> holidaySet) {
    final isWknd = weekendRule == WeekendRule.sunOnly
        ? date.weekday == DateTime.sunday
        : (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday);
    if (isWknd) return true;
    if (holidaySet.contains(toIsoDate(date))) return true;
    return false;
  }

  static DateTime addBusinessDays(
    DateTime startDate,
    int businessDaysDelta,
    WeekendRule weekendRule,
    Set<String> holidaySet,
  ) {
    var result = dateOnly(startDate);
    if (businessDaysDelta == 0) return result;
    final step = businessDaysDelta > 0 ? 1 : -1;
    var remaining = businessDaysDelta.abs();
    var guard = 0;

    while (remaining > 0 && guard < 50000) {
      result = DateTime(result.year, result.month, result.day + step);
      if (!isNonWorkingDay(result, weekendRule, holidaySet)) {
        remaining--;
      }
      guard++;
    }
    return result;
  }

  static int countBusinessDaysBetween(
    DateTime startDate,
    DateTime endDate, {
    bool inclusive = false,
    WeekendRule weekendRule = WeekendRule.satSun,
    Set<String> holidaySet = const {},
  }) {
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    final isForward = !end.isBefore(start);
    final minDate = isForward ? start : end;
    final maxDate = isForward ? end : start;

    var count = 0;
    var cursor = minDate;
    while (inclusive ? !cursor.isAfter(maxDate) : cursor.isBefore(maxDate)) {
      if (!isNonWorkingDay(cursor, weekendRule, holidaySet)) {
        count++;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return count;
  }

  static CalendarDiffBreakdown getCalendarDiff(DateTime dateA, DateTime dateB, {bool inclusive = false}) {
    final d1 = dateOnly(dateA);
    final d2 = dateOnly(dateB);
    final isReverse = d2.isBefore(d1);

    final start = isReverse ? d2 : d1;
    var end = isReverse ? d1 : d2;
    if (inclusive) {
      end = DateTime(end.year, end.month, end.day + 1);
    }

    final totalDays = end.difference(start).inDays;
    final totalWeeks = totalDays ~/ 7;
    final remWeekDays = totalDays % 7;

    var years = end.year - start.year;
    var months = end.month - start.month;
    var days = end.day - start.day;

    if (days < 0) {
      months -= 1;
      final prevMonthLastDay = DateTime(end.year, end.month, 0).day;
      days += prevMonthLastDay;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return CalendarDiffBreakdown(
      years: years,
      months: months,
      days: days,
      totalDays: totalDays,
      totalWeeks: totalWeeks,
      remWeekDays: remWeekDays,
      isReverse: isReverse,
    );
  }

  static AddSubComputation computeAddSub({
    required String startIso,
    required OperationType operation,
    required int years,
    required int months,
    required int weeks,
    required int days,
    required bool excludeNonWorking,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
    required MonthEndRule monthEndRule,
  }) {
    final base = parseIsoDate(startIso);
    final sign = operation == OperationType.add ? 1 : -1;

    final totalMonthsDelta = sign * (years * 12 + months);
    final afterMonths = addMonthsWithRule(base, totalMonthsDelta, monthEndRule);
    final totalDaysOffset = sign * (weeks * 7 + days);

    final targetDate = excludeNonWorking
        ? addBusinessDays(afterMonths, totalDaysOffset, weekendRule, activeHolidaySet)
        : DateTime(afterMonths.year, afterMonths.month, afterMonths.day + totalDaysOffset);

    final calendarDiffDays = dateOnly(targetDate).difference(dateOnly(base)).inDays;
    final absCalendarDays = calendarDiffDays.abs();
    final directionWord = calendarDiffDays >= 0 ? 'after' : 'before';

    final String summaryLine;
    if (absCalendarDays == 0) {
      summaryLine = '0 days offset · Same as ${formatShortSummaryDate(base)}';
    } else if (excludeNonWorking) {
      final bizDelta = totalDaysOffset.abs();
      final bizPrefix = bizDelta > 0 ? '$bizDelta work day${bizDelta == 1 ? '' : 's'} · ' : '';
      summaryLine = '$bizPrefix$absCalendarDays cal. day${absCalendarDays == 1 ? '' : 's'} $directionWord start';
    } else {
      final rawWeeks = (absCalendarDays / 7).toStringAsFixed(1);
      final cleanWeeks = rawWeeks.endsWith('.0') ? rawWeeks.substring(0, rawWeeks.length - 2) : rawWeeks;
      final signPrefix = calendarDiffDays >= 0 ? '+' : '-';
      summaryLine = '$signPrefix$absCalendarDays days ($cleanWeeks wks) $directionWord ${formatShortSummaryDate(base)}';
    }

    final iso = toIsoDate(targetDate);
    return AddSubComputation(
      date: targetDate,
      iso: iso,
      formatted: formatLongDateWithOrdinal(targetDate),
      numericFormatted: formatDateByPref(iso, dateFormat),
      weekday: weekdayFull(targetDate),
      metadata: getDateMetadata(targetDate),
      summaryLine: summaryLine,
    );
  }

  static List<BatchStepItem> computeBatchSteps({
    required String startIso,
    required OperationType operation,
    required int stepInterval,
    required bool useWorkDays,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
  }) {
    final safeStep = stepInterval.clamp(1, 365);
    final sign = operation == OperationType.add ? 1 : -1;
    final base = parseIsoDate(startIso);

    return [1, 2, 3, 4].map((idx) {
      final delta = sign * idx * safeStep;
      final dObj = useWorkDays
          ? addBusinessDays(base, delta, weekendRule, activeHolidaySet)
          : DateTime(base.year, base.month, base.day + delta);
      final deltaPrefix = delta >= 0 ? '+' : '';
      return BatchStepItem(
        step: idx,
        deltaLabel: '$deltaPrefix$delta${useWorkDays ? 'w' : 'd'}',
        numeric: formatDateByPref(toIsoDate(dObj), dateFormat),
        weekday: weekdayShort(dObj).toUpperCase(),
        isoWeek: getDateMetadata(dObj).isoWeek,
      );
    }).toList();
  }

  static DiffComputation computeDifference({
    required String startIso,
    required String endIso,
    required bool includeEndDate,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
  }) {
    final s = parseIsoDate(startIso);
    final e = parseIsoDate(endIso);
    final breakdown = getCalendarDiff(s, e, inclusive: includeEndDate);
    final businessDays = countBusinessDaysBetween(
      s,
      e,
      inclusive: includeEndDate,
      weekendRule: weekendRule,
      holidaySet: activeHolidaySet,
    );
    final nonWorkingDays = math.max(0, breakdown.totalDays - businessDays);
    final weekdayCounts = countSpecificWeekdaysBetween(s, e, inclusive: includeEndDate);

    return DiffComputation(
      years: breakdown.years,
      months: breakdown.months,
      days: breakdown.days,
      totalDays: breakdown.totalDays,
      totalWeeks: breakdown.totalWeeks,
      remWeekDays: breakdown.remWeekDays,
      isReverse: breakdown.isReverse,
      businessDays: businessDays,
      nonWorkingDays: nonWorkingDays,
      weekdayCounts: weekdayCounts,
      endMeta: getDateMetadata(e),
    );
  }

  static AgeComputation computeAge({
    required String birthIso,
    required String asOfIso,
    required int targetAgeYears,
    required String secondBirthIso,
    required DateDisplayFormat dateFormat,
  }) {
    final dob = parseIsoDate(birthIso);
    final ref = parseIsoDate(asOfIso);
    final isFutureBirth = dateOnly(dob).isAfter(dateOnly(ref));
    final breakdown = getCalendarDiff(dob, ref, inclusive: false);

    var nextBdayYear = ref.year;
    var nextBday = DateTime(nextBdayYear, dob.month, dob.day);
    if (dob.month == 2 && dob.day == 29 && !checkLeapYear(nextBdayYear)) {
      nextBday = DateTime(nextBdayYear, 2, 28);
    }

    final refMidnight = dateOnly(ref);
    if (dateOnly(nextBday).isBefore(refMidnight)) {
      nextBdayYear += 1;
      nextBday = DateTime(nextBdayYear, dob.month, dob.day);
      if (dob.month == 2 && dob.day == 29 && !checkLeapYear(nextBdayYear)) {
        nextBday = DateTime(nextBdayYear, 2, 28);
      }
    }

    final daysUntilNextBday = dateOnly(nextBday).difference(refMidnight).inDays;
    final yearProgressPct = (((365 - daysUntilNextBday) / 365) * 100).round().clamp(0, 100);

    final safeTargetAge = targetAgeYears.clamp(1, 150);
    final milestoneDate = addMonthsClamped(dob, safeTargetAge * 12);
    final milestoneDiffDays = dateOnly(milestoneDate).difference(refMidnight).inDays;

    final dob2 = parseIsoDate(secondBirthIso);
    final gapBreakdown = getCalendarDiff(dob, dob2, inclusive: false);
    final String olderLabel;
    if (dateOnly(dob).isAtSameMomentAs(dateOnly(dob2))) {
      olderLabel = 'Same birthdate';
    } else if (dateOnly(dob).isBefore(dateOnly(dob2))) {
      olderLabel = 'Person A is older';
    } else {
      olderLabel = 'Person B is older';
    }

    return AgeComputation(
      years: breakdown.years,
      months: breakdown.months,
      days: breakdown.days,
      totalDays: breakdown.totalDays,
      totalWeeks: breakdown.totalWeeks,
      remWeekDays: breakdown.remWeekDays,
      isReverse: breakdown.isReverse,
      isFutureBirth: isFutureBirth,
      zodiac: getZodiacSign(dob),
      bornWeekday: weekdayFull(dob),
      nextBdayFormatted: formatLongDateWithOrdinal(nextBday),
      nextBdayWeekday: weekdayFull(nextBday),
      daysUntilNextBday: daysUntilNextBday,
      yearProgressPct: yearProgressPct,
      safeTargetAge: safeTargetAge,
      milestoneFormatted: formatLongDateWithOrdinal(milestoneDate),
      milestoneNumeric: formatDateByPref(toIsoDate(milestoneDate), dateFormat),
      milestoneWeekday: weekdayShort(milestoneDate),
      milestoneDiffDays: milestoneDiffDays,
      gapBreakdown: gapBreakdown,
      olderLabel: olderLabel,
    );
  }

  static List<ComputedMilestone> computeMilestones({
    required String anchorIso,
    required List<MilestoneItem> milestones,
    required bool useBusinessDays,
    required WeekendRule weekendRule,
    required Set<String> activeHolidaySet,
    required DateDisplayFormat dateFormat,
  }) {
    final base = parseIsoDate(anchorIso);
    return milestones.map((m) {
      final target = useBusinessDays
          ? addBusinessDays(base, m.offsetDays, weekendRule, activeHolidaySet)
          : DateTime(base.year, base.month, base.day + m.offsetDays);
      final iso = toIsoDate(target);
      return ComputedMilestone(
        item: m,
        targetDate: target,
        iso: iso,
        formatted: formatDateByPref(iso, dateFormat),
        weekdayShort: weekdayShort(target).toUpperCase(),
      );
    }).toList();
  }

  static List<RecurringOccurrence> computeRecurringSeries({
    required String startIso,
    required RecurringRuleType rule,
    required int count,
    required DateDisplayFormat dateFormat,
  }) {
    final start = parseIsoDate(startIso);
    final items = <RecurringOccurrence>[];

    for (var i = 0; i < count; i++) {
      final DateTime d;
      switch (rule) {
        case RecurringRuleType.weekly:
          d = DateTime(start.year, start.month, start.day + i * 7);
          break;
        case RecurringRuleType.biweekly:
          d = DateTime(start.year, start.month, start.day + i * 14);
          break;
        case RecurringRuleType.monthly:
          d = addMonthsClamped(start, i);
          break;
        case RecurringRuleType.monthEnd:
          d = DateTime(start.year, start.month + i + 1, 0);
          break;
        case RecurringRuleType.firstMonday:
          final monthBase = DateTime(start.year, start.month + i, 1);
          final offsetToMonday = monthBase.weekday == DateTime.monday
              ? 0
              : (DateTime.monday - monthBase.weekday + 7) % 7;
          d = DateTime(monthBase.year, monthBase.month, 1 + offsetToMonday);
          break;
      }

      final iso = toIsoDate(d);
      items.add(
        RecurringOccurrence(
          index: i + 1,
          iso: iso,
          dateObj: d,
          formatted: formatLongDateWithOrdinal(d),
          numeric: formatDateByPref(iso, dateFormat),
          weekday: weekdayShort(d).toUpperCase(),
          isoWeek: getDateMetadata(d).isoWeek,
        ),
      );
    }

    return items;
  }

  static String? parseDateToken(String? token, String todayIso) {
    if (token == null) return null;
    final clean = token.trim().toLowerCase();
    if (clean.isEmpty) return null;
    if (clean == 'today' || clean == 'now') return todayIso;
    if (clean == 'tomorrow') return shiftIsoDateByDays(todayIso, 1);
    if (clean == 'yesterday') return shiftIsoDateByDays(todayIso, -1);

    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(clean);
    if (isoMatch != null) {
      return '${isoMatch.group(1)!}-${isoMatch.group(2)!.padLeft(2, '0')}-${isoMatch.group(3)!.padLeft(2, '0')}';
    }

    final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(clean);
    if (dmyMatch != null) {
      return '${dmyMatch.group(3)!}-${dmyMatch.group(2)!.padLeft(2, '0')}-${dmyMatch.group(1)!.padLeft(2, '0')}';
    }

    final dMonYMatch = RegExp(r'^(\d{1,2})\s+([a-z]+)\s+(\d{4})$').firstMatch(clean);
    if (dMonYMatch != null) {
      final mNum = _monthMap[dMonYMatch.group(2)!];
      if (mNum != null) {
        return '${dMonYMatch.group(3)!}-${mNum.toString().padLeft(2, '0')}-${dMonYMatch.group(1)!.padLeft(2, '0')}';
      }
    }

    final monDYMatch = RegExp(r'^([a-z]+)\s+(\d{1,2}),?\s+(\d{4})$').firstMatch(clean);
    if (monDYMatch != null) {
      final mNum = _monthMap[monDYMatch.group(1)!];
      if (mNum != null) {
        return '${monDYMatch.group(3)!}-${mNum.toString().padLeft(2, '0')}-${monDYMatch.group(2)!.padLeft(2, '0')}';
      }
    }

    return null;
  }

  static ParsedNaturalCommand? parseNaturalQuery(String rawQuery, String todayIso) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return null;

    final ageMatch = RegExp(r'^(?:age\s+(?:from|since|for)?|born\s+(?:on)?)\s*(.+)$').firstMatch(q);
    if (ageMatch != null) {
      final dob = parseDateToken(ageMatch.group(1), todayIso);
      if (dob != null) {
        return ParsedNaturalCommand(
          mode: AppMode.age,
          birthDate: dob,
          asOfDate: todayIso,
          label: 'Age from $dob',
        );
      }
    }

    final untilMatch = RegExp(r'^(?:days\s+until|until|to)\s+(.+)$').firstMatch(q);
    if (untilMatch != null) {
      final target = parseDateToken(untilMatch.group(1), todayIso);
      if (target != null) {
        return ParsedNaturalCommand(
          mode: AppMode.difference,
          diffStart: todayIso,
          diffEnd: target,
          label: 'Days until $target',
        );
      }
    }

    final betweenMatch = RegExp(r'^(?:diff|difference|between)\s+(.+?)\s+(?:and|to|-)\s+(.+)$').firstMatch(q);
    if (betweenMatch != null) {
      final d1 = parseDateToken(betweenMatch.group(1), todayIso);
      final d2 = parseDateToken(betweenMatch.group(2), todayIso);
      if (d1 != null && d2 != null) {
        return ParsedNaturalCommand(
          mode: AppMode.difference,
          diffStart: d1,
          diffEnd: d2,
          label: 'Diff $d1 → $d2',
        );
      }
    }

    final offsetMatch = RegExp(
      r'^([+-]?\d+)\s*(business\s+days?|work(?:ing)?\s+days?|days?|d|weeks?|w|months?|m|years?|y)(?:\s+(from|after|before|ago)\s*(.*))?$',
    ).firstMatch(q);
    if (offsetMatch != null) {
      final numToken = offsetMatch.group(1)!;
      final num = int.tryParse(numToken)?.abs() ?? 0;
      final unitRaw = offsetMatch.group(2)!;
      final dirRaw = offsetMatch.group(3) ?? (numToken.startsWith('-') ? 'before' : 'from');
      final anchorRaw = offsetMatch.group(4) ?? 'today';
      final anchorIso = parseDateToken(anchorRaw, todayIso) ?? todayIso;
      final isBiz = RegExp(r'business|work').hasMatch(unitRaw);
      final operation = (dirRaw == 'before' || dirRaw == 'ago') ? OperationType.sub : OperationType.add;

      var years = 0;
      var months = 0;
      var weeks = 0;
      var days = 0;
      if (unitRaw.startsWith('y')) {
        years = num;
      } else if (unitRaw.startsWith('m')) {
        months = num;
      } else if (unitRaw.startsWith('w')) {
        weeks = num;
      } else {
        days = num;
      }

      final opSymbol = operation == OperationType.add ? '+' : '-';
      final unitInitial = unitRaw.substring(0, 1).toUpperCase();
      final bizSuffix = isBiz ? ' (work)' : '';

      return ParsedNaturalCommand(
        mode: AppMode.addsub,
        startDate: anchorIso,
        operation: operation,
        years: years,
        months: months,
        weeks: weeks,
        days: days,
        excludeNonWorking: isBiz,
        label: '$opSymbol$num$unitInitial$bizSuffix',
      );
    }

    return null;
  }

  static String buildIcsContent({
    required String title,
    required DateTime dateObj,
    String description = '',
  }) {
    final y = dateObj.year.toString().padLeft(4, '0');
    final m = dateObj.month.toString().padLeft(2, '0');
    final d = dateObj.day.toString().padLeft(2, '0');

    final next = DateTime(dateObj.year, dateObj.month, dateObj.day + 1);
    final ny = next.year.toString().padLeft(4, '0');
    final nm = next.month.toString().padLeft(2, '0');
    final nd = next.day.toString().padLeft(2, '0');

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Date Calc Mobile App//EN',
      'BEGIN:VEVENT',
      'DTSTART;VALUE=DATE:$y$m$d',
      'DTEND;VALUE=DATE:$ny$nm$nd',
      'SUMMARY:$title',
      'DESCRIPTION:$description',
      'END:VEVENT',
      'END:VCALENDAR',
    ].join('\r\n');
  }
}

// --- App State Controller ---
class ToastBannerState {
  final int id;
  final String message;
  final VoidCallback? undoAction;

  const ToastBannerState({
    required this.id,
    required this.message,
    this.undoAction,
  });
}

class DateCalcController extends ChangeNotifier {
  static const String todayIso = DateCalcEngine.todayIso;
  static const String _storageKey = 'sutradhaar_date_calc_v1';
  bool _initialized = false;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        if (map['colorTheme'] is int) {
          final idx = (map['colorTheme'] as int).clamp(0, ColorThemeKey.values.length - 1);
          _colorTheme = ColorThemeKey.values[idx];
        }
        if (map['dateFormat'] is int) {
          final idx = (map['dateFormat'] as int).clamp(0, DateDisplayFormat.values.length - 1);
          _dateFormat = DateDisplayFormat.values[idx];
        }
        if (map['weekendRule'] is int) {
          final idx = (map['weekendRule'] as int).clamp(0, WeekendRule.values.length - 1);
          _weekendRule = WeekendRule.values[idx];
        }
        if (map['monthEndRule'] is int) {
          final idx = (map['monthEndRule'] as int).clamp(0, MonthEndRule.values.length - 1);
          _monthEndRule = MonthEndRule.values[idx];
        }
        if (map['startDate'] is String) _startDate = map['startDate'] as String;
        if (map['diffStart'] is String) _diffStart = map['diffStart'] as String;
        if (map['diffEnd'] is String) _diffEnd = map['diffEnd'] as String;
        if (map['birthDate'] is String) _birthDate = map['birthDate'] as String;
      }
    } catch (_) {}
    _initialized = true;
    super.notifyListeners();
  }

  Future<void> _saveLocal() async {
    if (!_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode({
        'colorTheme': _colorTheme.index,
        'dateFormat': _dateFormat.index,
        'weekendRule': _weekendRule.index,
        'monthEndRule': _monthEndRule.index,
        'startDate': _startDate,
        'diffStart': _diffStart,
        'diffEnd': _diffEnd,
        'birthDate': _birthDate,
      }));
    } catch (_) {}
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    unawaited(_saveLocal());
  }

  Timer? _toastTimer;
  int _toastCounter = 0;
  ToastBannerState? _toastState;

  AppMode _activeMode = AppMode.addsub;
  ColorThemeKey _colorTheme = ColorThemeKey.emerald;
  AppearanceMode _appearanceMode = AppearanceMode.light;

  String _nlQuery = '';
  bool _showCalendarPreview = false;
  bool _showTzStrip = false;
  int _tzAnchorMinutesIST = 9 * 60;
  bool _showBatchGenerator = false;
  int _batchStepInterval = 10;
  bool _batchUseWorkDays = true;
  bool _moreActionsOpen = false;
  bool _showYearsDial = false;

  DateDisplayFormat _dateFormat = DateDisplayFormat.dmy;
  WeekendRule _weekendRule = WeekendRule.satSun;
  MonthEndRule _monthEndRule = MonthEndRule.clamp;

  String _activePresetKey = 'india';
  final Map<String, List<HolidayItem>> _savedPresetMap = {
    'india': List<HolidayItem>.from(DateCalcEngine.holidayPacks['india']!.items),
    'us': List<HolidayItem>.from(DateCalcEngine.holidayPacks['us']!.items),
    'uk': List<HolidayItem>.from(DateCalcEngine.holidayPacks['uk']!.items),
    'sprint': List<HolidayItem>.from(DateCalcEngine.holidayPacks['sprint']!.items),
  };
  List<HolidayItem> _holidays = List<HolidayItem>.from(DateCalcEngine.holidayPacks['india']!.items);
  String _newHolidayDate = '2026-12-31';
  String _newHolidayName = '';
  String _newPresetLabel = '';

  String _startDate = todayIso;
  OperationType _operation = OperationType.add;
  int _years = 0;
  int _months = 0;
  int _weeks = 11;
  int _days = 0;
  bool _excludeNonWorking = false;

  String _diffStart = todayIso;
  String _diffEnd = '2027-02-10';
  bool _includeEndDate = false;

  String _birthDate = '1996-05-14';
  String _asOfDate = todayIso;
  int _targetAgeYears = 35;
  bool _compareAgeMode = false;
  String _secondBirthDate = '1999-09-22';

  SchedulesSubTab _schedulesSubTab = SchedulesSubTab.milestones;
  String _projectStart = todayIso;
  bool _milestonesUseBizDays = true;
  List<MilestoneItem> _milestones = const [
    MilestoneItem(id: 'm-1', title: 'Initial Spec & Draft', offsetDays: 3, completed: true),
    MilestoneItem(id: 'm-2', title: 'Design & Peer Review', offsetDays: 10, completed: false),
    MilestoneItem(id: 'm-3', title: 'QA & Final Sign-off', offsetDays: 16, completed: false),
    MilestoneItem(id: 'm-4', title: 'Production Release', offsetDays: 21, completed: false),
  ];
  String _newMilestoneTitle = '';
  int _newMilestoneOffset = 28;

  RecurSubTab _recurSubTab = RecurSubTab.recurring;
  String _recurStart = todayIso;
  RecurringRuleType _recurRule = RecurringRuleType.biweekly;
  int _recurCount = 5;

  List<PinnedEventItem> _pinnedEvents = const [
    PinnedEventItem(id: 'ev-1', title: 'Target Milestone Date', date: '2027-02-10'),
    PinnedEventItem(id: 'ev-2', title: 'New Year 2027', date: '2027-01-01'),
  ];
  String _newEventTitle = '';
  String _newEventDate = '2027-03-15';

  List<HistoryEntry> _recentHistory = const [
    HistoryEntry(
      id: 'init-1',
      mode: AppMode.addsub,
      title: 'February 17th, 2027',
      subtitle: '+11w from 02-12-2026',
      payload: {
        'startDate': todayIso,
        'operation': 'add',
        'years': 0,
        'months': 0,
        'weeks': 11,
        'days': 0,
        'excludeNonWorking': false,
      },
    ),
    HistoryEntry(
      id: 'init-2',
      mode: AppMode.difference,
      title: '70 Calendar Days',
      subtitle: '02-12-2026 → 10-02-2027',
      payload: {
        'diffStart': todayIso,
        'diffEnd': '2027-02-10',
        'includeEndDate': false,
      },
    ),
  ];

  ToastBannerState? get toastState => _toastState;
  AppMode get activeMode => _activeMode;
  ColorThemeKey get colorTheme => _colorTheme;
  AppearanceMode get appearanceMode => _appearanceMode;
  DateCalcColorTokens get tokens => DateCalcTheme.resolveTokens(_colorTheme, _appearanceMode);

  String get nlQuery => _nlQuery;
  bool get showCalendarPreview => _showCalendarPreview;
  bool get showTzStrip => _showTzStrip;
  int get tzAnchorMinutesIST => _tzAnchorMinutesIST;
  bool get showBatchGenerator => _showBatchGenerator;
  int get batchStepInterval => _batchStepInterval;
  bool get batchUseWorkDays => _batchUseWorkDays;
  bool get moreActionsOpen => _moreActionsOpen;
  bool get showYearsDial => _showYearsDial;

  DateDisplayFormat get dateFormat => _dateFormat;
  WeekendRule get weekendRule => _weekendRule;
  MonthEndRule get monthEndRule => _monthEndRule;

  String get activePresetKey => _activePresetKey;
  Map<String, List<HolidayItem>> get savedPresetMap => _savedPresetMap;
  List<HolidayItem> get holidays => _holidays;
  int get enabledHolidayCount => _holidays.where((h) => h.enabled).length;
  Set<String> get activeHolidaySet => _holidays.where((h) => h.enabled).map((h) => h.date).toSet();
  String get newHolidayDate => _newHolidayDate;
  String get newHolidayName => _newHolidayName;
  String get newPresetLabel => _newPresetLabel;

  String get startDate => _startDate;
  OperationType get operation => _operation;
  int get years => _years;
  int get months => _months;
  int get weeks => _weeks;
  int get days => _days;
  bool get hasNonZeroOffset => _years > 0 || _months > 0 || _weeks > 0 || _days > 0;
  bool get excludeNonWorking => _excludeNonWorking;

  String get diffStart => _diffStart;
  String get diffEnd => _diffEnd;
  bool get includeEndDate => _includeEndDate;

  String get birthDate => _birthDate;
  String get asOfDate => _asOfDate;
  int get targetAgeYears => _targetAgeYears;
  bool get compareAgeMode => _compareAgeMode;
  String get secondBirthDate => _secondBirthDate;

  SchedulesSubTab get schedulesSubTab => _schedulesSubTab;
  String get projectStart => _projectStart;
  bool get milestonesUseBizDays => _milestonesUseBizDays;
  List<MilestoneItem> get milestones => _milestones;
  String get newMilestoneTitle => _newMilestoneTitle;
  int get newMilestoneOffset => _newMilestoneOffset;

  RecurSubTab get recurSubTab => _recurSubTab;
  String get recurStart => _recurStart;
  RecurringRuleType get recurRule => _recurRule;
  int get recurCount => _recurCount;
  List<PinnedEventItem> get pinnedEvents => _pinnedEvents;
  String get newEventTitle => _newEventTitle;
  String get newEventDate => _newEventDate;

  List<HistoryEntry> get recentHistory => _recentHistory;

  AddSubComputation get addSubResult => DateCalcEngine.computeAddSub(
        startIso: _startDate,
        operation: _operation,
        years: _years,
        months: _months,
        weeks: _weeks,
        days: _days,
        excludeNonWorking: _excludeNonWorking,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
        monthEndRule: _monthEndRule,
      );

  List<BatchStepItem> get batchSchedule => DateCalcEngine.computeBatchSteps(
        startIso: _startDate,
        operation: _operation,
        stepInterval: _batchStepInterval,
        useWorkDays: _batchUseWorkDays,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
      );

  DiffComputation get diffResult => DateCalcEngine.computeDifference(
        startIso: _diffStart,
        endIso: _diffEnd,
        includeEndDate: _includeEndDate,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
      );

  AgeComputation get ageResult => DateCalcEngine.computeAge(
        birthIso: _birthDate,
        asOfIso: _asOfDate,
        targetAgeYears: _targetAgeYears,
        secondBirthIso: _secondBirthDate,
        dateFormat: _dateFormat,
      );

  List<ComputedMilestone> get computedMilestones => DateCalcEngine.computeMilestones(
        anchorIso: _projectStart,
        milestones: _milestones,
        useBusinessDays: _milestonesUseBizDays,
        weekendRule: _weekendRule,
        activeHolidaySet: activeHolidaySet,
        dateFormat: _dateFormat,
      );

  List<RecurringOccurrence> get recurringSchedule => DateCalcEngine.computeRecurringSeries(
        startIso: _recurStart,
        rule: _recurRule,
        count: _recurCount,
        dateFormat: _dateFormat,
      );

  void showToast(String message, {VoidCallback? undoAction}) {
    _toastTimer?.cancel();
    _toastCounter += 1;
    final currentId = _toastCounter;
    _toastState = ToastBannerState(id: currentId, message: message, undoAction: undoAction);
    notifyListeners();

    _toastTimer = Timer(const Duration(milliseconds: 3200), () {
      if (_toastState?.id == currentId) {
        _toastState = null;
        notifyListeners();
      }
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _toastState = null;
    notifyListeners();
  }

  void triggerUndo() {
    final cb = _toastState?.undoAction;
    dismissToast();
    if (cb != null) {
      FeedbackService.tapLight();
      cb();
    }
  }

  void setActiveMode(AppMode mode) {
    if (_activeMode == mode) return;
    FeedbackService.selection();
    _activeMode = mode;
    _moreActionsOpen = false;
    notifyListeners();
  }

  void setColorTheme(ColorThemeKey key) {
    FeedbackService.selection();
    _colorTheme = key;
    final label = DateCalcTheme.palettes[key]?.label ?? 'Theme';
    final modeLabel = _appearanceMode == AppearanceMode.dark ? 'dark' : 'light';
    showToast('Theme: $label ($modeLabel)');
    notifyListeners();
  }

  void setAppearanceMode(AppearanceMode mode) {
    if (_appearanceMode == mode) return;
    FeedbackService.selection();
    _appearanceMode = mode;
    notifyListeners();
  }

  void setNlQuery(String q) {
    _nlQuery = q;
    notifyListeners();
  }

  void submitNaturalQuery() {
    final parsed = DateCalcEngine.parseNaturalQuery(_nlQuery, todayIso);
    if (parsed == null) {
      FeedbackService.destructiveAlert();
      showToast('Try: "45 work days from today"');
      return;
    }

    FeedbackService.actionConfirm();
    _activeMode = parsed.mode;
    if (parsed.mode == AppMode.addsub) {
      if (parsed.startDate != null) _startDate = parsed.startDate!;
      if (parsed.operation != null) _operation = parsed.operation!;
      _years = parsed.years;
      if (parsed.years > 0) _showYearsDial = true;
      _months = parsed.months;
      _weeks = parsed.weeks;
      _days = parsed.days;
      _excludeNonWorking = parsed.excludeNonWorking;
    } else if (parsed.mode == AppMode.difference) {
      if (parsed.diffStart != null) _diffStart = parsed.diffStart!;
      if (parsed.diffEnd != null) _diffEnd = parsed.diffEnd!;
    } else if (parsed.mode == AppMode.age) {
      if (parsed.birthDate != null) _birthDate = parsed.birthDate!;
      if (parsed.asOfDate != null) _asOfDate = parsed.asOfDate!;
    }

    _nlQuery = '';
    showToast('Applied: ${parsed.label}');
    notifyListeners();
  }

  void toggleCalendarPreview() {
    FeedbackService.selection();
    _showCalendarPreview = !_showCalendarPreview;
    notifyListeners();
  }

  void toggleTzStrip() {
    FeedbackService.selection();
    _showTzStrip = !_showTzStrip;
    notifyListeners();
  }

  void setTzAnchorMinutesIST(int mins) {
    FeedbackService.selection();
    _tzAnchorMinutesIST = mins;
    notifyListeners();
  }

  void toggleBatchGenerator() {
    FeedbackService.selection();
    _showBatchGenerator = !_showBatchGenerator;
    notifyListeners();
  }

  void setBatchStepInterval(String raw) {
    final parsed = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 10;
    _batchStepInterval = parsed.clamp(1, 365);
    notifyListeners();
  }

  void toggleBatchUseWorkDays() {
    FeedbackService.selection();
    _batchUseWorkDays = !_batchUseWorkDays;
    notifyListeners();
  }

  void toggleMoreActions() {
    FeedbackService.selection();
    _moreActionsOpen = !_moreActionsOpen;
    notifyListeners();
  }

  void closeMoreActions() {
    if (_moreActionsOpen) {
      _moreActionsOpen = false;
      notifyListeners();
    }
  }

  void toggleYearsDial() {
    FeedbackService.selection();
    if (_showYearsDial) {
      _years = 0;
      _showYearsDial = false;
    } else {
      _showYearsDial = true;
    }
    notifyListeners();
  }

  void setDateFormat(DateDisplayFormat fmt) {
    FeedbackService.selection();
    _dateFormat = fmt;
    final label = fmt == DateDisplayFormat.mdy
        ? 'MM-DD-YYYY'
        : fmt == DateDisplayFormat.ymd
            ? 'YYYY-MM-DD'
            : 'DD-MM-YYYY';
    showToast('Format: $label');
    notifyListeners();
  }

  void setWeekendRule(WeekendRule rule) {
    FeedbackService.selection();
    _weekendRule = rule;
    notifyListeners();
  }

  void setMonthEndRule(MonthEndRule rule) {
    FeedbackService.selection();
    _monthEndRule = rule;
    notifyListeners();
  }

  void selectHolidayPack(String key) {
    final items = _savedPresetMap[key] ?? DateCalcEngine.holidayPacks[key]?.items;
    if (items == null) return;
    FeedbackService.actionConfirm();
    _activePresetKey = key;
    _holidays = List<HolidayItem>.from(items);
    final label = DateCalcEngine.holidayPacks[key]?.label ?? key;
    showToast('Loaded $label');
    notifyListeners();
  }

  void setNewHolidayDate(String iso) {
    _newHolidayDate = iso;
    notifyListeners();
  }

  void setNewHolidayName(String val) {
    _newHolidayName = val;
    notifyListeners();
  }

  void setNewPresetLabel(String val) {
    _newPresetLabel = val;
    notifyListeners();
  }

  void addCustomHoliday() {
    if (_newHolidayDate.isEmpty || _newHolidayName.trim().isEmpty) return;
    FeedbackService.actionConfirm();
    final created = HolidayItem(
      id: 'h-${DateTime.now().millisecondsSinceEpoch}',
      date: _newHolidayDate,
      name: _newHolidayName.trim(),
      region: 'Custom',
      enabled: true,
    );
    _holidays = [..._holidays, created];
    _savedPresetMap[_activePresetKey] = List<HolidayItem>.from(_holidays);
    _newHolidayName = '';
    showToast('Holiday added');
    notifyListeners();
  }

  void toggleHolidayEnabled(String id) {
    FeedbackService.selection();
    _holidays = _holidays.map((h) => h.id == id ? h.copyWith(enabled: !h.enabled) : h).toList();
    notifyListeners();
  }

  void removeHoliday(String id) {
    FeedbackService.destructiveAlert();
    _holidays = _holidays.where((h) => h.id != id).toList();
    notifyListeners();
  }

  void saveNamedPreset() {
    final clean = _newPresetLabel.trim();
    if (clean.isEmpty) return;
    FeedbackService.actionConfirm();
    final key = 'custom-${DateTime.now().millisecondsSinceEpoch}';
    _savedPresetMap[key] = List<HolidayItem>.from(_holidays);
    _activePresetKey = key;
    _newPresetLabel = '';
    showToast('Saved preset "$clean"');
    notifyListeners();
  }

  void setStartDate(String iso) {
    FeedbackService.selection();
    _startDate = iso;
    notifyListeners();
  }

  void setOperation(OperationType op) {
    FeedbackService.selection();
    _operation = op;
    notifyListeners();
  }

  void setYears(int v) {
    FeedbackService.tapLight();
    _years = v.clamp(0, 9999);
    notifyListeners();
  }

  void setMonths(int v) {
    FeedbackService.tapLight();
    _months = v.clamp(0, 9999);
    notifyListeners();
  }

  void setWeeks(int v) {
    FeedbackService.tapLight();
    _weeks = v.clamp(0, 9999);
    notifyListeners();
  }

  void setDays(int v) {
    FeedbackService.tapLight();
    _days = v.clamp(0, 9999);
    notifyListeners();
  }

  void applyPreset(OffsetPreset preset) {
    FeedbackService.actionConfirm();
    final prevOp = _operation;
    final prevY = _years;
    final prevM = _months;
    final prevW = _weeks;
    final prevD = _days;
    final prevShowY = _showYearsDial;

    _operation = OperationType.add;
    if (preset.years > 0) {
      _years = preset.years;
      _showYearsDial = true;
    } else {
      _years = 0;
    }
    _months = preset.months;
    _weeks = preset.weeks;
    _days = preset.days;

    showToast(
      'Applied ${preset.label}',
      undoAction: () {
        _operation = prevOp;
        _years = prevY;
        _months = prevM;
        _weeks = prevW;
        _days = prevD;
        _showYearsDial = prevShowY;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void resetOffsets() {
    FeedbackService.tapMedium();
    final prevY = _years;
    final prevM = _months;
    final prevW = _weeks;
    final prevD = _days;

    _years = 0;
    _months = 0;
    _weeks = 0;
    _days = 0;

    showToast(
      'Offsets cleared',
      undoAction: () {
        _years = prevY;
        _months = prevM;
        _weeks = prevW;
        _days = prevD;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void toggleExcludeNonWorking() {
    FeedbackService.selection();
    _excludeNonWorking = !_excludeNonWorking;
    notifyListeners();
  }

  void chainResultToStart() {
    FeedbackService.actionConfirm();
    _moreActionsOpen = false;
    final prevStart = _startDate;
    _startDate = addSubResult.iso;
    showToast('Chained to Start Date', undoAction: () {
      _startDate = prevStart;
      notifyListeners();
    });
    notifyListeners();
  }

  String buildChecklistSummaryText() {
    final res = addSubResult;
    return [
      '- [ ] Result Date: ${res.formatted} (${res.weekday})',
      '- [ ] Numeric: ${res.numericFormatted} · ${res.metadata.isoWeek}',
      '- [ ] Span: ${res.summaryLine}',
    ].join('\n');
  }

  String buildShareLinkText() {
    final params = <String, String>{
      'mode': _activeMode.name,
    };
    if (_activeMode == AppMode.addsub) {
      params['start'] = _startDate;
      params['op'] = _operation.name;
      if (_years > 0) params['y'] = '$_years';
      if (_months > 0) params['m'] = '$_months';
      if (_weeks > 0) params['w'] = '$_weeks';
      if (_days > 0) params['d'] = '$_days';
      if (_excludeNonWorking) params['biz'] = '1';
      if (_monthEndRule != MonthEndRule.clamp) params['eom'] = _monthEndRule.name;
    } else if (_activeMode == AppMode.difference) {
      params['dStart'] = _diffStart;
      params['dEnd'] = _diffEnd;
    } else if (_activeMode == AppMode.age) {
      params['dob'] = _birthDate;
    }
    return Uri(
      scheme: 'https',
      host: 'tools.hub',
      path: '/date-calc',
      queryParameters: params,
    ).toString();
  }

  void setDiffStart(String iso) {
    FeedbackService.selection();
    _diffStart = iso;
    notifyListeners();
  }

  void setDiffEnd(String iso) {
    FeedbackService.selection();
    _diffEnd = iso;
    notifyListeners();
  }

  void swapDiffDates() {
    FeedbackService.tapMedium();
    final tmp = _diffStart;
    _diffStart = _diffEnd;
    _diffEnd = tmp;
    notifyListeners();
  }

  void toggleIncludeEndDate() {
    FeedbackService.selection();
    _includeEndDate = !_includeEndDate;
    notifyListeners();
  }

  void setBirthDate(String iso) {
    FeedbackService.selection();
    _birthDate = iso;
    notifyListeners();
  }

  void setAsOfDate(String iso) {
    FeedbackService.selection();
    _asOfDate = iso;
    notifyListeners();
  }

  void setTargetAgeYears(String raw) {
    final parsed = int.tryParse(raw) ?? 30;
    _targetAgeYears = parsed.clamp(1, 150);
    notifyListeners();
  }

  void setCompareAgeMode(bool compare) {
    FeedbackService.selection();
    _compareAgeMode = compare;
    notifyListeners();
  }

  void setSecondBirthDate(String iso) {
    FeedbackService.selection();
    _secondBirthDate = iso;
    notifyListeners();
  }

  void setSchedulesSubTab(SchedulesSubTab tab) {
    FeedbackService.selection();
    _schedulesSubTab = tab;
    notifyListeners();
  }

  void setProjectStart(String iso) {
    FeedbackService.selection();
    _projectStart = iso;
    notifyListeners();
  }

  void toggleMilestonesUseBizDays() {
    FeedbackService.selection();
    _milestonesUseBizDays = !_milestonesUseBizDays;
    notifyListeners();
  }

  void toggleMilestoneCompleted(String id) {
    FeedbackService.selection();
    _milestones = _milestones.map((m) => m.id == id ? m.copyWith(completed: !m.completed) : m).toList();
    notifyListeners();
  }

  void setNewMilestoneTitle(String val) {
    _newMilestoneTitle = val;
    notifyListeners();
  }

  void setNewMilestoneOffset(String raw) {
    final parsed = int.tryParse(raw) ?? 0;
    _newMilestoneOffset = parsed.clamp(0, 999);
    notifyListeners();
  }

  void addMilestone() {
    if (_newMilestoneTitle.trim().isEmpty) return;
    FeedbackService.actionConfirm();
    final created = MilestoneItem(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      title: _newMilestoneTitle.trim(),
      offsetDays: _newMilestoneOffset,
      completed: false,
    );
    _milestones = [..._milestones, created];
    _newMilestoneTitle = '';
    _newMilestoneOffset = (_newMilestoneOffset + 7).clamp(0, 999);
    showToast('Milestone added');
    notifyListeners();
  }

  void deleteMilestone(MilestoneItem item) {
    FeedbackService.destructiveAlert();
    final prevList = List<MilestoneItem>.from(_milestones);
    _milestones = _milestones.where((m) => m.id != item.id).toList();
    showToast(
      'Removed "${item.title}"',
      undoAction: () {
        _milestones = prevList;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void applyMilestoneTemplate(String key) {
    final tpl = DateCalcEngine.milestoneTemplates[key];
    if (tpl == null) return;
    FeedbackService.actionConfirm();
    final prevList = List<MilestoneItem>.from(_milestones);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    _milestones = tpl.items
        .asMap()
        .entries
        .map((e) => e.value.copyWith(id: '$key-${e.key}-$stamp'))
        .toList();
    showToast(
      'Applied ${tpl.label}',
      undoAction: () {
        _milestones = prevList;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  String buildMilestonesChecklistText() {
    return computedMilestones
        .map((m) =>
            '${m.item.completed ? '- [x]' : '- [ ]'} +${m.item.offsetDays}d: ${m.item.title} → ${m.formatted} (${m.weekdayShort})')
        .join('\n');
  }

  void setRecurSubTab(RecurSubTab tab) {
    FeedbackService.selection();
    _recurSubTab = tab;
    notifyListeners();
  }

  void setRecurStart(String iso) {
    FeedbackService.selection();
    _recurStart = iso;
    notifyListeners();
  }

  void setRecurRule(RecurringRuleType rule) {
    FeedbackService.selection();
    _recurRule = rule;
    notifyListeners();
  }

  void setRecurCount(int count) {
    FeedbackService.selection();
    _recurCount = count;
    notifyListeners();
  }

  void setNewEventTitle(String val) {
    _newEventTitle = val;
    notifyListeners();
  }

  void setNewEventDate(String iso) {
    _newEventDate = iso;
    notifyListeners();
  }

  void addPinnedEvent() {
    if (_newEventTitle.trim().isEmpty || _newEventDate.isEmpty) return;
    FeedbackService.actionConfirm();
    final created = PinnedEventItem(
      id: 'ev-${DateTime.now().millisecondsSinceEpoch}',
      title: _newEventTitle.trim(),
      date: _newEventDate,
    );
    _pinnedEvents = [..._pinnedEvents, created];
    _newEventTitle = '';
    showToast('Event pinned');
    notifyListeners();
  }

  void deletePinnedEvent(String id) {
    FeedbackService.destructiveAlert();
    _pinnedEvents = _pinnedEvents.where((ev) => ev.id != id).toList();
    notifyListeners();
  }

  void saveCurrentCalculationToTape() {
    FeedbackService.actionConfirm();
    final HistoryEntry entry;
    if (_activeMode == AppMode.addsub) {
      final parts = <String>[];
      if (_years > 0) parts.add('${_years}y');
      if (_months > 0) parts.add('${_months}m');
      if (_weeks > 0) parts.add('${_weeks}w');
      if (_days > 0) parts.add('${_days}d');
      final sign = _operation == OperationType.add ? '+' : '-';
      final deltaStr = parts.isNotEmpty ? '$sign${parts.join(' ')}' : '0d';
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.addsub,
        title: addSubResult.formatted,
        subtitle: '$deltaStr from ${DateCalcEngine.formatDateByPref(_startDate, _dateFormat)}',
        payload: {
          'startDate': _startDate,
          'operation': _operation.name,
          'years': _years,
          'months': _months,
          'weeks': _weeks,
          'days': _days,
          'excludeNonWorking': _excludeNonWorking,
        },
      );
    } else if (_activeMode == AppMode.difference) {
      final d = diffResult;
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.difference,
        title: '${d.totalDays} Calendar Days',
        subtitle: '${DateCalcEngine.formatDateByPref(_diffStart, _dateFormat)} → ${DateCalcEngine.formatDateByPref(_diffEnd, _dateFormat)}',
        payload: {
          'diffStart': _diffStart,
          'diffEnd': _diffEnd,
          'includeEndDate': _includeEndDate,
        },
      );
    } else {
      final a = ageResult;
      entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        mode: AppMode.age,
        title: '${a.years}y ${a.months}m ${a.days}d',
        subtitle: 'DOB ${DateCalcEngine.formatDateByPref(_birthDate, _dateFormat)}',
        payload: {
          'birthDate': _birthDate,
          'asOfDate': _asOfDate,
        },
      );
    }

    _recentHistory = [entry, ..._recentHistory.take(14)];
    showToast('Logged to Calculation Tape');
    notifyListeners();
  }

  void restoreHistoryEntry(HistoryEntry item) {
    FeedbackService.actionConfirm();
    _activeMode = item.mode;
    if (item.mode == AppMode.addsub) {
      _startDate = (item.payload['startDate'] as String?) ?? _startDate;
      final opStr = item.payload['operation'] as String?;
      _operation = opStr == 'sub' ? OperationType.sub : OperationType.add;
      _years = (item.payload['years'] as int?) ?? 0;
      if (_years > 0) _showYearsDial = true;
      _months = (item.payload['months'] as int?) ?? 0;
      _weeks = (item.payload['weeks'] as int?) ?? 0;
      _days = (item.payload['days'] as int?) ?? 0;
      _excludeNonWorking = (item.payload['excludeNonWorking'] as bool?) ?? false;
    } else if (item.mode == AppMode.difference) {
      _diffStart = (item.payload['diffStart'] as String?) ?? _diffStart;
      _diffEnd = (item.payload['diffEnd'] as String?) ?? _diffEnd;
      _includeEndDate = (item.payload['includeEndDate'] as bool?) ?? false;
    } else if (item.mode == AppMode.age) {
      _birthDate = (item.payload['birthDate'] as String?) ?? _birthDate;
      _asOfDate = (item.payload['asOfDate'] as String?) ?? _asOfDate;
    }
    showToast('Restored from Tape');
    notifyListeners();
  }

  void clearHistory() {
    FeedbackService.destructiveAlert();
    _recentHistory = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}

// --- Lucide Icon with CustomPaint Fallback ---
class AppIcon extends StatelessWidget {
  final AppIconName name;
  final double size;
  final Color color;

  const AppIcon({
    super.key,
    required this.name,
    required this.color,
    this.size = 16,
  });

  IconData? _lucideData() {
    try {
      switch (name) {
        case AppIconName.calendar:
          return LucideIcons.calendar;
        case AppIconName.plusMinus:
          return LucideIcons.circlePlus;
        case AppIconName.diff:
          return LucideIcons.arrowLeftRight;
        case AppIconName.plan:
          return LucideIcons.squareCheck;
        case AppIconName.plus:
          return LucideIcons.plus;
        case AppIconName.minus:
          return LucideIcons.minus;
        case AppIconName.copy:
          return LucideIcons.copy;
        case AppIconName.reset:
          return LucideIcons.rotateCcw;
        case AppIconName.swap:
          return LucideIcons.repeat;
        case AppIconName.briefcase:
          return LucideIcons.briefcase;
        case AppIconName.history:
          return LucideIcons.history;
        case AppIconName.chain:
          return LucideIcons.link2;
        case AppIconName.bookmark:
          return LucideIcons.bookmark;
        case AppIconName.cake:
          return LucideIcons.cake;
        case AppIconName.trash:
          return LucideIcons.trash2;
        case AppIconName.check:
          return LucideIcons.check;
        case AppIconName.download:
          return LucideIcons.download;
        case AppIconName.close:
          return LucideIcons.x;
        case AppIconName.arrowLeft:
          return LucideIcons.arrowLeft;
        case AppIconName.sparkles:
          return LucideIcons.sparkles;
        case AppIconName.share:
          return LucideIcons.share2;
        case AppIconName.chevronLeft:
          return LucideIcons.chevronLeft;
        case AppIconName.chevronRight:
          return LucideIcons.chevronRight;
        case AppIconName.eye:
          return LucideIcons.eye;
        case AppIconName.users:
          return LucideIcons.users;
        case AppIconName.sliders:
          return LucideIcons.slidersHorizontal;
        case AppIconName.moreHorizontal:
          return LucideIcons.ellipsis;
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconData = _lucideData();
    if (iconData != null) {
      return Icon(
        iconData,
        size: size,
        color: color,
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FallbackGlyphPainter(name: name, color: color),
      ),
    );
  }
}

class _FallbackGlyphPainter extends CustomPainter {
  final AppIconName name;
  final Color color;

  const _FallbackGlyphPainter({required this.name, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = (size.width * 0.1).clamp(1.4, 2.4)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (name) {
      case AppIconName.plus:
        canvas.drawLine(Offset(w * 0.5, h * 0.2), Offset(w * 0.5, h * 0.8), paint);
        canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.8, h * 0.5), paint);
        break;
      case AppIconName.minus:
        canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.8, h * 0.5), paint);
        break;
      case AppIconName.check:
        final path = Path()
          ..moveTo(w * 0.2, h * 0.52)
          ..lineTo(w * 0.42, h * 0.74)
          ..lineTo(w * 0.82, h * 0.28);
        canvas.drawPath(path, paint);
        break;
      case AppIconName.close:
        canvas.drawLine(Offset(w * 0.25, h * 0.25), Offset(w * 0.75, h * 0.75), paint);
        canvas.drawLine(Offset(w * 0.75, h * 0.25), Offset(w * 0.25, h * 0.75), paint);
        break;
      case AppIconName.arrowLeft:
      case AppIconName.chevronLeft:
        final path = Path()
          ..moveTo(w * 0.62, h * 0.22)
          ..lineTo(w * 0.34, h * 0.5)
          ..lineTo(w * 0.62, h * 0.78);
        canvas.drawPath(path, paint);
        if (name == AppIconName.arrowLeft) {
          canvas.drawLine(Offset(w * 0.34, h * 0.5), Offset(w * 0.82, h * 0.5), paint);
        }
        break;
      case AppIconName.chevronRight:
        final path = Path()
          ..moveTo(w * 0.38, h * 0.22)
          ..lineTo(w * 0.66, h * 0.5)
          ..lineTo(w * 0.38, h * 0.78);
        canvas.drawPath(path, paint);
        break;
      case AppIconName.moreHorizontal:
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(w * 0.22, h * 0.5), w * 0.07, dotPaint);
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.07, dotPaint);
        canvas.drawCircle(Offset(w * 0.78, h * 0.5), w * 0.07, dotPaint);
        break;
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.68),
            Radius.circular(w * 0.14),
          ),
          paint,
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.12, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackGlyphPainter oldDelegate) {
    return oldDelegate.name != name || oldDelegate.color != color;
  }
}

// --- Themed Calendar Picker Dialog ---
class PrecisionCalendarDialog extends StatefulWidget {
  final String label;
  final String initialIso;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const PrecisionCalendarDialog({
    super.key,
    required this.label,
    required this.initialIso,
    required this.dateFormat,
    required this.tokens,
  });

  static Future<String?> show({
    required BuildContext context,
    required String label,
    required String initialIso,
    required DateDisplayFormat dateFormat,
    required DateCalcColorTokens tokens,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => PrecisionCalendarDialog(
        label: label,
        initialIso: initialIso,
        dateFormat: dateFormat,
        tokens: tokens,
      ),
    );
  }

  @override
  State<PrecisionCalendarDialog> createState() => _PrecisionCalendarDialogState();
}

class _PrecisionCalendarDialogState extends State<PrecisionCalendarDialog> {
  late DateTime _selectedDate;
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.initialIso));
    _viewYear = _selectedDate.year;
    _viewMonth = _selectedDate.month;
  }

  void _shiftMonth(int delta) {
    FeedbackService.selection();
    final target = DateTime(_viewYear, _viewMonth + delta, 1);
    setState(() {
      _viewYear = target.year;
      _viewMonth = target.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final firstWeekdayMonBased = DateTime(_viewYear, _viewMonth, 1).weekday;
    final leadingBlanks = firstWeekdayMonBased % 7;
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;

    final cells = <DateTime?>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_viewYear, _viewMonth, d));
    }

    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: t.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label.toUpperCase(),
                      style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateCalcEngine.formatDateByPref(DateCalcEngine.toIsoDate(_selectedDate), widget.dateFormat)} · ${DateCalcEngine.weekdayShort(_selectedDate)}',
                      style: TextStyle(fontSize: 14, color: t.textPrimary),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    FeedbackService.selection();
                    Navigator.of(context).pop(null);
                  },
                  icon: AppIcon(name: AppIconName.close, size: 18, color: t.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => _shiftMonth(-1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: AppIcon(name: AppIconName.chevronLeft, size: 16, color: t.textSecondary),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    FeedbackService.selection();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(1900, 1, 1),
                      lastDate: DateTime(2100, 12, 31),
                      builder: (ctx, child) {
                        return Theme(
                          data: DateCalcTheme.buildMaterialTheme(
                            t,
                            t.outerBg.computeLuminance() < 0.2 ? AppearanceMode.dark : AppearanceMode.light,
                          ),
                          child: child ?? const SizedBox.shrink(),
                        );
                      },
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        _selectedDate = DateCalcEngine.dateOnly(picked);
                        _viewYear = _selectedDate.year;
                        _viewMonth = _selectedDate.month;
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      '${DateCalcEngine.monthsFull[_viewMonth - 1]} $_viewYear',
                      style: TextStyle(fontSize: 13, color: t.textPrimary),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _shiftMonth(1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: AppIcon(name: AppIconName.chevronRight, size: 16, color: t.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((d) {
                return Expanded(
                  child: Center(
                    child: Text(d, style: TextStyle(fontSize: 10, color: t.textMuted)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cells.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, idx) {
                final cell = cells[idx];
                if (cell == null) return const SizedBox.shrink();
                final isSelected = cell.year == _selectedDate.year &&
                    cell.month == _selectedDate.month &&
                    cell.day == _selectedDate.day;
                final isTodayRef = DateCalcEngine.toIsoDate(cell) == DateCalcEngine.todayIso;

                return InkWell(
                  onTap: () {
                    FeedbackService.selection();
                    setState(() {
                      _selectedDate = cell;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? t.accent
                          : isTodayRef
                              ? t.accentSoft
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isTodayRef && !isSelected ? Border.all(color: t.accent) : null,
                    ),
                    child: Center(
                      child: Text(
                        '${cell.day}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? t.surface
                              : isTodayRef
                                  ? t.accentText
                                  : t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FeedbackService.selection();
                      final ref = DateCalcEngine.parseIsoDate(DateCalcEngine.todayIso);
                      setState(() {
                        _selectedDate = ref;
                        _viewYear = ref.year;
                        _viewMonth = ref.month;
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: t.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: t.border),
                      ),
                      child: Center(
                        child: Text('Today (02 Dec)', style: TextStyle(fontSize: 11, color: t.accentText)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FeedbackService.actionConfirm();
                      Navigator.of(context).pop(DateCalcEngine.toIsoDate(_selectedDate));
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('Apply Date', style: TextStyle(fontSize: 12, color: t.surface)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Precision Inputs & Mini Calendar Preview ---
class PrecisionDateField extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChange;
  final VoidCallback? onToday;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const PrecisionDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChange,
    this.onToday,
    required this.dateFormat,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final dateObj = DateCalcEngine.parseIsoDate(value);
    final weekdayShort = DateCalcEngine.weekdayShort(dateObj).toUpperCase();
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: t.textMuted, letterSpacing: 0.7),
              ),
            ),
            const SizedBox(width: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MicroStepperChip(
                  label: '-1d',
                  bgColor: t.surfaceAlt,
                  textColor: t.textSecondary,
                  disableAnim: disableAnim,
                  onTap: () {
                    FeedbackService.tapLight();
                    onChange(DateCalcEngine.shiftIsoDateByDays(value, -1));
                  },
                ),
                if (onToday != null) ...[
                  const SizedBox(width: 6),
                  _MicroStepperChip(
                    label: 'TODAY',
                    bgColor: t.accentSoft,
                    textColor: t.accentText,
                    disableAnim: disableAnim,
                    onTap: () {
                      FeedbackService.selection();
                      onToday!.call();
                    },
                  ),
                ],
                const SizedBox(width: 6),
                _MicroStepperChip(
                  label: '+1d',
                  bgColor: t.surfaceAlt,
                  textColor: t.textSecondary,
                  disableAnim: disableAnim,
                  onTap: () {
                    FeedbackService.tapLight();
                    onChange(DateCalcEngine.shiftIsoDateByDays(value, 1));
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            FeedbackService.selection();
            final picked = await PrecisionCalendarDialog.show(
              context: context,
              label: label,
              initialIso: value,
              dateFormat: dateFormat,
              tokens: t,
            );
            if (picked != null && picked.isNotEmpty) {
              onChange(picked);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: disableAnim ? Duration.zero : const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AppIcon(name: AppIconName.calendar, size: 16, color: t.accent),
                    const SizedBox(width: 10),
                    Text(
                      DateCalcEngine.formatDateByPref(value, dateFormat),
                      style: TextStyle(fontSize: 15, color: t.textPrimary, letterSpacing: -0.2),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: t.borderSoft),
                  ),
                  child: Text(
                    weekdayShort,
                    style: TextStyle(fontSize: 10, color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MicroStepperChip extends StatefulWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final bool disableAnim;
  final VoidCallback onTap;

  const _MicroStepperChip({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.disableAnim,
    required this.onTap,
  });

  @override
  State<_MicroStepperChip> createState() => _MicroStepperChipState();
}

class _MicroStepperChipState extends State<_MicroStepperChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: widget.disableAnim ? 1.0 : (_pressed ? 0.95 : 1.0),
        duration: widget.disableAnim ? Duration.zero : const Duration(milliseconds: 100),
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: widget.bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(fontSize: 11, color: widget.textColor),
            ),
          ),
        ),
      ),
    );
  }
}

class PrecisionDialBox extends StatefulWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChange;
  final DateCalcColorTokens tokens;

  const PrecisionDialBox({
    super.key,
    required this.label,
    required this.value,
    required this.onChange,
    required this.tokens,
  });

  @override
  State<PrecisionDialBox> createState() => _PrecisionDialBoxState();
}

class _PrecisionDialBoxState extends State<PrecisionDialBox> {
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: '${widget.value}');
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant PrecisionDialBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.value != widget.value) {
      _textController.text = '${widget.value}';
    }
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _textController.text = '${widget.value}';
      _textController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _textController.text.length,
      );
    } else {
      _textController.text = '${widget.value}';
    }
    setState(() {});
  }

  void _handleTextChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final num = digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0).clamp(0, 9999);
    widget.onChange(num);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        final next = (widget.value + 1).clamp(0, 9999);
        widget.onChange(next);
        _textController.text = '$next';
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        final next = (widget.value - 1).clamp(0, 9999);
        widget.onChange(next);
        _textController.text = '$next';
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isActive = widget.value > 0;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Text(
          widget.label.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.9),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? t.accentSoft : t.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? t.accent : t.border),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => widget.onChange((widget.value + 1).clamp(0, 9999)),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Center(
                    child: AppIcon(name: AppIconName.plus, size: 14, color: t.textSecondary),
                  ),
                ),
              ),
              Focus(
                onKeyEvent: _handleKeyEvent,
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: _handleTextChanged,
                  style: TextStyle(
                    fontSize: 17,
                    color: isActive ? t.accentText : t.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Opacity(
                opacity: widget.value == 0 ? 0.25 : 1.0,
                child: InkWell(
                  onTap: widget.value == 0
                      ? null
                      : () => widget.onChange((widget.value - 1).clamp(0, 9999)),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 34),
                    child: Center(
                      child: AppIcon(name: AppIconName.minus, size: 14, color: t.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MiniCalendarPreview extends StatefulWidget {
  final String startIso;
  final String endIso;
  final WeekendRule weekendRule;
  final Set<String> activeHolidaySet;
  final bool excludeNonWorking;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const MiniCalendarPreview({
    super.key,
    required this.startIso,
    required this.endIso,
    required this.weekendRule,
    required this.activeHolidaySet,
    required this.excludeNonWorking,
    required this.dateFormat,
    required this.tokens,
  });

  @override
  State<MiniCalendarPreview> createState() => _MiniCalendarPreviewState();
}

class _MiniCalendarPreviewState extends State<MiniCalendarPreview> {
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    final endObj = DateCalcEngine.parseIsoDate(widget.endIso);
    _viewYear = endObj.year;
    _viewMonth = endObj.month;
  }

  @override
  void didUpdateWidget(covariant MiniCalendarPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endIso != widget.endIso) {
      final endObj = DateCalcEngine.parseIsoDate(widget.endIso);
      _viewYear = endObj.year;
      _viewMonth = endObj.month;
    }
  }

  void _shiftViewMonth(int delta) {
    FeedbackService.selection();
    final d = DateTime(_viewYear, _viewMonth + delta, 1);
    setState(() {
      _viewYear = d.year;
      _viewMonth = d.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final startObj = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.startIso));
    final endObj = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.endIso));

    final minDate = endObj.isBefore(startObj) ? endObj : startObj;
    final maxDate = endObj.isBefore(startObj) ? startObj : endObj;

    final firstWeekdayMonBased = DateTime(_viewYear, _viewMonth, 1).weekday;
    final leadingBlanks = firstWeekdayMonBased % 7;
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;

    final cells = <DateTime?>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_viewYear, _viewMonth, d));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(color: t.resultBorder, height: 1),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.borderSoft),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'START: ${DateCalcEngine.formatDateByPref(widget.startIso, widget.dateFormat)}',
                      style: TextStyle(fontSize: 10, color: t.textSecondary),
                    ),
                    Text(
                      'TARGET: ${DateCalcEngine.formatDateByPref(widget.endIso, widget.dateFormat)}',
                      style: TextStyle(fontSize: 10, color: t.accentText),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.accent.withOpacity(0.82),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.textPrimary, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Start', style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Target', style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Off', style: TextStyle(fontSize: 10, color: t.textMuted)),
                      ],
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() {
                              _viewYear = startObj.year;
                              _viewMonth = startObj.month;
                            });
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('Start Mo', style: TextStyle(fontSize: 10, color: t.textSecondary)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() {
                              _viewYear = endObj.year;
                              _viewMonth = endObj.month;
                            });
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.accentSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('Result Mo', style: TextStyle(fontSize: 10, color: t.accentText)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.borderSoft),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => _shiftViewMonth(-1),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: t.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                        child: Center(
                          child: AppIcon(name: AppIconName.chevronLeft, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                    Text(
                      '${DateCalcEngine.monthsFull[_viewMonth - 1].toUpperCase()} $_viewYear',
                      style: TextStyle(fontSize: 11, color: t.textPrimary, letterSpacing: 0.4),
                    ),
                    InkWell(
                      onTap: () => _shiftViewMonth(1),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: t.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                        child: Center(
                          child: AppIcon(name: AppIconName.chevronRight, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((d) {
                    return Expanded(
                      child: Center(
                        child: Text(d, style: TextStyle(fontSize: 9, color: t.textMuted)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 4),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, idx) {
                    final cell = cells[idx];
                    if (cell == null) return const SizedBox.shrink();
                    final iso = DateCalcEngine.toIsoDate(cell);
                    final isStart = iso == widget.startIso;
                    final isEnd = iso == widget.endIso;
                    final isInSpan = cell.isAfter(minDate) && cell.isBefore(maxDate);
                    final isOff = DateCalcEngine.isNonWorkingDay(cell, widget.weekendRule, widget.activeHolidaySet);

                    Color bg = Colors.transparent;
                    Color fg = t.textPrimary;

                    if (isEnd) {
                      bg = t.accent;
                      fg = t.surface;
                    } else if (isStart) {
                      bg = t.textPrimary;
                      fg = t.surface;
                    } else if (isInSpan && isOff && widget.excludeNonWorking) {
                      bg = t.accentSoft;
                      fg = t.accentText;
                    } else if (isInSpan) {
                      bg = t.accentSoft;
                      fg = t.accentText;
                    } else if (isOff) {
                      bg = t.surfaceAlt;
                      fg = t.textMuted;
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text('${cell.day}', style: TextStyle(fontSize: 11, color: fg)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Mobile Home Screen ---
class DateCalcHomeScreen extends StatefulWidget {
  final DateCalcController controller;

  const DateCalcHomeScreen({
    super.key,
    required this.controller,
  });

  @override
  State<DateCalcHomeScreen> createState() => _DateCalcHomeScreenState();
}

class _DateCalcHomeScreenState extends State<DateCalcHomeScreen> {
  final TextEditingController _nlController = TextEditingController();
  final FocusNode _nlFocusNode = FocusNode();

  final TextEditingController _holidayNameController = TextEditingController();
  final TextEditingController _presetLabelController = TextEditingController();
  final TextEditingController _milestoneTitleController = TextEditingController();
  final TextEditingController _milestoneOffsetController = TextEditingController(text: '28');
  final TextEditingController _eventTitleController = TextEditingController();
  final TextEditingController _targetAgeController = TextEditingController(text: '35');
  final TextEditingController _batchStepController = TextEditingController(text: '10');

  bool _nlFocused = false;

  DateCalcController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.addListener(_handleControllerUpdate);
    _nlFocusNode.addListener(_onNlFocusChanged);
  }

  void _onNlFocusChanged() {
    if (mounted) {
      setState(() {
        _nlFocused = _nlFocusNode.hasFocus;
      });
    }
  }

  void _handleControllerUpdate() {
    if (!mounted) return;
    if (_nlController.text != c.nlQuery) {
      _nlController.value = TextEditingValue(
        text: c.nlQuery,
        selection: TextSelection.collapsed(offset: c.nlQuery.length),
      );
    }
    if (_holidayNameController.text != c.newHolidayName) {
      _holidayNameController.text = c.newHolidayName;
    }
    if (_presetLabelController.text != c.newPresetLabel) {
      _presetLabelController.text = c.newPresetLabel;
    }
    if (_milestoneTitleController.text != c.newMilestoneTitle) {
      _milestoneTitleController.text = c.newMilestoneTitle;
    }
    if (_milestoneOffsetController.text != '${c.newMilestoneOffset}') {
      _milestoneOffsetController.text = '${c.newMilestoneOffset}';
    }
    if (_eventTitleController.text != c.newEventTitle) {
      _eventTitleController.text = c.newEventTitle;
    }
    if (_targetAgeController.text != '${c.targetAgeYears}') {
      _targetAgeController.text = '${c.targetAgeYears}';
    }
    if (_batchStepController.text != '${c.batchStepInterval}') {
      _batchStepController.text = '${c.batchStepInterval}';
    }
    setState(() {});
  }

  Future<void> _copyText(String text, String toastMessage) async {
    FeedbackService.actionConfirm();
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}
    c.showToast(toastMessage);
  }

  Future<void> _pickDateField({
    required String label,
    required String currentIso,
    required ValueChanged<String> onPicked,
  }) async {
    FeedbackService.selection();
    final picked = await PrecisionCalendarDialog.show(
      context: context,
      label: label,
      initialIso: currentIso,
      dateFormat: c.dateFormat,
      tokens: c.tokens,
    );
    if (picked != null && picked.isNotEmpty) {
      onPicked(picked);
    }
  }

  void _openSettingsSheet() {
    FeedbackService.selection();
    c.closeMoreActions();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return AnimatedBuilder(
          animation: c,
          builder: (ctx, _) {
            final t = c.tokens;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.86,
                ),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border.all(color: t.border),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: t.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Settings & Theme',
                              style: TextStyle(fontSize: 15, color: t.textPrimary),
                            ),
                            Text(
                              'Theme palette, light/dark, format & working rules',
                              style: TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            Navigator.of(sheetCtx).pop();
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AppIcon(name: AppIconName.close, size: 16, color: t.textSecondary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(color: t.borderSoft, height: 18),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'APPEARANCE MODE',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => c.setAppearanceMode(AppearanceMode.light),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: c.appearanceMode == AppearanceMode.light
                                              ? t.surface
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Light',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.appearanceMode == AppearanceMode.light
                                                  ? t.accentText
                                                  : t.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => c.setAppearanceMode(AppearanceMode.dark),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: c.appearanceMode == AppearanceMode.dark
                                              ? t.surface
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Dark',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.appearanceMode == AppearanceMode.dark
                                                  ? t.accentText
                                                  : t.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'COLOR THEME',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: DateCalcTheme.palettes.entries.map((entry) {
                                final palette = entry.value;
                                final isSelected = c.colorTheme == palette.key;
                                final isStealth = palette.key == ColorThemeKey.stealth;
                                return SizedBox(
                                  width: isStealth
                                      ? double.infinity
                                      : (MediaQuery.of(ctx).size.width - 38) / 2,
                                  child: InkWell(
                                    onTap: () => c.setColorTheme(palette.key),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 40,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected ? t.accentSoft : t.surfaceAlt,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: isSelected ? t.accent : t.border),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: palette.swatch,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              palette.label,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isSelected ? t.accentText : t.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'DATE DISPLAY FORMAT',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  _buildSegmentOption(
                                    label: 'DD-MM-YYYY',
                                    active: c.dateFormat == DateDisplayFormat.dmy,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.dmy),
                                  ),
                                  _buildSegmentOption(
                                    label: 'MM-DD-YYYY',
                                    active: c.dateFormat == DateDisplayFormat.mdy,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.mdy),
                                  ),
                                  _buildSegmentOption(
                                    label: 'YYYY-MM-DD',
                                    active: c.dateFormat == DateDisplayFormat.ymd,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.ymd),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'WEEKEND DEFINITION (FOR WORK DAYS)',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  _buildSegmentOption(
                                    label: 'Sat & Sun (5-Day)',
                                    active: c.weekendRule == WeekendRule.satSun,
                                    tokens: t,
                                    onTap: () => c.setWeekendRule(WeekendRule.satSun),
                                  ),
                                  _buildSegmentOption(
                                    label: 'Sunday Only (6-Day)',
                                    active: c.weekendRule == WeekendRule.sunOnly,
                                    tokens: t,
                                    onTap: () => c.setWeekendRule(WeekendRule.sunOnly),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'WORKING CALENDARS & BLACKOUTS',
                                  style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                                ),
                                Text(
                                  '${c.enabledHolidayCount} active',
                                  style: TextStyle(fontSize: 10, color: t.accentText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 3.3,
                              children: c.savedPresetMap.keys.map((key) {
                                final label = DateCalcEngine.holidayPacks[key]?.label ??
                                    key.replaceFirst(RegExp(r'^custom-\d+'), 'Custom Set');
                                final isSelected = c.activePresetKey == key;
                                return InkWell(
                                  onTap: () => c.selectHolidayPack(key),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected ? t.accent : t.accentSoft,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: isSelected ? t.accent : t.border),
                                    ),
                                    child: Center(
                                      child: Text(
                                        label,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isSelected ? t.surface : t.accentText,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: t.surfaceAlt,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: t.border),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: TextField(
                                      controller: _presetLabelController,
                                      onChanged: c.setNewPresetLabel,
                                      style: TextStyle(fontSize: 11, color: t.textPrimary),
                                      decoration: InputDecoration(
                                        hintText: 'Save current set as name...',
                                        hintStyle: TextStyle(fontSize: 11, color: t.textMuted),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: c.saveNamedPreset,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: t.textSecondary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'SAVE SET',
                                        style: TextStyle(fontSize: 10, color: t.surface),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...c.holidays.map((h) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: t.appBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.borderSoft),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => c.toggleHolidayEnabled(h.id),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 20,
                                              height: 20,
                                              decoration: BoxDecoration(
                                                color: h.enabled ? t.accent : t.surface,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: h.enabled ? t.accent : t.border),
                                              ),
                                              child: h.enabled
                                                  ? Center(
                                                      child: AppIcon(
                                                        name: AppIconName.check,
                                                        size: 13,
                                                        color: t.surface,
                                                      ),
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    h.name,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: h.enabled ? t.textPrimary : t.textMuted,
                                                      decoration: h.enabled
                                                          ? TextDecoration.none
                                                          : TextDecoration.lineThrough,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${DateCalcEngine.formatDateByPref(h.date, c.dateFormat)} · ${h.region}',
                                                    style: TextStyle(fontSize: 10, color: t.textMuted),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => c.removeHoliday(h.id),
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 34,
                                        height: 34,
                                        child: Center(
                                          child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            Divider(color: t.borderSoft, height: 14),
                            Text(
                              'TOOLS HUB QUICK SWITCH',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 3.3,
                              children: [
                                ('Date Calc', 'ACTIVE', true),
                                ('Time Zone Delta', 'UTC/IST', false),
                                ('Unit Converter', 'SI', false),
                                ('Percentage Calc', '%', false),
                              ].map((tool) {
                                final isAct = tool.$3;
                                return InkWell(
                                  onTap: () {
                                    FeedbackService.selection();
                                    Navigator.of(sheetCtx).pop();
                                    if (!isAct) {
                                      c.showToast('Opening ${tool.$1} in Hub');
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: isAct ? t.accentSoft : t.appBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: isAct ? t.accent : t.borderSoft),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            tool.$1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isAct ? t.accentText : t.textSecondary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: t.borderSoft),
                                          ),
                                          child: Text(
                                            tool.$2,
                                            style: TextStyle(fontSize: 9, color: t.textMuted),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Divider(color: t.borderSoft, height: 16),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _pickDateField(
                            label: 'Holiday Date',
                            currentIso: c.newHolidayDate,
                            onPicked: c.setNewHolidayDate,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: t.border),
                            ),
                            child: Center(
                              child: Text(
                                DateCalcEngine.formatDateByPref(c.newHolidayDate, c.dateFormat),
                                style: TextStyle(fontSize: 11, color: t.textPrimary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: t.border),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: TextField(
                              controller: _holidayNameController,
                              onChanged: c.setNewHolidayName,
                              onSubmitted: (_) => c.addCustomHoliday(),
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Custom holiday...',
                                hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: c.addCustomHoliday,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('Add', style: TextStyle(fontSize: 12, color: t.surface)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openHistorySheet() {
    FeedbackService.selection();
    c.closeMoreActions();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return AnimatedBuilder(
          animation: c,
          builder: (ctx, _) {
            final t = c.tokens;
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.82,
              ),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border.all(color: t.border),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calculation Tape',
                            style: TextStyle(fontSize: 15, color: t.textPrimary),
                          ),
                          Text(
                            'Tap any logged calculation to reload its inputs',
                            style: TextStyle(fontSize: 11, color: t.textMuted),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (c.recentHistory.isNotEmpty)
                            InkWell(
                              onTap: c.clearHistory,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                child: Text('Clear', style: TextStyle(fontSize: 12, color: t.accentText)),
                              ),
                            ),
                          InkWell(
                            onTap: () {
                              FeedbackService.selection();
                              Navigator.of(sheetCtx).pop();
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIcon(name: AppIconName.close, size: 16, color: t.textSecondary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Divider(color: t.borderSoft, height: 18),
                  Expanded(
                    child: c.recentHistory.isEmpty
                        ? Center(
                            child: Text(
                              'No saved calculations on tape yet.',
                              style: TextStyle(fontSize: 12, color: t.textMuted),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: c.recentHistory.length,
                            itemBuilder: (_, idx) {
                              final item = c.recentHistory[idx];
                              final modeTag = item.mode == AppMode.addsub
                                  ? 'Calc'
                                  : item.mode == AppMode.difference
                                      ? 'Between'
                                      : 'Age';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  onTap: () {
                                    c.restoreHistoryEntry(item);
                                    Navigator.of(sheetCtx).pop();
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    constraints: const BoxConstraints(minHeight: 56),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: t.appBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: t.borderSoft),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 13, color: t.textPrimary),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.subtitle,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 11, color: t.textMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: t.borderSoft),
                                          ),
                                          child: Text(
                                            modeTag.toUpperCase(),
                                            style: TextStyle(fontSize: 10, color: t.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSegmentOption({
    required String label,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? tokens.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: active ? tokens.accentText : tokens.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? tokens.accent : tokens.border,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: tokens.surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    c.removeListener(_handleControllerUpdate);
    _nlFocusNode.removeListener(_onNlFocusChanged);
    _nlController.dispose();
    _nlFocusNode.dispose();
    _holidayNameController.dispose();
    _presetLabelController.dispose();
    _milestoneTitleController.dispose();
    _milestoneOffsetController.dispose();
    _eventTitleController.dispose();
    _targetAgeController.dispose();
    _batchStepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = c.tokens;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 350) {
          FeedbackService.selection();
          Navigator.of(context, rootNavigator: true).maybePop();
        }
      },
      child: Scaffold(
      backgroundColor: t.outerBg,
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 412),
            decoration: BoxDecoration(
              color: t.appBg,
              border: Border.symmetric(vertical: BorderSide(color: t.borderSoft)),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    // 1. Mobile Top Bar with Icon-Only Back Button (No Star Icon)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(bottom: BorderSide(color: t.borderSoft)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  FeedbackService.selection();
                                  Navigator.of(context, rootNavigator: true).maybePop();
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: Center(
                                    child: AppIcon(
                                      name: AppIconName.arrowLeft,
                                      size: 16,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date Calc',
                                    style: TextStyle(fontSize: 17, color: t.textPrimary, letterSpacing: -0.3),
                                  ),
                                  const SizedBox(height: 2),
                                  InkWell(
                                    onTap: () => _copyText(
                                      DateCalcEngine.formatDateByPref(DateCalcController.todayIso, c.dateFormat),
                                      'Copied Today Date',
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: t.accent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          DateCalcEngine.todayHeaderBadge,
                                          style: TextStyle(fontSize: 11, color: t.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: _openHistorySheet,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 40,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: Row(
                                    children: [
                                      AppIcon(name: AppIconName.history, size: 15, color: t.textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${c.recentHistory.length}',
                                        style: TextStyle(fontSize: 12, color: t.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _openSettingsSheet,
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: t.surfaceAlt,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: t.border),
                                      ),
                                      child: Center(
                                        child: AppIcon(name: AppIconName.sliders, size: 16, color: t.textSecondary),
                                      ),
                                    ),
                                    if (c.excludeNonWorking)
                                      Positioned(
                                        top: -3,
                                        right: -3,
                                        child: Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: t.accent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // 2. Persistent Inline Natural Language Command Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(bottom: BorderSide(color: t.borderSoft)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedContainer(
                                  duration: disableAnim ? Duration.zero : const Duration(milliseconds: 150),
                                  height: 38,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: _nlFocused ? t.surface : t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _nlFocused ? t.accent : t.border),
                                  ),
                                  child: Row(
                                    children: [
                                      AppIcon(name: AppIconName.sparkles, size: 14, color: t.accent),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: _nlController,
                                          focusNode: _nlFocusNode,
                                          onChanged: c.setNlQuery,
                                          onSubmitted: (_) => c.submitNaturalQuery(),
                                          style: TextStyle(fontSize: 12, color: t.textPrimary),
                                          decoration: InputDecoration(
                                            hintText: 'Type e.g. "45 work days from today"...',
                                            hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                                            border: InputBorder.none,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      if (c.nlQuery.isNotEmpty)
                                        InkWell(
                                          onTap: () => c.setNlQuery(''),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: AppIcon(name: AppIconName.close, size: 14, color: t.textMuted),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (c.nlQuery.trim().isNotEmpty || _nlFocused) ...[
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: c.submitNaturalQuery,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 38,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: t.accent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text('RUN', style: TextStyle(fontSize: 11, color: t.surface)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          AnimatedSize(
                            duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: _nlFocused
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      child: Row(
                                        children: [
                                          '45 business days from today',
                                          'days until 15 aug 2027',
                                          'age from 14 may 1998',
                                        ].map((sample) {
                                          return Padding(
                                            padding: const EdgeInsets.only(right: 6),
                                            child: InkWell(
                                              onTap: () {
                                                FeedbackService.selection();
                                                c.setNlQuery(sample);
                                              },
                                              borderRadius: BorderRadius.circular(8),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: t.accentSoft,
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: t.border),
                                                ),
                                                child: Text(
                                                  sample,
                                                  style: TextStyle(fontSize: 10, color: t.accentText),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),

                    // 3. Main Scrollable Mode Workbench
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: AnimatedSwitcher(
                          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _buildActiveModeBody(t, disableAnim),
                        ),
                      ),
                    ),

                    // 4. Thumb-Zone Quick Preset Chips Strip (Calculate Mode)
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.activeMode == AppMode.addsub
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: t.surface,
                                border: Border(top: BorderSide(color: t.borderSoft)),
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 4, right: 8),
                                      child: Text(
                                        'QUICK',
                                        style: TextStyle(fontSize: 9, color: t.textMuted, letterSpacing: 0.8),
                                      ),
                                    ),
                                    ...DateCalcEngine.quickPresets.map((preset) {
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: InkWell(
                                          onTap: () => c.applyPreset(preset),
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            constraints: const BoxConstraints(minHeight: 34),
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: t.surfaceAlt,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: t.border),
                                            ),
                                            child: Center(
                                              child: Text(
                                                preset.label,
                                                style: TextStyle(fontSize: 11, color: t.textPrimary),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // 5. Roomy 4-Tab Sticky Bottom Navigation Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(top: BorderSide(color: t.borderSoft)),
                      ),
                      child: Row(
                        children: [
                          _buildBottomNavTab(
                            label: 'Calculate',
                            icon: AppIconName.plusMinus,
                            mode: AppMode.addsub,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Between',
                            icon: AppIconName.diff,
                            mode: AppMode.difference,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Age',
                            icon: AppIconName.cake,
                            mode: AppMode.age,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Schedules',
                            icon: AppIconName.plan,
                            mode: AppMode.schedules,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (c.toastState != null)
                  Positioned(
                    top: 64,
                    left: 16,
                    right: 16,
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: c.toastState != null ? 1.0 : 0.0,
                        duration: disableAnim ? Duration.zero : const Duration(milliseconds: 160),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: t.toastBg,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x2E000000),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                c.toastState!.message,
                                style: TextStyle(fontSize: 11, color: t.toastText),
                              ),
                              if (c.toastState!.undoAction != null) ...[
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: c.triggerUndo,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: t.accent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'UNDO',
                                      style: TextStyle(fontSize: 10, color: t.surface),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildBottomNavTab({
    required String label,
    required AppIconName icon,
    required AppMode mode,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) {
    final isActive = c.activeMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => c.setActiveMode(mode),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                width: 56,
                height: 28,
                decoration: BoxDecoration(
                  color: isActive ? tokens.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Center(
                  child: AppIcon(
                    name: icon,
                    size: 16,
                    color: isActive ? tokens.surface : tokens.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isActive ? tokens.accentText : tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveModeBody(DateCalcColorTokens t, bool disableAnim) {
    switch (c.activeMode) {
      case AppMode.addsub:
        return _buildCalculateMode(t, disableAnim);
      case AppMode.difference:
        return _buildDifferenceMode(t, disableAnim);
      case AppMode.age:
        return _buildAgeMode(t, disableAnim);
      case AppMode.schedules:
        return _buildSchedulesMode(t, disableAnim);
    }
  }

  Widget _buildCalculateMode(DateCalcColorTokens t, bool disableAnim) {
    final res = c.addSubResult;

    return Column(
      key: const ValueKey('mode-addsub'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'RESULT DATE',
                          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0),
                        ),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            _metaBadge('ISO ${res.metadata.isoWeek}', t.surface, t.accentText, t.resultBorder),
                            _metaBadge(res.metadata.quarter, t.surface, t.textSecondary, t.resultBorder),
                            if (res.metadata.isLeapYear)
                              _metaBadge('LEAP YR', t.accentSoft, t.accentText, t.resultBorder),
                            _metaBadge('Day ${res.metadata.dayOfYear}', t.surface, t.textSecondary, t.resultBorder),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            res.formatted,
                            style: TextStyle(fontSize: 25, color: t.textPrimary, letterSpacing: -0.4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: t.resultBorder),
                          ),
                          child: Text(
                            res.weekday,
                            style: TextStyle(fontSize: 11, color: t.accentText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            res.summaryLine,
                            style: TextStyle(fontSize: 11, color: t.textMuted),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _miniToggleButton(
                              label: 'Grid',
                              icon: AppIconName.eye,
                              active: c.showCalendarPreview,
                              tokens: t,
                              onTap: c.toggleCalendarPreview,
                            ),
                            const SizedBox(width: 4),
                            _miniToggleButton(
                              label: 'TZ',
                              active: c.showTzStrip,
                              tokens: t,
                              onTap: c.toggleTzStrip,
                            ),
                            const SizedBox(width: 4),
                            _miniToggleButton(
                              label: 'Steps',
                              active: c.showBatchGenerator,
                              tokens: t,
                              onTap: c.toggleBatchGenerator,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _jumpChip(
                            label: 'Snap Today',
                            tokens: t,
                            accent: true,
                            onTap: () => c.setStartDate(DateCalcController.todayIso),
                          ),
                          _jumpChip(
                            label: 'Next Mon → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getNextWeekdayDate(res.date, DateTime.monday)),
                            ),
                          ),
                          _jumpChip(
                            label: 'Last Fri → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getLastWeekdayOfMonth(res.date, DateTime.friday)),
                            ),
                          ),
                          _jumpChip(
                            label: 'Month End → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getMonthEndDate(res.date)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.showTzStrip
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Divider(color: t.resultBorder, height: 1),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'LAUNCH / DEADLINE TIME ZONES',
                                        style: TextStyle(fontSize: 9, color: t.textMuted, letterSpacing: 0.7),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ('09:00 IST', 9 * 60),
                                          ('17:00 IST', 17 * 60),
                                          ('20:21 IST', 20 * 60 + 21),
                                        ].map((slot) {
                                          final isAct = c.tzAnchorMinutesIST == slot.$2;
                                          return Padding(
                                            padding: const EdgeInsets.only(left: 4),
                                            child: InkWell(
                                              onTap: () => c.setTzAnchorMinutesIST(slot.$2),
                                              borderRadius: BorderRadius.circular(4),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: isAct ? t.accent : t.surface,
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: t.resultBorder),
                                                ),
                                                child: Text(
                                                  slot.$1,
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: isAct ? t.surface : t.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: DateCalcEngine.timeZoneOffsets.map((tz) {
                                      return Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 2),
                                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: t.resultBorder),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(tz.label, style: TextStyle(fontSize: 9, color: t.textMuted)),
                                              const SizedBox(height: 2),
                                              Text(
                                                DateCalcEngine.formatConvertedClock(
                                                  c.tzAnchorMinutesIST,
                                                  tz.offsetMinutes,
                                                ),
                                                style: TextStyle(fontSize: 10, color: t.textPrimary),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.showBatchGenerator
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Divider(color: t.resultBorder, height: 1),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'BATCH STEP SERIES',
                                        style: TextStyle(fontSize: 9, color: t.accentText, letterSpacing: 0.7),
                                      ),
                                      Row(
                                        children: [
                                          Text('Every', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                          const SizedBox(width: 4),
                                          Container(
                                            width: 44,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: t.surface,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: t.resultBorder),
                                            ),
                                            child: TextField(
                                              controller: _batchStepController,
                                              onChanged: c.setBatchStepInterval,
                                              textAlign: TextAlign.center,
                                              keyboardType: TextInputType.number,
                                              style: TextStyle(fontSize: 10, color: t.accentText),
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 5),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: c.toggleBatchUseWorkDays,
                                            borderRadius: BorderRadius.circular(4),
                                            child: Container(
                                              height: 24,
                                              padding: const EdgeInsets.symmetric(horizontal: 6),
                                              decoration: BoxDecoration(
                                                color: c.batchUseWorkDays ? t.accent : t.surface,
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: t.resultBorder),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  c.batchUseWorkDays ? 'Work' : 'Cal',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: c.batchUseWorkDays ? t.surface : t.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ...c.batchSchedule.map((b) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: t.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: t.resultBorder),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(b.deltaLabel, style: TextStyle(fontSize: 10, color: t.accentText)),
                                          Text(b.numeric, style: TextStyle(fontSize: 10, color: t.textPrimary)),
                                          Text('${b.weekday} · ${b.isoWeek}', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: c.showCalendarPreview
                          ? MiniCalendarPreview(
                              startIso: c.startDate,
                              endIso: res.iso,
                              weekendRule: c.weekendRule,
                              activeHolidaySet: c.activeHolidaySet,
                              excludeNonWorking: c.excludeNonWorking,
                              dateFormat: c.dateFormat,
                              tokens: t,
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _copyText(res.numericFormatted, 'Copied ${res.numericFormatted}'),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: t.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.resultBorder),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppIcon(name: AppIconName.copy, size: 15, color: t.textPrimary),
                                      const SizedBox(width: 6),
                                      Text('Copy Date', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: c.saveCurrentCalculationToTape,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: t.accent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppIcon(name: AppIconName.bookmark, size: 15, color: t.surface),
                                      const SizedBox(width: 6),
                                      Text('Save', style: TextStyle(fontSize: 12, color: t.surface)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: c.toggleMoreActions,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: c.moreActionsOpen ? t.textSecondary : t.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: c.moreActionsOpen ? t.textSecondary : t.resultBorder,
                                  ),
                                ),
                                child: Center(
                                  child: AppIcon(
                                    name: AppIconName.moreHorizontal,
                                    size: 16,
                                    color: c.moreActionsOpen ? t.surface : t.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (c.moreActionsOpen)
                          Positioned(
                            right: 0,
                            bottom: 50,
                            child: Container(
                              width: 210,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: t.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: t.border),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x28000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _overflowMenuItem(
                                    icon: AppIconName.plan,
                                    label: 'Copy Checklist / Summary',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      _copyText(c.buildChecklistSummaryText(), 'Copied checklist summary');
                                    },
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.download,
                                    label: 'Export .ICS Event',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      final ics = DateCalcEngine.buildIcsContent(
                                        title: 'Date Calc: ${res.formatted}',
                                        dateObj: res.date,
                                        description: res.summaryLine,
                                      );
                                      _copyText(ics, 'Exported .ICS VCALENDAR');
                                    },
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.chain,
                                    label: 'Chain to Start',
                                    tokens: t,
                                    onTap: c.chainResultToStart,
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.share,
                                    label: 'Copy Share Link',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      _copyText(c.buildShareLinkText(), 'Shareable link copied');
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrecisionDateField(
                label: 'Start Date',
                value: c.startDate,
                onChange: c.setStartDate,
                onToday: () => c.setStartDate(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => c.setOperation(OperationType.add),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: c.operation == OperationType.add ? t.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.plus,
                                size: 14,
                                color: c.operation == OperationType.add ? t.surface : t.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.operation == OperationType.add ? t.surface : t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: () => c.setOperation(OperationType.sub),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: c.operation == OperationType.sub ? t.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.minus,
                                size: 14,
                                color: c.operation == OperationType.sub ? t.surface : t.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Subtract',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.operation == OperationType.sub ? t.surface : t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DURATION OFFSET',
                    style: TextStyle(fontSize: 11, color: t.textMuted, letterSpacing: 0.7),
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: c.toggleYearsDial,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.showYearsDial ? t.accentSoft : t.surfaceAlt,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: c.showYearsDial ? t.accent : t.border),
                          ),
                          child: Text(
                            c.showYearsDial ? '− Years' : '+ Years',
                            style: TextStyle(
                              fontSize: 10,
                              color: c.showYearsDial ? t.accentText : t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      if (c.hasNonZeroOffset) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: c.resetOffsets,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            child: Row(
                              children: [
                                AppIcon(name: AppIconName.reset, size: 12, color: t.textMuted),
                                const SizedBox(width: 4),
                                Text('ZERO', style: TextStyle(fontSize: 10, color: t.textMuted)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (c.showYearsDial) ...[
                    Expanded(
                      child: PrecisionDialBox(
                        label: 'Years',
                        value: c.years,
                        onChange: c.setYears,
                        tokens: t,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Months',
                      value: c.months,
                      onChange: c.setMonths,
                      tokens: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Weeks',
                      value: c.weeks,
                      onChange: c.setWeeks,
                      tokens: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Days',
                      value: c.days,
                      onChange: c.setDays,
                      tokens: t,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppIcon(name: AppIconName.briefcase, size: 15, color: t.textSecondary),
                            const SizedBox(width: 8),
                            Text(
                              'Exclude Weekends & Holidays',
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                          ],
                        ),
                        _buildSwitch(
                          value: c.excludeNonWorking,
                          onChanged: (_) => c.toggleExcludeNonWorking(),
                          tokens: t,
                          disableAnim: disableAnim,
                        ),
                      ],
                    ),
                    if (c.excludeNonWorking) ...[
                      const SizedBox(height: 10),
                      Divider(color: t.border, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () => c.setWeekendRule(WeekendRule.satSun),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: c.weekendRule == WeekendRule.satSun ? t.surface : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: c.weekendRule == WeekendRule.satSun ? t.accent : Colors.transparent,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sat–Sun',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: c.weekendRule == WeekendRule.satSun ? t.accentText : t.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => c.setWeekendRule(WeekendRule.sunOnly),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: c.weekendRule == WeekendRule.sunOnly ? t.surface : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: c.weekendRule == WeekendRule.sunOnly ? t.accent : Colors.transparent,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sun Only',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: c.weekendRule == WeekendRule.sunOnly ? t.accentText : t.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: _openSettingsSheet,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              child: Text(
                                '${c.enabledHolidayCount} Holidays →',
                                style: TextStyle(fontSize: 11, color: t.accentText),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (c.months > 0 || c.years > 0) ...[
                      const SizedBox(height: 10),
                      Divider(color: t.border, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MONTH-END RULE',
                            style: TextStyle(fontSize: 10, color: t.textMuted),
                          ),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: t.border),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => c.setMonthEndRule(MonthEndRule.clamp),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 28,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: c.monthEndRule == MonthEndRule.clamp ? t.accent : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Clamp',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: c.monthEndRule == MonthEndRule.clamp ? t.surface : t.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => c.setMonthEndRule(MonthEndRule.overflow),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 28,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: c.monthEndRule == MonthEndRule.overflow ? t.accent : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Overflow',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: c.monthEndRule == MonthEndRule.overflow ? t.surface : t.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDifferenceMode(DateCalcColorTokens t, bool disableAnim) {
    final d = c.diffResult;
    final yPart = d.years > 0 ? '${d.years}y ' : '';
    final mPart = d.months > 0 ? '${d.months}m ' : '';
    final revPart = d.isReverse ? ' · reverse' : '';

    return Column(
      key: const ValueKey('mode-difference'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ELAPSED SPAN',
                          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0),
                        ),
                        _metaBadge(
                          'TARGET ${d.endMeta.isoWeek} · ${d.endMeta.quarter}',
                          t.surface,
                          t.accentText,
                          t.resultBorder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${d.totalDays}',
                          style: TextStyle(fontSize: 32, color: t.textPrimary),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'CALENDAR ${d.totalDays == 1 ? 'DAY' : 'DAYS'}',
                          style: TextStyle(fontSize: 14, color: t.accentText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$yPart$mPart${d.days}d (${d.totalWeeks}w ${d.remWeekDays}d)$revPart',
                      style: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox('WORK DAYS', '${d.businessDays}', t.accentText, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        _statBox('OFF / HOL', '${d.nonWorkingDays}', t.textSecondary, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        _statBox('TOTAL HRS', '${d.totalDays * 24}', t.textPrimary, t.surface, t.resultBorder),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ('MON', DateTime.monday),
                        ('FRI', DateTime.friday),
                        ('SAT', DateTime.saturday),
                        ('SUN', DateTime.sunday),
                      ].map((w) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: t.resultBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(w.$1, style: TextStyle(fontSize: 9, color: t.textMuted)),
                                Text('${d.weekdayCounts[w.$2] ?? 0}', style: TextStyle(fontSize: 11, color: t.accentText)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(
                              '${d.totalDays} days (${d.businessDays} work days)',
                              'Copied span summary',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.share,
                            label: 'SHARE',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(c.buildShareLinkText(), 'Shareable link copied'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.bookmark,
                            label: 'SAVE',
                            bg: t.accent,
                            fg: t.surface,
                            border: t.accent,
                            onTap: c.saveCurrentCalculationToTape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SPAN ENDPOINTS',
                    style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                  ),
                  InkWell(
                    onTap: () {
                      c.setDiffStart(DateCalcController.todayIso);
                      c.showToast('Anchored start to Today');
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('From Today', style: TextStyle(fontSize: 10, color: t.accentText)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PrecisionDateField(
                label: 'Start Date',
                value: c.diffStart,
                onChange: c.setDiffStart,
                onToday: () => c.setDiffStart(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 10),
              Center(
                child: InkWell(
                  onTap: c.swapDiffDates,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: t.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(name: AppIconName.swap, size: 14, color: t.textPrimary),
                        const SizedBox(width: 6),
                        Text('SWAP DATES', style: TextStyle(fontSize: 11, color: t.textPrimary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              PrecisionDateField(
                label: 'End Date',
                value: c.diffEnd,
                onChange: c.setDiffEnd,
                onToday: () => c.setDiffEnd(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Include end date (+1 day)', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                    _buildSwitch(
                      value: c.includeEndDate,
                      onChanged: (_) => c.toggleIncludeEndDate(),
                      tokens: t,
                      disableAnim: disableAnim,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgeMode(DateCalcColorTokens t, bool disableAnim) {
    final a = c.ageResult;
    final headerTitle = c.compareAgeMode
        ? 'AGE GAP COMPARISON'
        : a.isFutureBirth
            ? 'TIME UNTIL BIRTH'
            : 'CHRONOLOGICAL AGE';
    final badgeLabel = c.compareAgeMode
        ? a.olderLabel
        : '${a.zodiac} · ${a.bornWeekday.substring(0, 3).toUpperCase()}';

    return Column(
      key: const ValueKey('mode-age'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(headerTitle, style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0)),
                        _metaBadge(badgeLabel, t.surface, t.accentText, t.resultBorder),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!c.compareAgeMode) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('${a.years}', style: TextStyle(fontSize: 32, color: t.textPrimary)),
                          const SizedBox(width: 4),
                          Text('YRS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.months}', style: TextStyle(fontSize: 22, color: t.accentText)),
                          const SizedBox(width: 4),
                          Text('MOS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.days}', style: TextStyle(fontSize: 22, color: t.textSecondary)),
                          const SizedBox(width: 4),
                          Text('DAYS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total lived: ${a.totalDays} days (${a.totalWeeks} weeks)',
                        style: TextStyle(fontSize: 11, color: t.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.resultBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    AppIcon(name: AppIconName.cake, size: 16, color: t.accent),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(a.nextBdayFormatted, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                                        Text(
                                          'Next Birthday · ${a.nextBdayWeekday}',
                                          style: TextStyle(fontSize: 10, color: t.textMuted),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: t.accentSoft,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: t.resultBorder),
                                  ),
                                  child: Text(
                                    a.daysUntilNextBday == 0 ? 'TODAY' : 'IN ${a.daysUntilNextBday}D',
                                    style: TextStyle(fontSize: 11, color: t.accentText),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: a.yearProgressPct / 100.0,
                                minHeight: 6,
                                backgroundColor: t.surfaceAlt,
                                valueColor: AlwaysStoppedAnimation<Color>(t.accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.resultBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text('TURN AGE', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                const SizedBox(width: 8),
                                Container(
                                  width: 56,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: TextField(
                                    controller: _targetAgeController,
                                    onChanged: c.setTargetAgeYears,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    style: TextStyle(fontSize: 12, color: t.accentText),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${a.milestoneNumeric} (${a.milestoneWeekday})',
                                  style: TextStyle(fontSize: 11, color: t.textPrimary),
                                ),
                                Text(
                                  a.milestoneDiffDays >= 0
                                      ? 'in ${a.milestoneDiffDays} days'
                                      : '${a.milestoneDiffDays.abs()} days ago',
                                  style: TextStyle(fontSize: 10, color: t.textMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('${a.gapBreakdown.years}', style: TextStyle(fontSize: 32, color: t.textPrimary)),
                          const SizedBox(width: 4),
                          Text('YRS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.gapBreakdown.months}', style: TextStyle(fontSize: 22, color: t.accentText)),
                          const SizedBox(width: 4),
                          Text('MOS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.gapBreakdown.days}', style: TextStyle(fontSize: 22, color: t.textSecondary)),
                          const SizedBox(width: 4),
                          Text('DAYS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Exact age difference: ${a.gapBreakdown.totalDays} days (${a.gapBreakdown.totalWeeks} weeks)',
                        style: TextStyle(fontSize: 11, color: t.textMuted),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(
                              c.compareAgeMode
                                  ? 'Age gap: ${a.gapBreakdown.years}y ${a.gapBreakdown.months}m ${a.gapBreakdown.days}d (${a.gapBreakdown.totalDays} days)'
                                  : 'Age: ${a.years}y ${a.months}m ${a.days}d (${a.totalDays} days)',
                              'Copied age breakdown',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.share,
                            label: 'SHARE',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(c.buildShareLinkText(), 'Shareable link copied'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.bookmark,
                            label: 'SAVE',
                            bg: t.accent,
                            fg: t.surface,
                            border: t.accent,
                            onTap: c.saveCurrentCalculationToTape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    _buildSegmentOption(
                      label: 'SINGLE AGE',
                      active: !c.compareAgeMode,
                      tokens: t,
                      onTap: () => c.setCompareAgeMode(false),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => c.setCompareAgeMode(true),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.compareAgeMode ? t.surface : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.users,
                                size: 14,
                                color: c.compareAgeMode ? t.accentText : t.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'COMPARE GAP',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.compareAgeMode ? t.accentText : t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PrecisionDateField(
                label: c.compareAgeMode ? 'Person A Birth Date' : 'Date of Birth',
                value: c.birthDate,
                onChange: c.setBirthDate,
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 12),
              if (!c.compareAgeMode)
                PrecisionDateField(
                  label: 'Reference / As-Of Date',
                  value: c.asOfDate,
                  onChange: c.setAsOfDate,
                  onToday: () => c.setAsOfDate(DateCalcController.todayIso),
                  dateFormat: c.dateFormat,
                  tokens: t,
                )
              else
                PrecisionDateField(
                  label: 'Person B Birth Date',
                  value: c.secondBirthDate,
                  onChange: c.setSecondBirthDate,
                  dateFormat: c.dateFormat,
                  tokens: t,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedulesMode(DateCalcColorTokens t, bool disableAnim) {
    return Column(
      key: const ValueKey('mode-schedules'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.milestones),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Milestone Plan',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.recurring),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Events & Series',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (c.schedulesSubTab == SchedulesSubTab.milestones)
          _buildMilestonesCard(t, disableAnim)
        else
          _buildEventsAndSeriesCard(t),
      ],
    );
  }

  Widget _buildMilestonesCard(DateCalcColorTokens t, bool disableAnim) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MILESTONE SCHEDULE', style: TextStyle(fontSize: 12, color: t.textPrimary, letterSpacing: 0.6)),
                  Text('Auto-computed dates from anchor', style: TextStyle(fontSize: 11, color: t.textMuted)),
                ],
              ),
              InkWell(
                onTap: () => _copyText(c.buildMilestonesChecklistText(), 'Copied milestone checklist'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      AppIcon(name: AppIconName.copy, size: 14, color: t.surface),
                      const SizedBox(width: 6),
                      Text('COPY LIST', style: TextStyle(fontSize: 11, color: t.surface)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                Text('TEMPLATES', style: TextStyle(fontSize: 9, color: t.textMuted)),
                const SizedBox(width: 6),
                ...DateCalcEngine.milestoneTemplates.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => c.applyMilestoneTemplate(entry.key),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: t.border),
                        ),
                        child: Text(entry.value.label, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrecisionDateField(
            label: 'Anchor / Kickoff Date',
            value: c.projectStart,
            onChange: c.setProjectStart,
            onToday: () => c.setProjectStart(DateCalcController.todayIso),
            dateFormat: c.dateFormat,
            tokens: t,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Count working days only', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                _buildSwitch(
                  value: c.milestonesUseBizDays,
                  onChanged: (_) => c.toggleMilestonesUseBizDays(),
                  tokens: t,
                  disableAnim: disableAnim,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...c.computedMilestones.map((cm) {
            final item = cm.item;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.appBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSoft),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => c.toggleMilestoneCompleted(item.id),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: item.completed ? t.accent : t.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: item.completed ? t.accent : t.border),
                            ),
                            child: item.completed
                                ? Center(child: AppIcon(name: AppIconName.check, size: 13, color: t.surface))
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: item.completed ? t.textMuted : t.textPrimary,
                                    decoration:
                                        item.completed ? TextDecoration.lineThrough : TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  '+${item.offsetDays} ${c.milestonesUseBizDays ? 'work' : 'cal'} days',
                                  style: TextStyle(fontSize: 10, color: t.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(cm.formatted, style: TextStyle(fontSize: 11, color: t.accentText)),
                          Text(cm.weekdayShort, style: TextStyle(fontSize: 9, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => c.deleteMilestone(item),
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Center(
                            child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Divider(color: t.borderSoft, height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.border),
                  ),
                  child: TextField(
                    controller: _milestoneTitleController,
                    onChanged: c.setNewMilestoneTitle,
                    onSubmitted: (_) => c.addMilestone(),
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Milestone label...',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    Text('+', style: TextStyle(fontSize: 11, color: t.textMuted)),
                    SizedBox(
                      width: 36,
                      child: TextField(
                        controller: _milestoneOffsetController,
                        onChanged: c.setNewMilestoneOffset,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: TextStyle(fontSize: 12, color: t.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    Text('d', style: TextStyle(fontSize: 10, color: t.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: c.addMilestone,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text('Add', style: TextStyle(fontSize: 12, color: t.surface)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventsAndSeriesCard(DateCalcColorTokens t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                _buildSegmentOption(
                  label: 'RECURRING SERIES',
                  active: c.recurSubTab == RecurSubTab.recurring,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.recurring),
                ),
                _buildSegmentOption(
                  label: 'COUNTDOWNS (${c.pinnedEvents.length})',
                  active: c.recurSubTab == RecurSubTab.countdown,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.countdown),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (c.recurSubTab == RecurSubTab.recurring) ...[
            PrecisionDateField(
              label: 'Series Start Date',
              value: c.recurStart,
              onChange: c.setRecurStart,
              onToday: () => c.setRecurStart(DateCalcController.todayIso),
              dateFormat: c.dateFormat,
              tokens: t,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INTERVAL RULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<RecurringRuleType>(
                            value: c.recurRule,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurRule(val);
                            },
                            items: const [
                              DropdownMenuItem(value: RecurringRuleType.weekly, child: Text('Every Week')),
                              DropdownMenuItem(value: RecurringRuleType.biweekly, child: Text('Every 2 Weeks (Sprint)')),
                              DropdownMenuItem(value: RecurringRuleType.monthly, child: Text('Monthly (Same Date)')),
                              DropdownMenuItem(value: RecurringRuleType.monthEnd, child: Text('Last Day of Month')),
                              DropdownMenuItem(value: RecurringRuleType.firstMonday, child: Text('1st Monday of Month')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('COUNT', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: c.recurCount,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurCount(val);
                            },
                            items: [4, 5, 6, 8, 10, 12]
                                .map((n) => DropdownMenuItem<int>(value: n, child: Text('${n}x')))
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GENERATED SCHEDULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                InkWell(
                  onTap: () {
                    final txt = c.recurringSchedule
                        .map((r) => '#${r.index}: ${r.numeric} (${r.weekday})')
                        .join('\n');
                    _copyText(txt, 'Copied recurring schedule');
                  },
                  child: Text('COPY ALL', style: TextStyle(fontSize: 10, color: t.accentText)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...c.recurringSchedule.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: t.appBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSoft),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: t.accentSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('${item.index}', style: TextStyle(fontSize: 10, color: t.accentText)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(item.numeric, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                      ],
                    ),
                    Row(
                      children: [
                        Text(item.weekday, style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: t.borderSoft),
                          ),
                          child: Text(item.isoWeek, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            ...c.pinnedEvents.map((ev) {
              final diff = DateCalcEngine.getCalendarDiff(
                DateCalcEngine.parseIsoDate(DateCalcController.todayIso),
                DateCalcEngine.parseIsoDate(ev.date),
                inclusive: false,
              );
              final isPast = diff.isReverse && diff.totalDays > 0;
              final daysLabel = diff.totalDays == 0 ? 'TODAY' : '${diff.totalDays}D';
              final subLabel = diff.totalDays == 0
                  ? 'NOW'
                  : isPast
                      ? 'AGO'
                      : 'LEFT';
              final evDate = DateCalcEngine.parseIsoDate(ev.date);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [t.resultFrom, t.resultTo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.resultBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            '${DateCalcEngine.formatDateByPref(ev.date, c.dateFormat)} · ${DateCalcEngine.weekdayShort(evDate).toUpperCase()}',
                            style: TextStyle(fontSize: 10, color: t.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(daysLabel, style: TextStyle(fontSize: 16, color: t.accentText)),
                            Text(subLabel, style: TextStyle(fontSize: 9, color: t.textMuted)),
                          ],
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => c.deletePinnedEvent(ev.id),
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            Divider(color: t.borderSoft, height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: TextField(
                      controller: _eventTitleController,
                      onChanged: c.setNewEventTitle,
                      onSubmitted: (_) => c.addPinnedEvent(),
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Target event label...',
                        hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _pickDateField(
                    label: 'Countdown Event Date',
                    currentIso: c.newEventDate,
                    onPicked: c.setNewEventDate,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: Center(
                      child: Text(
                        DateCalcEngine.formatDateByPref(c.newEventDate, c.dateFormat),
                        style: TextStyle(fontSize: 11, color: t.textPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: c.addPinnedEvent,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('Pin Countdown Event', style: TextStyle(fontSize: 12, color: t.surface)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaBadge(String text, Color bg, Color fg, Color border) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, color: fg)),
    );
  }

  Widget _miniToggleButton({
    required String label,
    AppIconName? icon,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? tokens.accent : tokens.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? tokens.accent : tokens.resultBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AppIcon(name: icon, size: 12, color: active ? tokens.surface : tokens.accentText),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: active ? tokens.surface : tokens.accentText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jumpChip({
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
    bool accent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: tokens.resultBorder),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 9, color: accent ? tokens.accentText : tokens.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _overflowMenuItem({
    required AppIconName icon,
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            AppIcon(name: icon, size: 15, color: tokens.accentText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 12, color: tokens.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color valColor, Color bg, Color border) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 9, color: valColor.withOpacity(0.75))),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 14, color: valColor)),
          ],
        ),
      ),
    );
  }

  Widget _actionPill({
    required AppIconName icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(name: icon, size: 14, color: fg),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 11, color: fg)),
          ],
        ),
      ),
    );
  }
}

// --- Root Application ---
class DateCalcScreen extends StatefulWidget {
  final bool darkMode;
  const DateCalcScreen({super.key, this.darkMode = false});

  @override
  State<DateCalcScreen> createState() => _DateCalcScreenState();
}

class _DateCalcScreenState extends State<DateCalcScreen> {
  late final DateCalcController _controller = DateCalcController()
    ..setAppearanceMode(widget.darkMode ? AppearanceMode.dark : AppearanceMode.light);

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final tokens = _controller.tokens;
        final mode = _controller.appearanceMode;
        return MaterialApp(
          title: 'Date Calc',
          debugShowCheckedModeBanner: false,
          theme: DateCalcTheme.buildMaterialTheme(tokens, mode),
          home: DateCalcHomeScreen(controller: _controller),
        );
      },
    );
  }
}