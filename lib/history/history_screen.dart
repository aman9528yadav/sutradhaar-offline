import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../calculator/calculator_screen.dart' show CalculatorScreen;
import '../date_calc/date_calc_screen.dart' show DateCalcScreen;
import '../qr_suite/main.dart' show QrSuiteScreen;
import '../timer_stopwatch/models/timer_models.dart' show AppMode;
import '../timer_stopwatch/timer_stopwatch_entry.dart' show TimerStopwatchScreen;

class UnifiedHistoryScreen extends StatefulWidget {
  final bool darkMode;
  const UnifiedHistoryScreen({super.key, this.darkMode = false});

  @override
  State<UnifiedHistoryScreen> createState() => _UnifiedHistoryScreenState();
}

class _UnifiedHistoryScreenState extends State<UnifiedHistoryScreen> {
  late final HistoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HistoryController(initialDark: widget.darkMode);
    _controller.loadRealHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openToolForItem(HistoryItem item) {
    Widget? target;
    switch (item.type) {
      case UtilityType.calculator:
        target = CalculatorScreen(darkMode: _controller.isDark);
        break;
      case UtilityType.timer:
        target = const TimerStopwatchScreen(initialMode: AppMode.timer);
        break;
      case UtilityType.stopwatch:
        target = const TimerStopwatchScreen(initialMode: AppMode.stopwatch);
        break;
      case UtilityType.datecalc:
        target = DateCalcScreen(darkMode: _controller.isDark);
        break;
      case UtilityType.qrcode:
        target = QrSuiteScreen(darkMode: _controller.isDark);
        break;
      case UtilityType.converter:
      case UtilityType.all:
        target = null;
        break;
    }
    if (target != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => target!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final isDark = _controller.isDark;
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor:
                isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC),
          ),
          child: Scaffold(
            body: HistoryScreen(
              controller: _controller,
              onReuseTool: _openToolForItem,
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// MODELS
// ============================================================================

enum UtilityType {
  all,
  calculator,
  converter,
  timer,
  stopwatch,
  datecalc,
  qrcode,
}

extension UtilityTypeX on UtilityType {
  String get id {
    switch (this) {
      case UtilityType.all:
        return 'all';
      case UtilityType.calculator:
        return 'calculator';
      case UtilityType.converter:
        return 'converter';
      case UtilityType.timer:
        return 'timer';
      case UtilityType.stopwatch:
        return 'stopwatch';
      case UtilityType.datecalc:
        return 'datecalc';
      case UtilityType.qrcode:
        return 'qrcode';
    }
  }

  String get label {
    switch (this) {
      case UtilityType.all:
        return 'All';
      case UtilityType.calculator:
        return 'Calculator';
      case UtilityType.converter:
        return 'Converter';
      case UtilityType.timer:
        return 'Timer';
      case UtilityType.stopwatch:
        return 'Stopwatch';
      case UtilityType.datecalc:
        return 'Date Calc';
      case UtilityType.qrcode:
        return 'QR Code';
    }
  }

  String get nativeToolName {
    switch (this) {
      case UtilityType.all:
        return 'Utility Hub';
      case UtilityType.calculator:
        return 'Calculator';
      case UtilityType.converter:
        return 'Unit Converter';
      case UtilityType.timer:
        return 'Timer';
      case UtilityType.stopwatch:
        return 'Stopwatch';
      case UtilityType.datecalc:
        return 'Date Calculator';
      case UtilityType.qrcode:
        return 'QR Scanner & Studio';
    }
  }
}

@immutable
class LapSplit {
  final int lap;
  final String split;
  final String total;
  final bool isBest;

  const LapSplit({
    required this.lap,
    required this.split,
    required this.total,
    this.isBest = false,
  });
}

@immutable
class HistoryItem {
  final String id;
  final UtilityType type;
  final String dateGroup;
  final String timestamp;
  final bool starred;

  final String? label;
  final String? expression;
  final String? result;
  final String? subNote;

  final String? category;
  final String? fromValue;
  final String? fromUnit;
  final String? toValue;
  final String? toUnit;
  final String? rateInfo;

  final String? presetName;
  final String? duration;
  final String? status;

  final String? sessionName;
  final String? totalDuration;
  final int? lapsCount;
  final String? bestLap;
  final List<LapSplit> laps;

  final String? mode;
  final String? query;
  final String? breakdown;

  final String? action;
  final String? qrType;
  final String? title;
  final String? payload;
  final String? displayValue;

  const HistoryItem({
    required this.id,
    required this.type,
    required this.dateGroup,
    required this.timestamp,
    this.starred = false,
    this.label,
    this.expression,
    this.result,
    this.subNote,
    this.category,
    this.fromValue,
    this.fromUnit,
    this.toValue,
    this.toUnit,
    this.rateInfo,
    this.presetName,
    this.duration,
    this.status,
    this.sessionName,
    this.totalDuration,
    this.lapsCount,
    this.bestLap,
    this.laps = const [],
    this.mode,
    this.query,
    this.breakdown,
    this.action,
    this.qrType,
    this.title,
    this.payload,
    this.displayValue,
  });

  HistoryItem copyWith({bool? starred}) {
    return HistoryItem(
      id: id,
      type: type,
      dateGroup: dateGroup,
      timestamp: timestamp,
      starred: starred ?? this.starred,
      label: label,
      expression: expression,
      result: result,
      subNote: subNote,
      category: category,
      fromValue: fromValue,
      fromUnit: fromUnit,
      toValue: toValue,
      toUnit: toUnit,
      rateInfo: rateInfo,
      presetName: presetName,
      duration: duration,
      status: status,
      sessionName: sessionName,
      totalDuration: totalDuration,
      lapsCount: lapsCount,
      bestLap: bestLap,
      laps: laps,
      mode: mode,
      query: query,
      breakdown: breakdown,
      action: action,
      qrType: qrType,
      title: title,
      payload: payload,
      displayValue: displayValue,
    );
  }

  String get copyableText {
    switch (type) {
      case UtilityType.calculator:
        return '${expression ?? ''} = ${result ?? ''}';
      case UtilityType.converter:
        return '${fromValue ?? ''} ${fromUnit ?? ''} = ${toValue ?? ''} ${toUnit ?? ''}';
      case UtilityType.timer:
        return '${presetName ?? ''} (${duration ?? ''})';
      case UtilityType.stopwatch:
        return '${sessionName ?? ''}: ${totalDuration ?? ''}';
      case UtilityType.datecalc:
        return '${query ?? ''} -> ${result ?? ''}';
      case UtilityType.qrcode:
        return payload ?? '';
      case UtilityType.all:
        return '';
    }
  }

  bool matchesSearch(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    final searchable = <String?>[
      label,
      expression,
      result,
      subNote,
      category,
      fromUnit,
      toUnit,
      fromValue,
      toValue,
      presetName,
      duration,
      sessionName,
      totalDuration,
      query,
      breakdown,
      title,
      qrType,
      payload,
    ].whereType<String>().join(' ').toLowerCase();
    return searchable.contains(q);
  }
}

@immutable
class HistoryDateGroup {
  final String title;
  final List<HistoryItem> items;

  const HistoryDateGroup({
    required this.title,
    required this.items,
  });
}

@immutable
class ToastMessage {
  final int id;
  final String message;

  const ToastMessage({
    required this.id,
    required this.message,
  });
}

// ============================================================================
// THEME TOKENS
// ============================================================================

@immutable
class ToolThemeTokens {
  final Color badgeBg;
  final Color badgeText;
  final Color badgeBorder;
  final Color iconBg;
  final Color iconColor;
  final Color accentText;
  final Color pillActiveBg;
  final Color pillActiveText;
  final Color pillActiveShadow;

  const ToolThemeTokens({
    required this.badgeBg,
    required this.badgeText,
    required this.badgeBorder,
    required this.iconBg,
    required this.iconColor,
    required this.accentText,
    required this.pillActiveBg,
    required this.pillActiveText,
    required this.pillActiveShadow,
  });
}

@immutable
class AppThemeTokens {
  final bool isDark;
  final List<Color> outerGradient;
  final Color shellBg;
  final Color shellBorder;
  final Color shellShadow;
  final Color headerBg;
  final Color headerBorder;
  final Color inputBg;
  final Color inputBorder;
  final Color inputFocusBorder;
  final Color inputText;
  final Color inputPlaceholder;
  final Color cardBg;
  final Color cardHoverBg;
  final Color cardBorder;
  final Color cardHoverBorder;
  final Color cardShadow;
  final Color innerBoxBg;
  final Color innerBoxBorder;
  final Color lapDrawerBg;
  final Color lapDrawerBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textSubtle;
  final Color controlBg;
  final Color controlHoverBg;
  final Color controlBorder;
  final Color controlIcon;
  final Color chipInactiveBg;
  final Color chipInactiveBorder;
  final Color chipInactiveText;
  final Color chipInactiveCountBg;
  final Color chipInactiveCountText;
  final Color indigoPrimary;
  final Color indigoBadgeBg;
  final Color indigoBadgeText;
  final Color amberStar;
  final Color amberStarBg;
  final Color amberStarBorder;
  final Color emeraldText;
  final Color emeraldBg;
  final Color roseText;
  final Color roseBg;
  final Color roseBorder;
  final Color modalBg;
  final Color modalBorder;
  final Color modalHandle;
  final Color toastBg;
  final Color toastBorder;
  final Color toastText;

  const AppThemeTokens({
    required this.isDark,
    required this.outerGradient,
    required this.shellBg,
    required this.shellBorder,
    required this.shellShadow,
    required this.headerBg,
    required this.headerBorder,
    required this.inputBg,
    required this.inputBorder,
    required this.inputFocusBorder,
    required this.inputText,
    required this.inputPlaceholder,
    required this.cardBg,
    required this.cardHoverBg,
    required this.cardBorder,
    required this.cardHoverBorder,
    required this.cardShadow,
    required this.innerBoxBg,
    required this.innerBoxBorder,
    required this.lapDrawerBg,
    required this.lapDrawerBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textSubtle,
    required this.controlBg,
    required this.controlHoverBg,
    required this.controlBorder,
    required this.controlIcon,
    required this.chipInactiveBg,
    required this.chipInactiveBorder,
    required this.chipInactiveText,
    required this.chipInactiveCountBg,
    required this.chipInactiveCountText,
    required this.indigoPrimary,
    required this.indigoBadgeBg,
    required this.indigoBadgeText,
    required this.amberStar,
    required this.amberStarBg,
    required this.amberStarBorder,
    required this.emeraldText,
    required this.emeraldBg,
    required this.roseText,
    required this.roseBg,
    required this.roseBorder,
    required this.modalBg,
    required this.modalBorder,
    required this.modalHandle,
    required this.toastBg,
    required this.toastBorder,
    required this.toastText,
  });

  factory AppThemeTokens.light() {
    return const AppThemeTokens(
      isDark: false,
      outerGradient: [
        Color(0xFFE2E8F0),
        Color(0xFFEEF2FF),
        Color(0xFFE2E8F0),
      ],
      shellBg: Color(0xFFF8FAFC),
      shellBorder: Color(0xFFFFFFFF),
      shellShadow: Color(0x6694A3B8),
      headerBg: Color(0xD9F8FAFC),
      headerBorder: Color(0xB3E2E8F0),
      inputBg: Color(0xFFFFFFFF),
      inputBorder: Color(0xFFE2E8F0),
      inputFocusBorder: Color(0xFF6366F1),
      inputText: Color(0xFF0F172A),
      inputPlaceholder: Color(0xFF94A3B8),
      cardBg: Color(0xFFFFFFFF),
      cardHoverBg: Color(0xFFFFFFFF),
      cardBorder: Color(0xCCE2E8F0),
      cardHoverBorder: Color(0xFFC7D2FE),
      cardShadow: Color(0x0D0F172A),
      innerBoxBg: Color(0xE6F8FAFC),
      innerBoxBorder: Color(0xB3E2E8F0),
      lapDrawerBg: Color(0xFFF8FAFC),
      lapDrawerBorder: Color(0xFFE2E8F0),
      textPrimary: Color(0xFF0F172A),
      textSecondary: Color(0xFF334155),
      textMuted: Color(0xFF64748B),
      textSubtle: Color(0xFF94A3B8),
      controlBg: Color(0xFFFFFFFF),
      controlHoverBg: Color(0xFFF1F5F9),
      controlBorder: Color(0xFFE2E8F0),
      controlIcon: Color(0xFF64748B),
      chipInactiveBg: Color(0xFFFFFFFF),
      chipInactiveBorder: Color(0xCCE2E8F0),
      chipInactiveText: Color(0xFF475569),
      chipInactiveCountBg: Color(0xFFF1F5F9),
      chipInactiveCountText: Color(0xFF64748B),
      indigoPrimary: Color(0xFF4F46E5),
      indigoBadgeBg: Color(0xFFE0E7FF),
      indigoBadgeText: Color(0xFF4338CA),
      amberStar: Color(0xFFF59E0B),
      amberStarBg: Color(0x33F59E0B),
      amberStarBorder: Color(0x66F59E0B),
      emeraldText: Color(0xFF10B981),
      emeraldBg: Color(0x2610B981),
      roseText: Color(0xFFE11D48),
      roseBg: Color(0xFFFFF1F2),
      roseBorder: Color(0xFFFECDD3),
      modalBg: Color(0xFFFFFFFF),
      modalBorder: Color(0xFFE2E8F0),
      modalHandle: Color(0x4D64748B),
      toastBg: Color(0xF20F172A),
      toastBorder: Color(0xFF1E293B),
      toastText: Color(0xFFFFFFFF),
    );
  }

  factory AppThemeTokens.dark() {
    return const AppThemeTokens(
      isDark: true,
      outerGradient: [
        Color(0xFF020617),
        Color(0xFF0F172A),
        Color(0xFF1E1B4B),
      ],
      shellBg: Color(0xFF020617),
      shellBorder: Color(0xE61E293B),
      shellShadow: Color(0xB3000000),
      headerBg: Color(0xD9020617),
      headerBorder: Color(0xB31E293B),
      inputBg: Color(0xE60F172A),
      inputBorder: Color(0xFF1E293B),
      inputFocusBorder: Color(0xFF6366F1),
      inputText: Color(0xFFFFFFFF),
      inputPlaceholder: Color(0xFF64748B),
      cardBg: Color(0xD90F172A),
      cardHoverBg: Color(0xFF0F172A),
      cardBorder: Color(0xE61E293B),
      cardHoverBorder: Color(0xFF334155),
      cardShadow: Color(0x33000000),
      innerBoxBg: Color(0xB30F172A),
      innerBoxBorder: Color(0xFF1E293B),
      lapDrawerBg: Color(0x99020617),
      lapDrawerBorder: Color(0xFF1E293B),
      textPrimary: Color(0xFFF1F5F9),
      textSecondary: Color(0xFFCBD5E1),
      textMuted: Color(0xFF94A3B8),
      textSubtle: Color(0xFF64748B),
      controlBg: Color(0xFF0F172A),
      controlHoverBg: Color(0xFF1E293B),
      controlBorder: Color(0xFF1E293B),
      controlIcon: Color(0xFF94A3B8),
      chipInactiveBg: Color(0xE60F172A),
      chipInactiveBorder: Color(0xFF1E293B),
      chipInactiveText: Color(0xFFCBD5E1),
      chipInactiveCountBg: Color(0xFF1E293B),
      chipInactiveCountText: Color(0xFF94A3B8),
      indigoPrimary: Color(0xFF4F46E5),
      indigoBadgeBg: Color(0x336366F1),
      indigoBadgeText: Color(0xFFA5B4FC),
      amberStar: Color(0xFFFBBF24),
      amberStarBg: Color(0x33F59E0B),
      amberStarBorder: Color(0x66F59E0B),
      emeraldText: Color(0xFF34D399),
      emeraldBg: Color(0x2610B981),
      roseText: Color(0xFFFB7185),
      roseBg: Color(0x1AF43F5E),
      roseBorder: Color(0x33F43F5E),
      modalBg: Color(0xFF0F172A),
      modalBorder: Color(0xFF1E293B),
      modalHandle: Color(0x4D64748B),
      toastBg: Color(0xF21E293B),
      toastBorder: Color(0xFF334155),
      toastText: Color(0xFFFFFFFF),
    );
  }

  ToolThemeTokens toolTheme(UtilityType type) {
    switch (type) {
      case UtilityType.calculator:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x263B82F6) : const Color(0xFFEFF6FF),
          badgeText: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          badgeBorder: isDark ? const Color(0x333B82F6) : const Color(0xB3BFDBFE),
          iconBg: isDark ? const Color(0x333B82F6) : const Color(0xFFDBEAFE),
          iconColor: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          accentText: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          pillActiveBg: const Color(0xFF2563EB),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4D3B82F6),
        );
      case UtilityType.converter:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x2610B981) : const Color(0xFFECFDF5),
          badgeText: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          badgeBorder: isDark ? const Color(0x3310B981) : const Color(0xB3A7F3D0),
          iconBg: isDark ? const Color(0x3310B981) : const Color(0xFFD1FAE5),
          iconColor: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          accentText: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          pillActiveBg: const Color(0xFF059669),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4D10B981),
        );
      case UtilityType.timer:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x26F59E0B) : const Color(0xFFFFFBEB),
          badgeText: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          badgeBorder: isDark ? const Color(0x33F59E0B) : const Color(0xB3FDE68A),
          iconBg: isDark ? const Color(0x33F59E0B) : const Color(0xFFFEF3C7),
          iconColor: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          accentText: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          pillActiveBg: const Color(0xFFF59E0B),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4DF59E0B),
        );
      case UtilityType.stopwatch:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x26F43F5E) : const Color(0xFFFFF1F2),
          badgeText: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          badgeBorder: isDark ? const Color(0x33F43F5E) : const Color(0xB3FECDD3),
          iconBg: isDark ? const Color(0x33F43F5E) : const Color(0xFFFFE4E6),
          iconColor: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          accentText: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          pillActiveBg: const Color(0xFFE11D48),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4DF43F5E),
        );
      case UtilityType.datecalc:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x268B5CF6) : const Color(0xFFF5F3FF),
          badgeText: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          badgeBorder: isDark ? const Color(0x338B5CF6) : const Color(0xB3DDD6FE),
          iconBg: isDark ? const Color(0x338B5CF6) : const Color(0xFFEDE9FE),
          iconColor: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          accentText: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          pillActiveBg: const Color(0xFF7C3AED),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4D8B5CF6),
        );
      case UtilityType.qrcode:
        return ToolThemeTokens(
          badgeBg: isDark ? const Color(0x2606B6D4) : const Color(0xFFECFEFF),
          badgeText: isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          badgeBorder: isDark ? const Color(0x3306B6D4) : const Color(0xB3A5F3FC),
          iconBg: isDark ? const Color(0x3306B6D4) : const Color(0xFFCFFAFE),
          iconColor: isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          accentText: isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
          pillActiveBg: const Color(0xFF0891B2),
          pillActiveText: Colors.white,
          pillActiveShadow: const Color(0x4D06B6D4),
        );
      case UtilityType.all:
        return const ToolThemeTokens(
          badgeBg: Color(0xFFE0E7FF),
          badgeText: Color(0xFF4F46E5),
          badgeBorder: Color(0xFFC7D2FE),
          iconBg: Color(0xFFE0E7FF),
          iconColor: Color(0xFF4F46E5),
          accentText: Color(0xFF4F46E5),
          pillActiveBg: Color(0xFF4F46E5),
          pillActiveText: Colors.white,
          pillActiveShadow: Color(0x4D6366F1),
        );
    }
  }
}

