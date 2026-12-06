import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../calendar_core.dart' as core;
import '../history/state/history_controller.dart';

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

  const SutradhaarToolItem({
    required this.id,
    required this.name,
    required this.category,
    required this.componentName,
    required this.gradientColors,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.glyphKey,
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
    glyphKey: 'copilot',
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

    const specialFestivals = <String, FestivalInfo>{
      '2026-11-24': FestivalInfo(
        name: 'Kartik Purnima & Dev Deepawali',
        badge: 'Major Festival',
        note: 'Sacred Ganga Snan & evening Deepdaan lighting.',
      ),
      '2026-11-27': FestivalInfo(
        name: 'Sankashti Chaturthi',
        badge: 'Ganesh Vrat',
        note: 'Moonrise Puja at 08:42 PM.',
      ),
      '2026-12-03': FestivalInfo(
        name: 'Guru Pushya Yog',
        badge: 'Auspicious Day',
        note: 'Favorable day for new investments, gold & ledger openings.',
      ),
      '2026-12-04': FestivalInfo(
        name: 'Utpanna Ekadashi',
        badge: 'Vrat & Festival',
        note: 'Sacred Vishnu fasting day • Parana tomorrow morning.',
      ),
      '2026-12-06': FestivalInfo(
        name: 'Ravi Pradosh Vrat',
        badge: 'Shiva Puja',
        note: 'Pradosh Kaal worship window: 05:24 PM – 08:06 PM.',
      ),
      '2026-12-08': FestivalInfo(
        name: 'Margashirsha Amavasya',
        badge: 'Pitru & Daan',
        note: 'Auspicious morning bath, charity & peace prayers.',
      ),
      '2026-12-14': FestivalInfo(
        name: 'Vivah Panchami',
        badge: 'Auspicious Festival',
        note: 'Celebration of Shri Ram & Mata Sita Vivah Utsav.',
      ),
      '2026-12-20': FestivalInfo(
        name: 'Mokshada Ekadashi & Gita Jayanti',
        badge: 'Sacred Vrat',
        note: 'Bhagavad Gita recitation & Ekadashi fasting.',
      ),
      '2026-12-24': FestivalInfo(
        name: 'Margashirsha Purnima & Dattatreya Jayanti',
        badge: 'Purnima Vrat',
        note: 'Full moon Satyanarayan Katha & evening Arghya.',
      ),
      '2026-12-25': FestivalInfo(
        name: 'Christmas Day',
        badge: 'Holiday',
        note: 'Public holiday • Festive family & community day.',
      ),
      '2027-01-01': FestivalInfo(
        name: 'New Year 2027',
        badge: 'New Year',
        note: 'Fresh annual budget goals, resolutions & calendar reset.',
      ),
      '2027-01-03': FestivalInfo(
        name: 'Saphala Ekadashi',
        badge: 'Vrat & Festival',
        note: 'First Ekadashi of 2027 • Auspicious for new beginnings.',
      ),
      '2027-01-14': FestivalInfo(
        name: 'Makar Sankranti & Uttarayan',
        badge: 'Harvest Festival',
        note: 'Sun enters Capricorn • Til-Gud Daan & Kite festival.',
      ),
    };

    const presetEvents = <String, List<CalendarEventItem>>{
      '2026-11-24': [
        CalendarEventItem(
          id: 'ev-1124',
          title: 'Dev Deepawali Evening Diya Lighting',
          time: '06:30 PM',
          category: 'Festival',
        ),
      ],
      '2026-11-30': [
        CalendarEventItem(
          id: 'ev-1130',
          title: 'November Expense & GST Closing',
          time: '05:30 PM',
          category: 'Work',
        ),
      ],
      '2026-12-02': [
        CalendarEventItem(
          id: 'e21',
          title: 'Monthly Budget Reconciliation',
          time: '05:00 PM',
          category: 'Work',
        ),
      ],
      '2026-12-03': [
        CalendarEventItem(
          id: 'e31',
          title: 'Supplier Udhaar Settlement',
          time: '03:15 PM',
          category: 'Work',
        ),
        CalendarEventItem(
          id: 'e32',
          title: 'Guru Pushya Gold Muhurat',
          time: '12:00 PM',
          category: 'Festival',
        ),
      ],
      '2026-12-04': [
        CalendarEventItem(
          id: 'e41',
          title: 'Client GST & Khata Review',
          time: '11:30 AM',
          category: 'Work',
        ),
        CalendarEventItem(
          id: 'e42',
          title: 'Utpanna Ekadashi Puja & Vrat',
          time: '06:30 PM',
          category: 'Festival',
        ),
        CalendarEventItem(
          id: 'e43',
          title: 'Renew ThinkPad Warranty Reminder',
          time: '08:00 PM',
          category: 'Reminder',
        ),
      ],
      '2026-12-05': [
        CalendarEventItem(
          id: 'e51',
          title: 'Mandi Rate Check & Grocery Run',
          time: '10:00 AM',
          category: 'Personal',
        ),
        CalendarEventItem(
          id: 'e52',
          title: 'ThinkPad Warranty Expiry Alert',
          time: '04:00 PM',
          category: 'Reminder',
        ),
      ],
      '2026-12-06': [
        CalendarEventItem(
          id: 'e61',
          title: 'Pradosh Kaal Shiva Abhishek',
          time: '05:45 PM',
          category: 'Festival',
        ),
        CalendarEventItem(
          id: 'e62',
          title: 'Family Dinner',
          time: '08:00 PM',
          category: 'Personal',
        ),
      ],
      '2026-12-10': [
        CalendarEventItem(
          id: 'ev-1210',
          title: 'Lenovo ThinkPad Warranty Final Day',
          time: '11:00 AM',
          category: 'Reminder',
        ),
      ],
      '2026-12-14': [
        CalendarEventItem(
          id: 'ev-1214',
          title: 'Vivah Panchami Temple Visit',
          time: '06:00 PM',
          category: 'Festival',
        ),
      ],
      '2026-12-20': [
        CalendarEventItem(
          id: 'ev-1220',
          title: 'Gita Jayanti Parayan',
          time: '09:30 AM',
          category: 'Festival',
        ),
      ],
      '2027-01-01': [
        CalendarEventItem(
          id: 'ev-0101',
          title: '2027 Financial & Habit Goal Setup',
          time: '10:00 AM',
          category: 'Personal',
        ),
      ],
      '2027-01-14': [
        CalendarEventItem(
          id: 'ev-0114',
          title: 'Makar Sankranti Khichdi & Daan',
          time: '09:00 AM',
          category: 'Festival',
        ),
      ],
    };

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

      final cyclePos = (((idx - 14 + 10) % 30) + 30) % 30;
      final isShukla = cyclePos >= 15;
      final paksha = isShukla ? 'Shukla Paksha' : 'Krishna Paksha';
      final masa = (m == 11 && dateNum <= 24)
          ? 'Kartika'
          : ((m == 12 && dateNum >= 25) || m == 1)
              ? 'Pausha'
              : 'Margashirsha';
      final tithiName = tithiCycle[cyclePos];
      final nakIndex = (((idx - 14 + 13) % 27) + 27) % 27;

      final sunriseMin = math.min(59, 44 + (idx * 0.45).floor());
      final sunsetMin = math.max(21, 28 - (math.min(idx, 25) * 0.25).floor());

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
            tithi: '$masa ${isShukla ? 'Shukla' : 'Krishna'} $tithiName',
            nakshatra: nakshatras[nakIndex],
            paksha: paksha,
            sunrise: '06:${sunriseMin.toString().padLeft(2, '0')} AM',
            sunset: '05:${sunsetMin.toString().padLeft(2, '0')} PM',
            rahuKaal: rahuByDow[dow],
            muhurat: '11:48 AM – 12:30 PM',
          ),
          festival: specialFestivals[iso],
          events: presetEvents[iso] ?? const [],
        ),
      );
      idx += 1;
    }

    return days;
  }
}

