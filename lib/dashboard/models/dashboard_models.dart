import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../calendar/calendar_models.dart' show computePanchang;

class SmartCommandSuggestion {
  final String title;
  final String subtitle;
  final IconData lucideIcon;
  final Color accentColor;
  final VoidCallback onExecute;

  const SmartCommandSuggestion({
    required this.title,
    required this.subtitle,
    required this.lucideIcon,
    required this.accentColor,
    required this.onExecute,
  });
}

class SearchMatchResult {
  final String id;
  final String name;
  final String subtitle;
  final String toolId;
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final Color accentColor;
  final String? glyphKey;
  final VoidCallback onTap;

  const SearchMatchResult({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.toolId,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.accentColor,
    this.glyphKey,
    required this.onTap,
  });
}

enum ToolCategory {
  all('All'),
  finance('Finance'),
  productivity('Productivity'),
  utilities('Utilities');

  final String label;
  const ToolCategory(this.label);
}

class SutradhaarToolItem {
  final String id;
  final String name;
  final ToolCategory category;
  final String componentName;
  final List<Color> gradientColors;
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final String glyphKey;
  final bool isComingSoon;

  const SutradhaarToolItem({
    required this.id,
    required this.name,
    required this.category,
    required this.componentName,
    required this.gradientColors,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.glyphKey,
    this.isComingSoon = false,
  });
}