class FeedbackService {
  const FeedbackService._();

  static Future<void> selectionClick() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> lightImpact() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> mediumImpact() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> destructiveFeedback() async {
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }
}

class HistoryController extends ChangeNotifier {
  HistoryController({bool initialDark = false}) : _isDark = initialDark;

  bool _isDark;
  final List<HistoryItem> _items = [];
  UtilityType _selectedCategory = UtilityType.all;
  String _searchQuery = '';
  bool _onlyFavorites = false;
  final Map<String, bool> _expandedLaps = {};
  String? _copiedId;
  ToastMessage? _toast;
  HistoryItem? _selectedDetailItem;

  Timer? _toastTimer;
  Timer? _copiedTimer;

  bool get isDark => _isDark;
  AppThemeTokens get tokens =>
      _isDark ? AppThemeTokens.dark() : AppThemeTokens.light();

  List<HistoryItem> get allItems => List.unmodifiable(_items);
  UtilityType get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get onlyFavorites => _onlyFavorites;
  String? get copiedId => _copiedId;
  ToastMessage? get toast => _toast;
  HistoryItem? get selectedDetailItem => _selectedDetailItem;

  bool isLapsExpanded(String id) => _expandedLaps[id] ?? false;

  Future<void> loadRealHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loaded = <HistoryItem>[];