class SutradhaarController extends ChangeNotifier {
  final void Function(String toolId, SutradhaarToolItem tool)? onLaunchTool;
  final void Function(String dateIso, String title, String time, String category)? onAddCalendarEvent;

  SutradhaarController({this.onLaunchTool, this.onAddCalendarEvent}) {
    _clockTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      refreshClock();
    });
  }

  void refreshClock() {
    final now = DateTime.now();
    final prevDay =
        '${_nowTime.year}-${_nowTime.month.toString().padLeft(2, '0')}-${_nowTime.day.toString().padLeft(2, '0')}';
    final nextDay =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final minuteChanged =
        _nowTime.minute != now.minute || _nowTime.hour != now.hour || prevDay != nextDay;
    _nowTime = now;
    if (prevDay != nextDay) {
      if (_lastSyncedCalendar != null) {
        syncFromCalendar(_lastSyncedCalendar!);
      } else {
        timelineDays = SutradhaarTimelineBuilder.buildTimeline();
        _selectedDateIso = nextDay;
      }
    }
    if (minuteChanged) {
      notifyListeners();
    }
  }

  Timer? _clockTimer;
  Timer? _toastTimer;
  Timer? _upiResetTimer;

  @override
  void dispose() {
    _clockTimer?.cancel();
    _toastTimer?.cancel();
    _upiResetTimer?.cancel();
    super.dispose();
  }

  bool _isDark = false;
  bool get isDark => _isDark;
  SutradhaarTokens get tokens => SutradhaarTokens(_isDark);

  int _navIndex = 0;
  int get navIndex => _navIndex;

  SutradhaarToolItem? _activeTool;
  SutradhaarToolItem? get activeTool => _activeTool;

  ToolCategory _toolCategory = ToolCategory.all;
  ToolCategory get toolCategory => _toolCategory;

  String _toolQuery = '';
  String get toolQuery => _toolQuery;

  String _commandInput = '';
  String get commandInput => _commandInput;

  String _selectedDateIso = SutradhaarTimelineBuilder.todayIso;
  String get selectedDateIso => _selectedDateIso;

  String? _todayScrollDirection;
  String? get todayScrollDirection => _todayScrollDirection;

  bool _upiCopied = false;
  bool get upiCopied => _upiCopied;

  ToastMessage? _toast;
  ToastMessage? get toast => _toast;
  int _toastNonce = 0;

  int _calcLaunchCount = 0;
  int get calcLaunchCount => _calcLaunchCount;

  // Live synced tool summaries
  double _budgetBalance = 0;
  double get budgetBalance => _budgetBalance;
  double _budgetSpent = 0;
  double get budgetSpent => _budgetSpent;
  double _khataGet = 0;
  double get khataGet => _khataGet;
  double _khataGive = 0;
  double get khataGive => _khataGive;
  int _habitStreak = 4;
  int get habitStreak => _habitStreak;
  int _realDoneCount = 0;
  String _warrantyAlertTitle = 'No expiring warranties';
  String get warrantyAlertTitle => _warrantyAlertTitle;
  int _warrantyAlertCount = 0;
  int get warrantyAlertCount => _warrantyAlertCount;
  List<QuickNoteItem> _liveNotes = const [];

  Future<void> syncFromStorage({int calendarDoneCount = 0}) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 0. Pinned Quick Apps & Real App-Open Daily Streak
      final savedPinned = prefs.getStringList('sutradhaar_pinned_quick_apps_v1');
      if (savedPinned != null && savedPinned.isNotEmpty) {
        _pinnedIds = savedPinned;
      }
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final lastOpen = prefs.getString('sutradhaar_last_open_date');
      int streak = prefs.getInt('sutradhaar_app_streak_count') ?? 1;
      if (lastOpen != todayStr) {
        if (lastOpen != null) {
          final lastDt = DateTime.tryParse(lastOpen);
          final todayDt = DateTime(now.year, now.month, now.day);
          if (lastDt != null && todayDt.difference(lastDt).inDays == 1) {
            streak += 1;
          } else {
            streak = 1;
          }
        }
        await prefs.setString('sutradhaar_last_open_date', todayStr);
        await prefs.setInt('sutradhaar_app_streak_count', streak);
      }
      _habitStreak = streak;

      // 1. Total history count across all tools (Calculator, Converter, Timer, Stopwatch, Date Calc, QR)
      final hc = HistoryController();
      await hc.loadRealHistory();
      _calcLaunchCount = hc.allItems.length;

      // 2. ArthaFlow (Budget Tracker)
      double bBal = 0;
      double bSpent = 0;
      final arthaRaw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (arthaRaw != null && arthaRaw.isNotEmpty) {
        final decoded = jsonDecode(arthaRaw);
        if (decoded is Map) {
          for (final a in (decoded['accounts'] as List? ?? const [])) {
            if (a is Map && a['balance'] is num) {
              bBal += (a['balance'] as num).toDouble();
            }
          }
          for (final tx in (decoded['transactions'] as List? ?? const [])) {
            if (tx is Map && tx['type'] == 'expense' && tx['amount'] is num) {
              bSpent += (tx['amount'] as num).toDouble();
            }
          }
        }
      }
      _budgetBalance = bBal;
      _budgetSpent = bSpent;

      // 3. Apna Khata
      double kGet = 0;
      double kGive = 0;
      final khataRaw = prefs.getString('apna_khata_pro_state_v2');
      if (khataRaw != null && khataRaw.isNotEmpty) {
        final decoded = jsonDecode(khataRaw);
        if (decoded is Map) {
          final entries = decoded['entries'] as List? ?? const [];
          if (entries.isNotEmpty) {
            final Map<String, double> partyNet = {};
            for (final e in entries) {
              if (e is Map && e['amount'] is num) {
                final pid = (e['partyId'] ?? '').toString();
                final amt = (e['amount'] as num).toDouble();
                final isGave = e['type'] == 'gave';
                partyNet[pid] = (partyNet[pid] ?? 0) + (isGave ? amt : -amt);
              }
            }
            for (final net in partyNet.values) {
              if (net > 0) {
                kGet += net;
              } else if (net < 0) {
                kGive += net.abs();
              }
            }
          } else {
            for (final p in (decoded['parties'] as List? ?? const [])) {
              if (p is Map && p['balance'] is num) {
                final bal = (p['balance'] as num).toDouble();
                if (bal > 0) {
                  kGet += bal;
                } else if (bal < 0) {
                  kGive += bal.abs();
                }
              }
            }
          }
        }
      }
      _khataGet = kGet;
      _khataGive = kGive;

      // 4. Habits
      final habitRaw = prefs.getString('habit_hub_mobile_state_v3');
      if (habitRaw != null && habitRaw.isNotEmpty) {
        final decoded = jsonDecode(habitRaw);
        if (decoded is Map) {
          final rawHabits = decoded['habits'] as List? ?? const [];
          if (rawHabits.isNotEmpty) {
            final now = DateTime.now();
            final todayKey =
                '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
            final logs = decoded['logs'] as Map? ?? const {};
            final todayLogs = logs[todayKey] as Map? ?? const {};
            final loaded = <HabitItem>[];
            const palette = [
              Color(0xFF38BDF8),
              Color(0xFFA3E635),
              Color(0xFFFBBF24),
              Color(0xFFF43F5E),
            ];
            for (var i = 0; i < rawHabits.length && loaded.length < 4; i++) {
              final h = rawHabits[i];
              if (h is Map && (h['status'] ?? 'active') == 'active') {
                final hid = h['id'].toString();
                final target = (h['targetValue'] is num)
                    ? (h['targetValue'] as num).toDouble().clamp(1.0, 9999.0)
                    : 1.0;
                double current = 0;
                for (final entry in (todayLogs[hid] as List? ?? const [])) {
                  if (entry is Map && entry['value'] is num) {
                    current += (entry['value'] as num).toDouble();
                  } else {
                    current += 1;
                  }
                }
                final iconStr = (h['icon'] ?? '').toString().trim();
                final emoji = iconStr.isNotEmpty ? iconStr : '✅';
                final unitStr = (h['unit'] ?? '').toString().trim();
                final curDisp = current == current.roundToDouble()
                    ? current.toInt().toString()
                    : current.toStringAsFixed(1);
                final tgtDisp = target == target.roundToDouble()
                    ? target.toInt().toString()
                    : target.toStringAsFixed(1);
                loaded.add(HabitItem(
                  id: hid,
                  label: (h['title'] ?? 'Habit').toString(),
                  meta: unitStr.isEmpty
                      ? '$curDisp/$tgtDisp'
                      : '$curDisp/$tgtDisp $unitStr',
                  emoji: emoji,
                  done: current >= target,
                  ringColor: palette[i % palette.length],
                  currentValue: current,
                  targetValue: target,
                ));
              }
            }
            if (loaded.isNotEmpty) _habits = loaded;
          }
        }
      }

      // 5. Notes
      final notesRaw = prefs.getString('sutradhaar_notes_v1');
      if (notesRaw != null && notesRaw.isNotEmpty) {
        final decoded = jsonDecode(notesRaw);
        if (decoded is List) {
          final parsed = <QuickNoteItem>[];
          for (final n in decoded) {
            if (n is Map && n['trashed'] != true && n['archived'] != true) {
              final body = (n['content'] ?? '').toString();
              final words = body.trim().isEmpty ? 0 : body.trim().split(RegExp(r'\s+')).length;
              parsed.add(QuickNoteItem(
                id: (n['id'] ?? '').toString(),
                title: (n['title'] ?? 'Untitled').toString(),
                snippet: body.isEmpty ? 'Tap to open note...' : body,
                tag: (n['tag'] ?? 'Note').toString(),
                pinned: n['pinned'] == true,
                locked: n['locked'] == true,
                words: words,
                updated: (n['updatedLabel'] ?? 'Today').toString(),
              ));
            }
          }
          parsed.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
          if (parsed.isNotEmpty) _liveNotes = parsed.take(2).toList();
        }
      }

      // 6. Warranty Vault
      final wRaw = prefs.getString('warranty_vault_items_v2');
      if (wRaw != null && wRaw.isNotEmpty) {
        final decoded = jsonDecode(wRaw);
        if (decoded is List) {
          final now = DateTime.now();
          int expiring = 0;
          String? soonestName;
          int soonestDays = 9999;
          for (final w in decoded) {
            if (w is Map && w['isClaimed'] != true && w['expirationDate'] != null) {
              final dt = DateTime.tryParse(w['expirationDate'].toString());
              if (dt != null) {
                final diff = dt.difference(now).inDays;
                if (diff >= 0 && diff <= 30) {
                  expiring++;
                  if (diff < soonestDays) {
                    soonestDays = diff;
                    soonestName = (w['name'] ?? 'Warranty').toString();
                  }
                }
              }
            }
          }
          _warrantyAlertCount = expiring;
          _warrantyAlertTitle = soonestName != null
              ? '$soonestName • ${soonestDays}d left'
              : 'All warranties safe';
        }
      }

      _realDoneCount = calendarDoneCount;
      notifyListeners();
    } catch (_) {}
  }

  List<String> _pinnedIds = List<String>.from(kDefaultPinnedToolIds);
  List<String> get pinnedIds => List<String>.unmodifiable(_pinnedIds);

  bool _isCustomizingQuickApps = false;
  bool get isCustomizingQuickApps => _isCustomizingQuickApps;

  bool _panchangExpanded = false;
  bool get panchangExpanded => _panchangExpanded;

  String _eventCategoryFilter = 'All';
  String get eventCategoryFilter => _eventCategoryFilter;

  final Map<String, bool> _completedEventIds = {};
  Map<String, bool> get completedEventIds => Map.unmodifiable(_completedEventIds);

  final Map<String, List<CalendarEventItem>> _extraEvents = {};
  bool _showAddEventInput = false;
  bool get showAddEventInput => _showAddEventInput;

  String _newEventTitle = '';
  String get newEventTitle => _newEventTitle;

  String _newEventTime = '07:00 PM';
  String get newEventTime => _newEventTime;

  String _newEventCategory = 'Personal';
  String get newEventCategory => _newEventCategory;

  DateTime _nowTime = DateTime.now();

  static const List<DashboardWidgetConfig> defaultWidgets = [
    DashboardWidgetConfig(id: 'quickApps', label: 'Quick Apps Launcher', visible: true),
    DashboardWidgetConfig(id: 'ticker', label: 'Live FX & Mandi Ticker', visible: true),
    DashboardWidgetConfig(id: 'calendar', label: 'Calendar, Panchang & Events', visible: true),
    DashboardWidgetConfig(id: 'financeBento', label: 'Budget, Khata, EMI & Split', visible: true),
    DashboardWidgetConfig(id: 'focusRadar', label: 'Daily Focus & Alerts Radar', visible: true),
    DashboardWidgetConfig(id: 'vaultMandi', label: 'Vault & Mandi Bhav Cards', visible: true),
    DashboardWidgetConfig(id: 'pinnedNotes', label: 'Pinned Quick Notes', visible: true),
    DashboardWidgetConfig(id: 'activityFeed', label: 'Recent Tool Activity', visible: true),
  ];

  List<DashboardWidgetConfig> _widgetConfig =
      List<DashboardWidgetConfig>.from(defaultWidgets);
  List<DashboardWidgetConfig> get widgetConfig =>
      List<DashboardWidgetConfig>.unmodifiable(_widgetConfig);

  bool _isCustomizingDashboard = false;
  bool get isCustomizingDashboard => _isCustomizingDashboard;

  bool _isCompactDensity = false;
  bool get isCompactDensity => _isCompactDensity;

  bool _showNotifications = false;
  bool get showNotifications => _showNotifications;

  final Map<String, bool> _dismissedNotifIds = {};

  final List<NotificationItem> _allNotifications = const [
    NotificationItem(
      id: 'notif-warranty',
      title: 'Lenovo ThinkPad Warranty Expiring',
      desc: 'Expires in 6 days (10 Dec 2026) • Tap to view bill',
      tag: 'WARRANTY',
      accentColor: Color(0xFFFB7185),
      toolId: 'warranty',
    ),
    NotificationItem(
      id: 'notif-panchang',
      title: 'Utpanna Ekadashi Vrat Today',
      desc: 'Abhijit Muhurat: 11:48 AM – 12:30 PM • Parana tomorrow',
      tag: 'PANCHANG',
      accentColor: Color(0xFFFBBF24),
      toolId: 'calendar',
    ),
    NotificationItem(
      id: 'notif-emi',
      title: 'Upcoming Loan EMI Reminder',
      desc: 'Next installment due on 10 Dec • Check amortization',
      tag: 'FINANCE',
      accentColor: Color(0xFF38BDF8),
      toolId: 'emi',
    ),
    NotificationItem(
      id: 'notif-mandi',
      title: 'UP Mandi Bhav Updated',
      desc: 'Wheat ₹2,425/qtl (+1.4%) • Mustard ₹5,650/qtl',
      tag: 'MANDI',
      accentColor: Color(0xFFA3E635),
      toolId: 'mandi',
    ),
  ];

  List<NotificationItem> get activeNotifications => _allNotifications
      .where((n) => _dismissedNotifIds[n.id] != true)
      .toList(growable: false);

  List<QuickNoteItem> get quickNotes =>
      _liveNotes.isNotEmpty ? _liveNotes : _defaultQuickNotes;

  final List<QuickNoteItem> _defaultQuickNotes = const [
    QuickNoteItem(
      id: 'note-1',
      title: 'Welcome to Samsung Notes Style 🚀',
      snippet: 'Tap here to explore full-screen editor & biometric lock...',
      tag: 'Ideas',
      pinned: true,
      locked: false,
      words: 45,
      updated: '8:14 AM',
    ),
    QuickNoteItem(
      id: 'note-2',
      title: 'Confidential Passwords & Codes',
      snippet: 'Sensitive server access credentials and private recovery...',
      tag: 'Personal',
      pinned: true,
      locked: true,
      words: 45,
      updated: '8:14 AM',
    ),
  ];

  final List<ActivityFeedItem> _activityFeed = [
    const ActivityFeedItem(
      id: 'act-1',
      toolId: 'budget',
      label: 'Opened Budget Tracker',
      meta: '₹0 balance synced',
      time: '9:38 AM',
    ),
    const ActivityFeedItem(
      id: 'act-2',
      toolId: 'qr',
      label: 'Copied UPI ID',
      meta: 'amanyadav@okaxis',
      time: '9:15 AM',
    ),
    const ActivityFeedItem(
      id: 'act-3',
      toolId: 'warranty',
      label: 'Warranty Alert Triggered',
      meta: 'Lenovo ThinkPad • 6d left',
      time: '8:45 AM',
    ),
  ];

  List<ActivityFeedItem> get activityFeed =>
      List<ActivityFeedItem>.unmodifiable(_activityFeed);

  List<HabitItem> _habits = const [
    HabitItem(
      id: 'hydrate',
      label: 'Hydrate',
      meta: '2.5L',
      emoji: '💧',
      done: true,
      ringColor: Color(0xFF38BDF8),
    ),
    HabitItem(
      id: 'study',
      label: 'Study 2h',
      meta: '2 hrs',
      emoji: '🧠',
      done: false,
      ringColor: Color(0xFFA3E635),
    ),
    HabitItem(
      id: 'workout',
      label: 'Workout',
      meta: '45m',
      emoji: '💪',
      done: false,
      ringColor: Color(0xFFFBBF24),
    ),
    HabitItem(
      id: 'read',
      label: 'Read',
      meta: '20 pgs',
      emoji: '📖',
      done: false,
      ringColor: Color(0xFFF43F5E),
    ),
  ];

  List<HabitItem> get habits => List<HabitItem>.unmodifiable(_habits);

  List<TimelineDayItem> timelineDays =
      SutradhaarTimelineBuilder.buildTimeline();

  core.CalendarController? _lastSyncedCalendar;

  void syncFromCalendar(core.CalendarController cal) {
    _lastSyncedCalendar = cal;
    _nowTime = DateTime.now();
    final now = _nowTime;
    final todayIso =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    const dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const fullDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final lat = double.tryParse(cal.customLat) ?? 28.6139;
    final lng = double.tryParse(cal.customLng) ?? 77.2090;
    final List<TimelineDayItem> built = [];
    for (int offset = -14; offset <= 30; offset++) {
      final d = DateTime(now.year, now.month, now.day + offset);
      final iso =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final dow = d.weekday % 7;
      final isToday = iso == todayIso;
      final p = core.computePanchang(
        d,
        cityId: cal.cityId,
        customLat: cal.customLat,
        customLng: cal.customLng,
      );
      final dayEvts = cal.events
          .where((e) => e.date == iso)
          .map((e) => CalendarEventItem(
                id: e.id,
                title: e.title,
                time: e.startTime,
                category: e.category,
              ))
          .toList();
      built.add(TimelineDayItem(
        iso: iso,
        date: d,
        label: isToday ? 'TODAY' : dayNames[dow],
        num: d.day,
        month: monthShort[d.month - 1],
        year: d.year,
        isToday: isToday,
        full: '${fullDayNames[dow]}, ${d.day} ${monthShort[d.month - 1]} ${d.year}',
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
            : dayEvts.any((e) => e.category == 'Festival')
                ? FestivalInfo(
                    name: dayEvts.firstWhere((e) => e.category == 'Festival').title,
                    badge: 'Festival',
                    note: p.lunarMonth,
                  )
                : null,
        events: dayEvts,
      ));
    }
    timelineDays = built;
    _selectedDateIso = todayIso;
    notifyListeners();
  }

  TimelineDayItem get activeTimelineDay => timelineDays.firstWhere(
        (d) => d.iso == _selectedDateIso,
        orElse: () => timelineDays[14],
      );

  List<CalendarEventItem> get allDayEvents {
    final base = activeTimelineDay.events;
    final extra = _extraEvents[activeTimelineDay.iso] ?? const [];
    return [...base, ...extra];
  }

  List<CalendarEventItem> get activeDayEvents {
    final all = allDayEvents;
    if (_eventCategoryFilter == 'All') return all;
    return all.where((e) => e.category == _eventCategoryFilter).toList();
  }

  int get completedHabitsCount => _habits.where((h) => h.done).length;
  int get completedEventsCount =>
      _completedEventIds.values.where((v) => v == true).length;
  int get totalDoneCount => completedHabitsCount + completedEventsCount + _realDoneCount;
  double get dailyProgressFraction =>
      _habits.isEmpty ? 0.0 : (completedHabitsCount / _habits.length).clamp(0.0, 1.0);
  int get dailyProgressPct => (dailyProgressFraction * 100).round();

  String get liveFormattedTime {
    final hour24 = _nowTime.hour;
    final minute = _nowTime.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }

  String get liveFormattedDate {
    const fullDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dow = _nowTime.weekday % 7;
    return '${fullDayNames[dow]}, ${_nowTime.day} ${monthShort[_nowTime.month - 1]} ${_nowTime.year}';
  }

  String get heroFormattedDate {
    const monthUpper = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return 'GOOD DAY • ${_nowTime.day} ${monthUpper[_nowTime.month - 1]} ${_nowTime.year}';
  }

  String get todayShortDate {
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${_nowTime.day} ${monthShort[_nowTime.month - 1]}';
  }

  String get dynamicGreeting {
    final h = _nowTime.hour;
    if (h < 12) return 'Good Morning, Aman';
    if (h < 17) return 'Good Afternoon, Aman';
    return 'Good Evening, Aman';
  }

  List<SutradhaarToolItem> get pinnedTools => _pinnedIds
      .map((id) => kAllSutradhaarTools.firstWhere(
            (t) => t.id == id,
            orElse: () => kAllSutradhaarTools.first,
          ))
      .toList();

  List<SutradhaarToolItem> get visibleTools {
    final q = _toolQuery.trim().toLowerCase();
    return kAllSutradhaarTools.where((t) {
      final matchesCat =
          _toolCategory == ToolCategory.all || t.category == _toolCategory;
      final matchesSearch = q.isEmpty || t.name.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  List<SutradhaarToolItem> get commandMatches {
    final q = _commandInput.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return kAllSutradhaarTools
        .where((t) =>
            t.name.toLowerCase().contains(q) || t.id.toLowerCase().contains(q))
        .take(4)
        .toList();
  }

  void toggleTheme() {
    SutradhaarFeedback.selection();
    _isDark = !_isDark;
    notifyListeners();
  }

  void setNavIndex(int index) {
    if (_navIndex == index) return;
    SutradhaarFeedback.tap();
    _navIndex = index;
    notifyListeners();
  }

  void setToolCategory(ToolCategory cat) {
    SutradhaarFeedback.selection();
    _toolCategory = cat;
    notifyListeners();
  }

  void setToolQuery(String q) {
    _toolQuery = q;
    notifyListeners();
  }

  void setCommandInput(String val) {
    _commandInput = val;
    notifyListeners();
  }

  void clearCommandInput() {
    SutradhaarFeedback.tap();
    _commandInput = '';
    notifyListeners();
  }

  void triggerToast(String msg, String icon) {
    _toastNonce += 1;
    _toast = ToastMessage(msg: msg, icon: icon, nonce: _toastNonce);
    notifyListeners();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }

  void logActivity(String toolId, String label, String meta) {
    _activityFeed.insert(
      0,
      ActivityFeedItem(
        id: 'act-${DateTime.now().microsecondsSinceEpoch}',
        toolId: toolId,
        label: label,
        meta: meta,
        time: 'Just now',
      ),
    );
    if (_activityFeed.length > 7) {
      _activityFeed.removeRange(7, _activityFeed.length);
    }
  }

  void launchToolById(String id, {String? customActionLabel}) {
    SutradhaarToolItem? found;
    for (final t in kAllSutradhaarTools) {
      if (t.id == id) {
        found = t;
        break;
      }
    }
    if (found == null) return;
    SutradhaarFeedback.medium();
    logActivity(
      found.id,
      customActionLabel ?? 'Launched ${found.name}',
      found.category.label,
    );
    if (onLaunchTool != null) {
      onLaunchTool!(found.id, found);
    } else {
      _activeTool = found;
    }
    notifyListeners();
  }

  void closeActiveTool() {
    SutradhaarFeedback.tap();
    _activeTool = null;
    notifyListeners();
  }

  void handleCommandRun() {
    final raw = _commandInput.trim();
    if (raw.isEmpty) return;
    final q = raw.toLowerCase();
    final matches = commandMatches;
    SutradhaarToolItem? match = matches.isNotEmpty ? matches.first : null;
    if (match == null) {
      for (final t in kAllSutradhaarTools) {
        if (q.contains(t.id.toLowerCase()) ||
            q.contains(t.name.toLowerCase())) {
          match = t;
          break;
        }
      }
    }
    if (match != null) {
      launchToolById(match.id);
    } else {
      logActivity('copilot', 'Magic Add: "$raw"', 'Routed to AI Copilot');
      triggerToast('Sent "$raw" to AI Copilot', '✨');
      launchToolById('copilot', customActionLabel: 'Magic Add: "$raw"');
    }
    _commandInput = '';
    notifyListeners();
  }

  void toggleCustomizingQuickApps() {
    SutradhaarFeedback.selection();
    _isCustomizingQuickApps = !_isCustomizingQuickApps;
    notifyListeners();
  }

  void togglePinTool(String id) {
    SutradhaarFeedback.tap();
    if (_pinnedIds.contains(id)) {
      if (_pinnedIds.length <= 1) {
        triggerToast('Keep at least 1 Quick App pinned', '📌');
        return;
      }
      _pinnedIds = _pinnedIds.where((item) => item != id).toList();
    } else {
      if (_pinnedIds.length >= 12) {
        triggerToast('Max 12 Quick Apps allowed — unpin one first', '⚠️');
        return;
      }
      _pinnedIds = [..._pinnedIds, id];
    }
    notifyListeners();
    _savePinnedIds();
  }

  Future<void> _savePinnedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('sutradhaar_pinned_quick_apps_v1', _pinnedIds);
    } catch (_) {}
  }

  void movePinnedTool(int index, int direction) {
    final target = index + direction;
    if (target < 0 || target >= _pinnedIds.length) return;
    SutradhaarFeedback.selection();
    final copy = List<String>.from(_pinnedIds);
    final tmp = copy[index];
    copy[index] = copy[target];
    copy[target] = tmp;
    _pinnedIds = copy;
    notifyListeners();
    _savePinnedIds();
  }

  void resetPinnedTools() {
    SutradhaarFeedback.medium();
    _pinnedIds = List<String>.from(kDefaultPinnedToolIds);
    triggerToast('Reset to default Quick Apps', '🔄');
    notifyListeners();
    _savePinnedIds();
  }

  void toggleCustomizingDashboard() {
    SutradhaarFeedback.selection();
    _isCustomizingDashboard = !_isCustomizingDashboard;
    notifyListeners();
  }

  void toggleCompactDensity() {
    SutradhaarFeedback.selection();
    _isCompactDensity = !_isCompactDensity;
    notifyListeners();
  }

  void toggleWidgetVisibility(String widgetId) {
    SutradhaarFeedback.tap();
    _widgetConfig = _widgetConfig
        .map((w) => w.id == widgetId ? w.copyWith(visible: !w.visible) : w)
        .toList();
    notifyListeners();
  }

  void moveWidgetOrder(int index, int direction) {
    final target = index + direction;
    if (target < 0 || target >= _widgetConfig.length) return;
    SutradhaarFeedback.selection();
    final copy = List<DashboardWidgetConfig>.from(_widgetConfig);
    final tmp = copy[index];
    copy[index] = copy[target];
    copy[target] = tmp;
    _widgetConfig = copy;
    notifyListeners();
  }

  void resetDashboardLayout() {
    SutradhaarFeedback.medium();
    _widgetConfig = List<DashboardWidgetConfig>.from(defaultWidgets);
    _isCompactDensity = false;
    triggerToast('Dashboard layout reset', '🔄');
    notifyListeners();
  }

  void selectDateIso(String iso) {
    SutradhaarFeedback.selection();
    _selectedDateIso = iso;
    notifyListeners();
  }

  void setTodayScrollDirection(String? dir) {
    if (_todayScrollDirection == dir) return;
    _todayScrollDirection = dir;
    notifyListeners();
  }

  void togglePanchangExpanded() {
    SutradhaarFeedback.selection();
    _panchangExpanded = !_panchangExpanded;
    notifyListeners();
  }

  void setEventCategoryFilter(String cat) {
    SutradhaarFeedback.selection();
    _eventCategoryFilter = cat;
    notifyListeners();
  }

  void toggleShowAddEventInput() {
    SutradhaarFeedback.tap();
    _showAddEventInput = !_showAddEventInput;
    notifyListeners();
  }

  void setNewEventTitle(String val) {
    _newEventTitle = val;
    notifyListeners();
  }

  void setNewEventTime(String val) {
    _newEventTime = val;
    notifyListeners();
  }

  void setNewEventCategory(String val) {
    _newEventCategory = val;
    notifyListeners();
  }

  void addDummyEvent() {
    final title = _newEventTitle.trim();
    if (title.isEmpty) return;
    SutradhaarFeedback.success();
    final timeStr =
        _newEventTime.trim().isEmpty ? '07:00 PM' : _newEventTime.trim();
    final cat = _newEventCategory;
    final list = List<CalendarEventItem>.from(
      _extraEvents[_selectedDateIso] ?? const [],
    )..add(
        CalendarEventItem(
          id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          time: timeStr,
          category: cat,
        ),
      );
    _extraEvents[_selectedDateIso] = list;
    onAddCalendarEvent?.call(_selectedDateIso, title, timeStr, cat);
    logActivity(
      'calendar',
      'Scheduled "$title"',
      '${activeTimelineDay.full} • $cat',
    );
    _newEventTitle = '';
    _showAddEventInput = false;
    triggerToast('$cat event added', '📅');
    notifyListeners();
  }

  void toggleEventCompleted(CalendarEventItem ev) {
    final next = !(_completedEventIds[ev.id] ?? false);
    _completedEventIds[ev.id] = next;
    if (next) {
      SutradhaarFeedback.success();
      triggerToast('Completed "${ev.title}"', '✅');
    } else {
      SutradhaarFeedback.tap();
    }
    notifyListeners();
  }

  void toggleHabit(String id) {
    SutradhaarFeedback.selection();
    _habits = _habits.map((h) {
      if (h.id != id) return h;
      final nextVal = h.done ? 0.0 : (h.currentValue + 1).clamp(0.0, h.targetValue);
      final nextDone = nextVal >= h.targetValue;
      final curDisp = nextVal.toInt();
      final tgtDisp = h.targetValue.toInt();
      final unitPart = h.meta.contains(' ') ? ' ${h.meta.split(' ').skip(1).join(' ')}' : '';
      return h.copyWith(
        done: nextDone,
        currentValue: nextVal,
        meta: '$curDisp/$tgtDisp$unitPart',
      );
    }).toList();
    notifyListeners();
    _persistHabitStep(id);
  }

  Future<void> _persistHabitStep(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('habit_hub_mobile_state_v3');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final now = DateTime.now();
      final todayKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final logs = (decoded['logs'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final todayLogs = (logs[todayKey] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final habit = _habits.firstWhere((h) => h.id == id, orElse: () => _habits.first);
      if (habit.currentValue <= 0) {
        todayLogs[id] = <dynamic>[];
      } else {
        final list = List<dynamic>.from(todayLogs[id] as List? ?? const []);
        list.add({
          'id': 'dash-${now.microsecondsSinceEpoch}',
          'value': 1.0,
          'timestamp': now.toIso8601String(),
        });
        todayLogs[id] = list;
      }
      logs[todayKey] = todayLogs;
      decoded['logs'] = logs;
      await prefs.setString('habit_hub_mobile_state_v3', jsonEncode(decoded));
    } catch (_) {}
  }

  Future<void> copyUpiId() async {
    try {
      await Clipboard.setData(const ClipboardData(text: 'amanyadav@okaxis'));
    } catch (_) {}
    SutradhaarFeedback.success();
    _upiCopied = true;
    logActivity('qr', 'Copied UPI ID', 'amanyadav@okaxis');
    triggerToast('Copied amanyadav@okaxis', '💳');
    notifyListeners();
    _upiResetTimer?.cancel();
    _upiResetTimer = Timer(const Duration(seconds: 2), () {
      _upiCopied = false;
      notifyListeners();
    });
  }

  void openNotifications() {
    SutradhaarFeedback.tap();
    _showNotifications = true;
    notifyListeners();
  }

  void closeNotifications() {
    SutradhaarFeedback.tap();
    _showNotifications = false;
    notifyListeners();
  }

  void dismissNotification(String id) {
    SutradhaarFeedback.tap();
    _dismissedNotifIds[id] = true;
    notifyListeners();
  }

  void clearAllNotifications() {
    SutradhaarFeedback.medium();
    for (final n in _allNotifications) {
      _dismissedNotifIds[n.id] = true;
    }
    notifyListeners();
  }
}