const List<SutradhaarToolItem> kAllSutradhaarTools = [
  SutradhaarToolItem(
    id: 'calculator',
    name: 'Calculator',
    category: ToolCategory.utilities,
    componentName: 'CalculatorTool',
    gradientColors: [Color(0xFFFBBF24), Color(0xFFEA580C)],
    lucideIcon: LucideIcons.calculator,
    fallbackIcon: Icons.calculate_rounded,
    glyphKey: 'calculator',
  ),
  SutradhaarToolItem(
    id: 'calendar',
    name: 'Calendar',
    category: ToolCategory.productivity,
    componentName: 'CalendarTool',
    gradientColors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
    lucideIcon: LucideIcons.calendar,
    fallbackIcon: Icons.calendar_today_rounded,
    glyphKey: 'calendar',
  ),
  SutradhaarToolItem(
    id: 'converter',
    name: 'Unit & FX',
    category: ToolCategory.finance,
    componentName: 'UnitFxTool',
    gradientColors: [Color(0xFF22D3EE), Color(0xFF0D9488)],
    lucideIcon: LucideIcons.arrowLeftRight,
    fallbackIcon: Icons.swap_horiz_rounded,
    glyphKey: 'converter',
  ),
  SutradhaarToolItem(
    id: 'budget',
    name: 'Budget Tracker',
    category: ToolCategory.finance,
    componentName: 'BudgetTrackerTool',
    gradientColors: [Color(0xFFA3E635), Color(0xFF059669)],
    lucideIcon: LucideIcons.wallet,
    fallbackIcon: Icons.account_balance_wallet_rounded,
    glyphKey: 'budget',
  ),
  SutradhaarToolItem(
    id: 'timer',
    name: 'Timer',
    category: ToolCategory.productivity,
    componentName: 'TimerTool',
    gradientColors: [Color(0xFFFB7185), Color(0xFFDB2777)],
    lucideIcon: LucideIcons.timer,
    fallbackIcon: Icons.timer_rounded,
    glyphKey: 'timer',
  ),
  SutradhaarToolItem(
    id: 'stopwatch',
    name: 'Stopwatch',
    category: ToolCategory.productivity,
    componentName: 'StopwatchTool',
    gradientColors: [Color(0xFFA78BFA), Color(0xFF4F46E5)],
    lucideIcon: LucideIcons.watch,
    fallbackIcon: Icons.watch_later_rounded,
    glyphKey: 'stopwatch',
  ),
  SutradhaarToolItem(
    id: 'khata',
    name: 'Khata',
    category: ToolCategory.finance,
    componentName: 'KhataTool',
    gradientColors: [Color(0xFF34D399), Color(0xFF15803D)],
    lucideIcon: LucideIcons.bookOpen,
    fallbackIcon: Icons.menu_book_rounded,
    glyphKey: 'khata',
  ),
  SutradhaarToolItem(
    id: 'vault',
    name: 'Vault',
    category: ToolCategory.utilities,
    componentName: 'VaultTool',
    gradientColors: [Color(0xFFFBBF24), Color(0xFFCA8A04)],
    lucideIcon: LucideIcons.shield,
    fallbackIcon: Icons.shield_rounded,
    glyphKey: 'vault',
  ),
  SutradhaarToolItem(
    id: 'emi',
    name: 'Loan EMI',
    category: ToolCategory.finance,
    componentName: 'LoanEmiTool',
    gradientColors: [Color(0xFF3B82F6), Color(0xFF4338CA)],
    lucideIcon: LucideIcons.percent,
    fallbackIcon: Icons.percent_rounded,
    glyphKey: 'emi',
  ),
  SutradhaarToolItem(
    id: 'discount',
    name: 'Discount',
    category: ToolCategory.finance,
    componentName: 'DiscountTool',
    gradientColors: [Color(0xFFEC4899), Color(0xFFE11D48)],
    lucideIcon: LucideIcons.tag,
    fallbackIcon: Icons.local_offer_rounded,
    glyphKey: 'discount',
  ),
  SutradhaarToolItem(
    id: 'split',
    name: 'Split Bill',
    category: ToolCategory.finance,
    componentName: 'SplitBillTool',
    gradientColors: [Color(0xFF2DD4BF), Color(0xFF0891B2)],
    lucideIcon: LucideIcons.users,
    fallbackIcon: Icons.group_rounded,
    glyphKey: 'split',
  ),
  SutradhaarToolItem(
    id: 'warranty',
    name: 'Warranty',
    category: ToolCategory.utilities,
    componentName: 'WarrantyTool',
    gradientColors: [Color(0xFFFB923C), Color(0xFFDC2626)],
    lucideIcon: LucideIcons.shieldCheck,
    fallbackIcon: Icons.verified_user_rounded,
    glyphKey: 'warranty',
  ),
  SutradhaarToolItem(
    id: 'mandi',
    name: 'Mandi Bhav',
    category: ToolCategory.finance,
    componentName: 'MandiBhavTool',
    gradientColors: [Color(0xFF84CC16), Color(0xFF16A34A)],
    lucideIcon: LucideIcons.sprout,
    fallbackIcon: Icons.eco_rounded,
    glyphKey: 'mandi',
  ),
  SutradhaarToolItem(
    id: 'qr',
    name: 'QR Hub',
    category: ToolCategory.utilities,
    componentName: 'QrHubTool',
    gradientColors: [Color(0xFFA855F7), Color(0xFF4F46E5)],
    lucideIcon: LucideIcons.qrCode,
    fallbackIcon: Icons.qr_code_2_rounded,
    glyphKey: 'qr',
  ),
  SutradhaarToolItem(
    id: 'flashlight',
    name: 'Flashlight',
    category: ToolCategory.utilities,
    componentName: 'FlashlightTool',
    gradientColors: [Color(0xFFFBBF24), Color(0xFFD97706)],
    lucideIcon: LucideIcons.flashlight,
    fallbackIcon: Icons.flashlight_on_rounded,
    glyphKey: 'flashlight',
  ),
  SutradhaarToolItem(
    id: 'datecalc',
    name: 'Date Calc',
    category: ToolCategory.productivity,
    componentName: 'DateCalcTool',
    gradientColors: [Color(0xFF0EA5E9), Color(0xFF0891B2)],
    lucideIcon: LucideIcons.calendarDays,
    fallbackIcon: Icons.date_range_rounded,
    glyphKey: 'datecalc',
  ),
  SutradhaarToolItem(
    id: 'history',
    name: 'History',
    category: ToolCategory.utilities,
    componentName: 'HistoryTool',
    gradientColors: [Color(0xFF94A3B8), Color(0xFF475569)],
    lucideIcon: LucideIcons.history,
    fallbackIcon: Icons.history_rounded,
    glyphKey: 'history',
  ),
  SutradhaarToolItem(
    id: 'notes',
    name: 'Notes',
    category: ToolCategory.productivity,
    componentName: 'NotesTool',
    gradientColors: [Color(0xFFFACC15), Color(0xFFD97706)],
    lucideIcon: LucideIcons.fileText,
    fallbackIcon: Icons.description_rounded,
    glyphKey: 'notes',
  ),
  SutradhaarToolItem(
    id: 'habits',
    name: 'Habits',
    category: ToolCategory.productivity,
    componentName: 'HabitHubApp',
    gradientColors: [Color(0xFFA3E635), Color(0xFF38BDF8), Color(0xFF6366F1)],
    lucideIcon: LucideIcons.circleCheck,
    fallbackIcon: Icons.check_circle_rounded,
    glyphKey: 'habits',
  ),
  SutradhaarToolItem(
    id: 'doc_vault',
    name: 'Pahchan Vault',
    category: ToolCategory.utilities,
    componentName: 'DocVaultTool',
    gradientColors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
    lucideIcon: LucideIcons.fileKey2,
    fallbackIcon: Icons.badge_rounded,
    glyphKey: 'doc_vault',
  ),
  SutradhaarToolItem(
    id: 'astrology',
    name: 'Rashifal & Astro',
    category: ToolCategory.productivity,
    componentName: 'AstrologyTool',
    gradientColors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    lucideIcon: LucideIcons.sparkles,
    fallbackIcon: Icons.auto_awesome_rounded,
    glyphKey: 'astrology',
  ),
  SutradhaarToolItem(
    id: 'money_counter',
    name: 'Cash Counter',
    category: ToolCategory.finance,
    componentName: 'MoneyCounterTool',
    gradientColors: [Color(0xFF84CC16), Color(0xFF16A34A)],
    lucideIcon: LucideIcons.banknote,
    fallbackIcon: Icons.payments_rounded,
    glyphKey: 'money_counter',
  ),
  SutradhaarToolItem(
    id: 'study_tracker',
    name: 'Study Tracker',
    category: ToolCategory.productivity,
    componentName: 'StudyTrackerTool',
    gradientColors: [Color(0xFFF97316), Color(0xFF3B82F6)],
    lucideIcon: LucideIcons.graduationCap,
    fallbackIcon: Icons.school_rounded,
    glyphKey: 'study_tracker',
  ),
  SutradhaarToolItem(
    id: 'find_phone',
    name: 'Find Phone',
    category: ToolCategory.utilities,
    componentName: 'FindPhoneTool',
    gradientColors: [Color(0xFFEC4899), Color(0xFFBE185D)],
    lucideIcon: LucideIcons.phoneCall,
    fallbackIcon: Icons.phone_android_rounded,
    glyphKey: 'find_phone',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'translator',
    name: 'Translator',
    category: ToolCategory.utilities,
    componentName: 'TranslatorTool',
    gradientColors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
    lucideIcon: LucideIcons.languages,
    fallbackIcon: Icons.translate_rounded,
    glyphKey: 'translator',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'fuel_calc',
    name: 'Fuel & Range',
    category: ToolCategory.finance,
    componentName: 'FuelCalcTool',
    gradientColors: [Color(0xFFF97316), Color(0xFFC2410C)],
    lucideIcon: LucideIcons.fuel,
    fallbackIcon: Icons.local_gas_station_rounded,
    glyphKey: 'fuel_calc',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'gold_rate',
    name: 'Gold Rates',
    category: ToolCategory.finance,
    componentName: 'GoldRateTool',
    gradientColors: [Color(0xFFEAB308), Color(0xFFA16207)],
    lucideIcon: LucideIcons.coins,
    fallbackIcon: Icons.monetization_on_rounded,
    glyphKey: 'gold_rate',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'speedometer',
    name: 'GPS Speedo',
    category: ToolCategory.utilities,
    componentName: 'SpeedometerTool',
    gradientColors: [Color(0xFF06B6D4), Color(0xFF0E7490)],
    lucideIcon: LucideIcons.gauge,
    fallbackIcon: Icons.speed_rounded,
    glyphKey: 'speedometer',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'doc_scanner',
    name: 'Doc Scanner',
    category: ToolCategory.productivity,
    componentName: 'DocScannerTool',
    gradientColors: [Color(0xFF10B981), Color(0xFF047857)],
    lucideIcon: LucideIcons.scanLine,
    fallbackIcon: Icons.document_scanner_rounded,
    glyphKey: 'doc_scanner',
    isComingSoon: true,
  ),
  SutradhaarToolItem(
    id: 'fd_calculator',
    name: 'FD & SIP',
    category: ToolCategory.finance,
    componentName: 'FdCalcTool',
    gradientColors: [Color(0xFF6366F1), Color(0xFF4338CA)],
    lucideIcon: LucideIcons.trendingUp,
    fallbackIcon: Icons.show_chart_rounded,
    glyphKey: 'fd_calculator',
    isComingSoon: true,
  ),
];