      // 1. Calculator history
      final calcRaw = prefs.getString('sutradhaar_calc_history_v6');
      if (calcRaw != null && calcRaw.isNotEmpty) {
        final list = jsonDecode(calcRaw) as List<dynamic>;
        for (var i = 0; i < list.length; i++) {
          final m = list[i];
          if (m is Map<String, dynamic>) {
            loaded.add(HistoryItem(
              id: 'calc_${m['id'] ?? i}',
              type: UtilityType.calculator,
              dateGroup: 'Today',
              timestamp: (m['timestamp'] as String?) ?? 'Recent',
              expression: (m['expression'] as String?) ?? '',
              result: (m['result'] as String?) ?? '',
              label: (m['label'] as String?) ?? 'Calculation',
            ));
          }
        }
      }

      // 2. Date Calc saved state
      final dateRaw = prefs.getString('sutradhaar_date_calc_v1');
      if (dateRaw != null && dateRaw.isNotEmpty) {
        final m = jsonDecode(dateRaw) as Map<String, dynamic>;
        loaded.add(HistoryItem(
          id: 'date_saved',
          type: UtilityType.datecalc,
          dateGroup: 'Today',
          timestamp: 'Saved',
          mode: 'Date Calc',
          query: '${m['startDate'] ?? ''} -> ${m['diffEnd'] ?? ''}',
          result: 'Saved Dates',
          breakdown: 'Tap Reuse in Tool to open Date Calc',
        ));
      }