const List<String> kDefaultPinnedToolIds = [
  'calculator',
  'khata',
  'budget',
  'notes',
  'vault',
  'qr',
  'timer',
  'mandi',
  'flashlight',
  'calendar',
  'converter',
  'datecalc',
];

class HabitItem {
  final String id;
  final String label;
  final String meta;
  final String emoji;
  final bool done;
  final Color ringColor;
  final double currentValue;
  final double targetValue;

  const HabitItem({
    required this.id,
    required this.label,
    required this.meta,
    required this.emoji,
    required this.done,
    required this.ringColor,
    this.currentValue = 0,
    this.targetValue = 1,
  });

  HabitItem copyWith({
    bool? done,
    double? currentValue,
    String? meta,
  }) =>
      HabitItem(
        id: id,
        label: label,
        meta: meta ?? this.meta,
        emoji: emoji,
        done: done ?? this.done,
        ringColor: ringColor,
        currentValue: currentValue ?? this.currentValue,
        targetValue: targetValue,
      );
}

class PanchangInfo {
  final String tithi;
  final String nakshatra;
  final String paksha;
  final String sunrise;
  final String sunset;
  final String rahuKaal;
  final String muhurat;

  const PanchangInfo({
    required this.tithi,
    required this.nakshatra,
    required this.paksha,
    required this.sunrise,
    required this.sunset,
    required this.rahuKaal,
    required this.muhurat,
  });
}