      _items
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    } catch (_) {}
  }

  Map<UtilityType, int> get categoryCounts {
    final baseList =
        _onlyFavorites ? _items.where((item) => item.starred).toList() : _items;

    final counts = <UtilityType, int>{
      UtilityType.all: baseList.length,
    };
    for (final cat in UtilityType.values) {
      if (cat != UtilityType.all) {
        counts[cat] = baseList.where((i) => i.type == cat).length;
      }
    }
    return counts;
  }

  List<HistoryItem> get filteredItems {
    return _items.where((item) {
      if (_onlyFavorites && !item.starred) return false;
      if (_selectedCategory != UtilityType.all &&
          item.type != _selectedCategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty && !item.matchesSearch(_searchQuery)) {
        return false;
      }
      return true;
    }).toList();
  }

  List<HistoryDateGroup> get groupedItems {
    const groupOrder = ['Today', 'Yesterday', 'Earlier this week'];
    final currentFiltered = filteredItems;
    final groups = <HistoryDateGroup>[];

    for (final groupTitle in groupOrder) {
      final matching =
          currentFiltered.where((item) => item.dateGroup == groupTitle).toList();
      if (matching.isNotEmpty) {
        groups.add(HistoryDateGroup(title: groupTitle, items: matching));
      }
    }

    final extraTitles = currentFiltered
        .map((e) => e.dateGroup)
        .where((g) => !groupOrder.contains(g))
        .toSet();
    for (final title in extraTitles) {
      groups.add(
        HistoryDateGroup(
          title: title,
          items: currentFiltered.where((i) => i.dateGroup == title).toList(),
        ),
      );
    }

    return groups;
  }

  void toggleTheme() {
    FeedbackService.selectionClick();
    _isDark = !_isDark;
    notifyListeners();
  }

  void toggleFavoritesFilter() {
    FeedbackService.selectionClick();
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  void selectCategory(UtilityType category) {
    if (_selectedCategory == category) return;
    FeedbackService.selectionClick();
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearchQuery() {
    if (_searchQuery.isEmpty) return;
    FeedbackService.lightImpact();
    _searchQuery = '';
    notifyListeners();
  }

  void toggleLaps(String id) {
    FeedbackService.selectionClick();
    _expandedLaps[id] = !(_expandedLaps[id] ?? false);
    notifyListeners();
  }

  void toggleStar(String id) {
    FeedbackService.lightImpact();
    final idx = _items.indexWhere((item) => item.id == id);
    if (idx == -1) return;
    final nextStar = !_items[idx].starred;
    _items[idx] = _items[idx].copyWith(starred: nextStar);
    if (_selectedDetailItem?.id == id) {
      _selectedDetailItem = _items[idx];
    }
    triggerToast(nextStar ? 'Saved to Favorites' : 'Removed from Favorites');
    notifyListeners();
  }

  Future<void> copyItem(HistoryItem item) async {
    FeedbackService.lightImpact();
    final textToCopy = item.copyableText;
    try {
      await Clipboard.setData(ClipboardData(text: textToCopy));
    } catch (_) {}

    _copiedId = item.id;
    final preview = textToCopy.length > 32
        ? '${textToCopy.substring(0, 32)}...'
        : textToCopy;
    triggerToast('Copied: $preview');
    notifyListeners();

    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 1600), () {
      _copiedId = null;
      notifyListeners();
    });
  }

  void deleteItem(String id) {
    FeedbackService.destructiveFeedback();
    _items.removeWhere((item) => item.id == id);
    _expandedLaps.remove(id);
    if (_selectedDetailItem?.id == id) {
      _selectedDetailItem = null;
    }
    triggerToast('History entry deleted');
    notifyListeners();
  }

  void clearCategoryOrAll() {
    FeedbackService.destructiveFeedback();
    if (_selectedCategory == UtilityType.all) {
      _items.clear();
      _expandedLaps.clear();
      triggerToast('All history cleared');
    } else {
      final catName = _selectedCategory.id;
      _items.removeWhere((i) => i.type == _selectedCategory);
      triggerToast('Cleared $catName history');
    }
    _selectedDetailItem = null;
    notifyListeners();
  }

  void openDetailSheet(HistoryItem item) {
    FeedbackService.lightImpact();
    _selectedDetailItem = item;
    notifyListeners();
  }

  void closeDetailSheet() {
    _selectedDetailItem = null;
    notifyListeners();
  }

  void reuseInTool(HistoryItem item) {
    FeedbackService.mediumImpact();
    _selectedDetailItem = null;
    triggerToast('Loaded into ${item.type.nativeToolName}');
    notifyListeners();
  }

  void triggerToast(String message) {
    _toast = ToastMessage(
      id: DateTime.now().microsecondsSinceEpoch,
      message: message,
    );
    notifyListeners();

    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _copiedTimer?.cancel();
    super.dispose();
  }
}

class StopwatchGlyph extends StatelessWidget {
  final double size;
  final Color color;

  const StopwatchGlyph({super.key, this.size = 16, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StopwatchGlyphPainter(color: color)),
    );
  }
}

class _StopwatchGlyphPainter extends CustomPainter {
  final Color color;
  const _StopwatchGlyphPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * ((sx + sy) / 2.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(Offset(10 * sx, 2 * sy), Offset(14 * sx, 2 * sy), paint);
    canvas.drawLine(Offset(12 * sx, 14 * sy), Offset(15 * sx, 11 * sy), paint);
    canvas.drawCircle(Offset(12 * sx, 14 * sy), 8 * ((sx + sy) / 2.0), paint);
  }

  @override
  bool shouldRepaint(covariant _StopwatchGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}

class FilledStarGlyph extends StatelessWidget {
  final double size;
  final Color color;

  const FilledStarGlyph({super.key, this.size = 16, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FilledStarPainter(color: color)),
    );
  }
}

class _FilledStarPainter extends CustomPainter {
  final Color color;
  const _FilledStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerRadius = size.width * 0.44;
    final innerRadius = outerRadius * 0.45;
    const points = 5;

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * math.pi / points) - (math.pi / 2);
      final x = cx + radius * math.cos(angle);
      final y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final fillPaint = Paint()..color = color..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _FilledStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AppIconResolver {
  const AppIconResolver._();

  static Widget toolIcon(UtilityType type, {double size = 14, required Color color}) {
    if (type == UtilityType.stopwatch) {
      return StopwatchGlyph(size: size, color: color);
    }
    switch (type) {
      case UtilityType.all:
        return Icon(LucideIcons.layoutGrid, size: size, color: color);
      case UtilityType.calculator:
        return Icon(LucideIcons.calculator, size: size, color: color);
      case UtilityType.converter:
        return Icon(LucideIcons.arrowLeftRight, size: size, color: color);
      case UtilityType.timer:
        return Icon(LucideIcons.timer, size: size, color: color);
      case UtilityType.datecalc:
        return Icon(LucideIcons.calendar, size: size, color: color);
      case UtilityType.qrcode:
        return Icon(LucideIcons.qrCode, size: size, color: color);
      case UtilityType.stopwatch:
        return StopwatchGlyph(size: size, color: color);
    }
  }
}

class TactileScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final ValueChanged<bool>? onHoverChanged;

  const TactileScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
    this.onHoverChanged,
  });

  @override
  State<TactileScaleTap> createState() => _TactileScaleTapState();
}

class _TactileScaleTapState extends State<TactileScaleTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: widget.pressedScale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => widget.onHoverChanged?.call(true),
      onExit: (_) => widget.onHoverChanged?.call(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (widget.onTap != null) _controller.forward();
        },
        onTapUp: (_) => _controller.reverse(),
        onTapCancel: () => _controller.reverse(),
        onTap: widget.onTap,
        child: reduceMotion ? widget.child : ScaleTransition(scale: _scaleAnim, child: widget.child),
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  final HistoryController? controller;
  final ValueChanged<HistoryItem>? onReuseTool;

  const HistoryScreen({super.key, this.controller, this.onReuseTool});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryController _controller;
  late final bool _ownsController;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HistoryController();
    if (_ownsController) {
      _controller.loadRealHistory();
    }
    _searchController = TextEditingController(text: _controller.searchQuery);
    _searchFocusNode = FocusNode();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _controller.tokens;
    final groups = _controller.groupedItems;

    return Container(
      color: tokens.shellBg,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      TactileScaleTap(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.controlBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: tokens.controlBorder),
                          ),
                          child: Icon(LucideIcons.arrowLeft, size: 18, color: tokens.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'History',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                      TactileScaleTap(
                        onTap: _controller.toggleTheme,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.controlBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: tokens.controlBorder),
                          ),
                          child: Icon(
                            tokens.isDark ? LucideIcons.sun : LucideIcons.moon,
                            size: 18,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _controller.setSearchQuery,
                    style: TextStyle(fontSize: 13, color: tokens.inputText),
                    decoration: InputDecoration(
                      hintText: 'Search calculations, dates, QR...',
                      hintStyle: TextStyle(color: tokens.inputPlaceholder),
                      prefixIcon: Icon(LucideIcons.search, size: 16, color: tokens.textSubtle),
                      filled: true,
                      fillColor: tokens.inputBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: tokens.inputBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: tokens.inputBorder),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: UtilityType.values.map((cat) {
                      final isActive = _controller.selectedCategory == cat;
                      final theme = tokens.toolTheme(cat);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TactileScaleTap(
                          onTap: () => _controller.selectCategory(cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? theme.pillActiveBg : tokens.chipInactiveBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isActive ? Colors.transparent : tokens.chipInactiveBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                AppIconResolver.toolIcon(
                                  cat,
                                  size: 14,
                                  color: isActive ? theme.pillActiveText : tokens.chipInactiveText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isActive ? theme.pillActiveText : tokens.chipInactiveText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: groups.isEmpty
                      ? Center(
                          child: Text(
                            'No history records found',
                            style: TextStyle(color: tokens.textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: groups.length,
                          itemBuilder: (context, gIdx) {
                            final group = groups[gIdx];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.title.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...group.items.map((item) {
                                  final t = tokens.toolTheme(item.type);
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TactileScaleTap(
                                      onTap: () => widget.onReuseTool?.call(item),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: tokens.cardBg,
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(color: tokens.cardBorder),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: t.badgeBg,
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  child: Text(
                                                    item.type.label,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: t.badgeText,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  'Open ->',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: tokens.indigoPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              item.copyableText,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: tokens.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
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