class FestivalInfo {
  final String name;
  final String badge;
  final String note;

  const FestivalInfo({
    required this.name,
    required this.badge,
    required this.note,
  });
}

class CalendarEventItem {
  final String id;
  final String title;
  final String time;
  final String category;

  const CalendarEventItem({
    required this.id,
    required this.title,
    required this.time,
    required this.category,
  });
}

class TimelineDayItem {
  final String iso;
  final DateTime date;
  final String label;
  final int num;
  final String month;
  final int year;
  final bool isToday;
  final String full;
  final PanchangInfo panchang;
  final FestivalInfo? festival;
  final List<CalendarEventItem> events;

  const TimelineDayItem({
    required this.iso,
    required this.date,
    required this.label,
    required this.num,
    required this.month,
    required this.year,
    required this.isToday,
    required this.full,
    required this.panchang,
    required this.festival,
    required this.events,
  });
}

class DashboardWidgetConfig {
  final String id;
  final String label;
  final bool visible;

  const DashboardWidgetConfig({
    required this.id,
    required this.label,
    required this.visible,
  });

  DashboardWidgetConfig copyWith({bool? visible}) => DashboardWidgetConfig(
        id: id,
        label: label,
        visible: visible ?? this.visible,
      );
}

class QuickNoteItem {
  final String id;
  final String title;
  final String snippet;
  final String tag;
  final bool pinned;
  final bool locked;
  final int words;
  final String updated;

  const QuickNoteItem({
    required this.id,
    required this.title,
    required this.snippet,
    required this.tag,
    required this.pinned,
    required this.locked,
    required this.words,
    required this.updated,
  });
}

class ActivityFeedItem {
  final String id;
  final String toolId;
  final String label;
  final String meta;
  final String time;

  const ActivityFeedItem({
    required this.id,
    required this.toolId,
    required this.label,
    required this.meta,
    required this.time,
  });
}

class NotificationItem {
  final String id;
  final String title;
  final String desc;
  final String tag;
  final Color accentColor;
  final String toolId;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.desc,
    required this.tag,
    required this.accentColor,
    required this.toolId,
  });
}

class ToastMessage {
  final String msg;
  final String icon;
  final int nonce;

  const ToastMessage({required this.msg, required this.icon, required this.nonce});
}

class SutradhaarTokens {
  final bool isDark;

  const SutradhaarTokens(this.isDark);

  Color get outerBackdropTop =>
      isDark ? const Color(0xFF040508) : const Color(0xFFE2E8F0);
  Color get outerBackdropBottom =>
      isDark ? const Color(0xFF040508) : const Color(0xFFF7FEE7);

  Color get chassisBg =>
      isDark ? const Color(0xFF090B10) : const Color(0xFFF4F6FA);
  Color get chassisBorder =>
      isDark ? const Color(0xFF1B2030) : const Color(0xFFFFFFFF);
  Color get headerBg => isDark
      ? const Color(0xFF090B10).withValues(alpha: 0.88)
      : const Color(0xFFF4F6FA).withValues(alpha: 0.92);

  Color get cardBg => isDark ? const Color(0xFF161B28) : const Color(0xFFFFFFFF);
  Color get border => cardBorder;

  List<Color> get cardGradient => isDark
      ? const [Color(0xFF161B28), Color(0xFF0D1019)]
      : const [Color(0xFFFFFFFF), Color(0xFFF6F8FC)];

  List<Color> get heroGradient => isDark
      ? const [Color(0xFF151A28), Color(0xFF0B0E17)]
      : const [Color(0xFFFFFFFF), Color(0xFFF1F5FB)];

  Color get cardBorder => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : const Color(0xFFE2E8F0);
  Color get heroBorder => isDark
      ? const Color(0xFFA3E635).withValues(alpha: 0.25)
      : const Color(0xFFCBD5E1);

  Color get surfaceSubtle => isDark
      ? Colors.white.withValues(alpha: 0.04)
      : const Color(0xFFF1F5F9);
  Color get surfaceInput => isDark
      ? const Color(0xFF090B10).withValues(alpha: 0.92)
      : const Color(0xFFFFFFFF);
  Color get sheetBg =>
      isDark ? const Color(0xFF101420) : const Color(0xFFFFFFFF);

  Color get textPrimary =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get textSecondary =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  Color get textMuted =>
      isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);

  Color get accentLime =>
      isDark ? const Color(0xFFA3E635) : const Color(0xFF4D7C0F);
  Color get onLimeButton => const Color(0xFF090B10);
  Color get accentCyan =>
      isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1);
  Color get accentAmber =>
      isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
  Color get accentRose =>
      isDark ? const Color(0xFFFB7185) : const Color(0xFFBE123C);
  Color get accentOrange =>
      isDark ? const Color(0xFFFB923C) : const Color(0xFFC2410C);
  Color get accentViolet =>
      isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
  Color get accentEmerald =>
      isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
  Color get accentTeal =>
      isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
}

class SutradhaarFeedback {
  SutradhaarFeedback._();

  static Future<void> tap({bool reducedMotion = false}) async {
    try {
      if (reducedMotion) {
        await HapticFeedback.selectionClick();
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (_) {}
  }

  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> medium() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> success() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> alert() async {
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }
}

class SutradhaarTimelineBuilder {
  static String get todayIso {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static List<TimelineDayItem> buildTimeline() {
    const dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const fullDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const nakshatras = [
      'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra',
      'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni',
      'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha',
      'Jyeshtha', 'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana',
      'Dhanishta', 'Shatabhisha', 'Purva Bhadrapada', 'Uttara Bhadrapada',
      'Revati'
    ];
    const tithiCycle = [
      'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi',
      'Saptami', 'Ashtami', 'Navami', 'Dashami', 'Ekadashi', 'Dwadashi',
      'Trayodashi', 'Chaturdashi', 'Amavasya', 'Pratipada', 'Dwitiya',
      'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi', 'Saptami', 'Ashtami',
      'Navami', 'Dashami', 'Ekadashi', 'Dwadashi', 'Trayodashi',
      'Chaturdashi', 'Purnima'
    ];
    const rahuByDow = [
      '04:03 PM – 05:22 PM',
      '08:12 AM – 09:31 AM',
      '02:44 PM – 04:03 PM',
      '12:08 PM – 01:26 PM',
      '01:26 PM – 02:44 PM',
      '10:50 AM – 12:09 PM',
      '09:32 AM – 10:51 AM',
    ];

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - 14);
    final end = DateTime(now.year, now.month, now.day + 30);
    final List<TimelineDayItem> days = [];
    int idx = 0;

    for (DateTime d = start;
        !d.isAfter(end);
        d = DateTime(d.year, d.month, d.day + 1)) {
      final y = d.year;
      final m = d.month;
      final dateNum = d.day;
      final dow = d.weekday % 7;
      final iso =
          '$y-${m.toString().padLeft(2, '0')}-${dateNum.toString().padLeft(2, '0')}';
      final isToday = iso == todayIso;

      final p = computePanchang(d);
      final fullDay = fullDayNames[dow];
      final mShort = monthShort[m - 1];

      days.add(
        TimelineDayItem(
          iso: iso,
          date: DateTime(y, m, dateNum),
          label: isToday ? 'TODAY' : dayNames[dow],
          num: dateNum,
          month: mShort,
          year: y,
          isToday: isToday,
          full: '$fullDay, $dateNum $mShort $y',
          panchang: PanchangInfo(
            tithi: p.tithi,
            nakshatra: p.nakshatra,
            paksha: p.paksha,
            sunrise: p.sunrise,
            sunset: p.sunset,
            rahuKaal: p.rahuKaal,
            muhurat: p.abhijitMuhurat,
          ),
          festival: p.isVrat
              ? FestivalInfo(
                  name: p.vratLabel,
                  badge: 'Vrat / Festival',
                  note: p.lunarMonth,
                )
              : null,
          events: const [],
        ),
      );
      idx += 1;
    }

    return days;
  }
}
