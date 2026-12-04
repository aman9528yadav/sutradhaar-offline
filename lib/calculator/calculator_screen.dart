import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CalcSoundPlayer {
  static AudioPlayer? _player;

  static Future<void> playClick() async {
    try {
      _player ??= AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);
      await _player!.stop();
      await _player!.play(AssetSource('sounds/calc_click.wav'), volume: 1.0);
    } catch (_) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }
}

enum CalcMode {
  standard,
  scientific,
  programmer,
}

enum AngleUnit {
  deg,
  rad,
}

enum ProgBase {
  hex,
  dec,
  oct,
  bin,
}

enum KeyShape {
  squircle,
  pill,
  sharp,
}

enum KeyDensity {
  compact,
  spacious,
}

enum NumberGrouping {
  indian,
  international,
}

enum GstMode {
  add,
  remove,
}

enum TransactionType {
  expense,
  income,
}

const List<String> kDefaultCategories = [
  'Groceries',
  'Travel',
  'Food',
  'Bills',
  'Shopping',
  'Study',
  'Income',
  'General',
];

const List<String> kDefaultAccounts = [
  'Cash',
  'UPI',
  'Bank',
];

const List<String> kRepeatOptions = [
  'None',
  'Daily',
  'Weekly',
  'Monthly',
];

const List<int> kGstRates = [5, 12, 18, 28];
const List<int> kSplitWays = [2, 3, 4, 5];
const List<String> kDecimalOptions = ['auto', '2', '4', '6'];

class StorageKeys {
  static const String prefs = 'sutradhaar_calc_prefs_v6';
  static const String history = 'sutradhaar_calc_history_v6';
  static const String budget = 'sutradhaar_calc_budget_v6';
}

class CalculatorPrefs {
  final bool isDarkTheme;
  final String accentId;
  final bool soundEnabled;
  final bool hapticEnabled;
  final KeyShape keyShape;
  final KeyDensity keyDensity;
  final NumberGrouping numberGrouping;
  final String decimalPrecision;
  final List<String> customCategories;
  final List<String> customAccounts;

  const CalculatorPrefs({
    this.isDarkTheme = false,
    this.accentId = 'emerald',
    this.soundEnabled = true,
    this.hapticEnabled = true,
    this.keyShape = KeyShape.squircle,
    this.keyDensity = KeyDensity.spacious,
    this.numberGrouping = NumberGrouping.indian,
    this.decimalPrecision = 'auto',
    this.customCategories = kDefaultCategories,
    this.customAccounts = kDefaultAccounts,
  });

  CalculatorPrefs copyWith({
    bool? isDarkTheme,
    String? accentId,
    bool? soundEnabled,
    bool? hapticEnabled,
    KeyShape? keyShape,
    KeyDensity? keyDensity,
    NumberGrouping? numberGrouping,
    String? decimalPrecision,
    List<String>? customCategories,
    List<String>? customAccounts,
  }) {
    return CalculatorPrefs(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      accentId: accentId ?? this.accentId,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      keyShape: keyShape ?? this.keyShape,
      keyDensity: keyDensity ?? this.keyDensity,
      numberGrouping: numberGrouping ?? this.numberGrouping,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      customCategories: customCategories ?? this.customCategories,
      customAccounts: customAccounts ?? this.customAccounts,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkTheme': isDarkTheme,
      'accentId': accentId,
      'soundEnabled': soundEnabled,
      'hapticEnabled': hapticEnabled,
      'keyShape': keyShape.name,
      'keyDensity': keyDensity.name,
      'numberGrouping': numberGrouping.name,
      'decimalPrecision': decimalPrecision,
      'customCategories': customCategories,
      'customAccounts': customAccounts,
    };
  }

  factory CalculatorPrefs.fromJson(Map<String, dynamic> json) {
    final catsRaw = json['customCategories'];
    final cats = (catsRaw is List && catsRaw.isNotEmpty)
        ? catsRaw.map((e) => e.toString()).toList()
        : List<String>.from(kDefaultCategories);

    final accsRaw = json['customAccounts'];
    final accs = (accsRaw is List && accsRaw.isNotEmpty)
        ? accsRaw.map((e) => e.toString()).toList()
        : List<String>.from(kDefaultAccounts);

    final shapeStr = json['keyShape']?.toString();
    final keyShape = KeyShape.values.firstWhere(
      (e) => e.name == shapeStr,
      orElse: () => KeyShape.squircle,
    );

    final densityStr = json['keyDensity']?.toString();
    final keyDensity = KeyDensity.values.firstWhere(
      (e) => e.name == densityStr,
      orElse: () => KeyDensity.spacious,
    );

    final groupingStr = json['numberGrouping']?.toString();
    final numberGrouping = NumberGrouping.values.firstWhere(
      (e) => e.name == groupingStr,
      orElse: () => NumberGrouping.indian,
    );

    return CalculatorPrefs(
      isDarkTheme: json['isDarkTheme'] == true,
      accentId: json['accentId']?.toString() ?? 'emerald',
      soundEnabled: json['soundEnabled'] is bool ? json['soundEnabled'] as bool : true,
      hapticEnabled: json['hapticEnabled'] is bool ? json['hapticEnabled'] as bool : true,
      keyShape: keyShape,
      keyDensity: keyDensity,
      numberGrouping: numberGrouping,
      decimalPrecision: json['decimalPrecision']?.toString() ?? 'auto',
      customCategories: cats,
      customAccounts: accs,
    );
  }

  String encode() => jsonEncode(toJson());

  static CalculatorPrefs decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return CalculatorPrefs.fromJson(decoded);
      }
    } catch (_) {}
    return const CalculatorPrefs();
  }
}

class HistoryItem {
  final String id;
  final String expression;
  final String result;
  final String tag;
  final bool pinned;
  final String timestamp;

  const HistoryItem({
    required this.id,
    required this.expression,
    required this.result,
    this.tag = '',
    this.pinned = false,
    required this.timestamp,
  });

  HistoryItem copyWith({
    String? id,
    String? expression,
    String? result,
    String? tag,
    bool? pinned,
    String? timestamp,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      tag: tag ?? this.tag,
      pinned: pinned ?? this.pinned,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'tag': tag,
      'pinned': pinned,
      'timestamp': timestamp,
    };
  }

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id']?.toString() ?? '',
      expression: json['expression']?.toString() ?? '',
      result: json['result']?.toString() ?? '',
      tag: json['tag']?.toString() ?? '',
      pinned: json['pinned'] == true,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }

  static String encodeList(List<HistoryItem> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  static List<HistoryItem> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(HistoryItem.fromJson)
            .where((item) => item.id.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}

class BudgetTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final String category;
  final String account;
  final String date;
  final String repeat;
  final String tag;
  final double balanceAfter;

  const BudgetTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.category,
    required this.account,
    required this.date,
    this.repeat = 'None',
    this.tag = '',
    this.balanceAfter = 0.0,
  });

  BudgetTransaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? description,
    String? category,
    String? account,
    String? date,
    String? repeat,
    String? tag,
    double? balanceAfter,
  }) {
    return BudgetTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      account: account ?? this.account,
      date: date ?? this.date,
      repeat: repeat ?? this.repeat,
      tag: tag ?? this.tag,
      balanceAfter: balanceAfter ?? this.balanceAfter,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'description': description,
      'category': category,
      'account': account,
      'date': date,
      'repeat': repeat,
      'tag': tag,
      'balanceAfter': balanceAfter,
    };
  }

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type']?.toString();
    final txType = TransactionType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => TransactionType.expense,
    );
    final rawAmt = json['amount'];
    final parsedAmt = rawAmt is num
        ? rawAmt.toDouble()
        : double.tryParse(rawAmt?.toString() ?? '0') ?? 0.0;
    final rawBal = json['balanceAfter'];
    final parsedBal = rawBal is num
        ? rawBal.toDouble()
        : double.tryParse(rawBal?.toString() ?? '0') ?? 0.0;

    return BudgetTransaction(
      id: json['id']?.toString() ?? '',
      type: txType,
      amount: parsedAmt.isFinite ? parsedAmt : 0.0,
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      account: json['account']?.toString() ?? 'UPI',
      date: json['date']?.toString() ?? '2026-12-02',
      repeat: json['repeat']?.toString() ?? 'None',
      tag: json['tag']?.toString() ?? '',
      balanceAfter: parsedBal.isFinite ? parsedBal : 0.0,
    );
  }

  static String encodeList(List<BudgetTransaction> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  static List<BudgetTransaction> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(BudgetTransaction.fromJson)
            .where((item) => item.id.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}

class LocalStorageService {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  CalculatorPrefs loadPrefs() {
    final raw = _prefs?.getString(StorageKeys.prefs);
    if (raw == null || raw.isEmpty) return const CalculatorPrefs();
    return CalculatorPrefs.decode(raw);
  }

  Future<void> savePrefs(CalculatorPrefs prefs) async {
    await init();
    await _prefs?.setString(StorageKeys.prefs, prefs.encode());
  }

  Future<void> clearPrefs() async {
    await init();
    await _prefs?.remove(StorageKeys.prefs);
  }

  List<HistoryItem> loadHistory() {
    final raw = _prefs?.getString(StorageKeys.history);
    if (raw == null || raw.isEmpty) return const [];
    return HistoryItem.decodeList(raw);
  }

  Future<void> saveHistory(List<HistoryItem> items) async {
    await init();
    await _prefs?.setString(StorageKeys.history, HistoryItem.encodeList(items));
  }

  List<BudgetTransaction> loadBudget() {
    final raw = _prefs?.getString(StorageKeys.budget);
    if (raw == null || raw.isEmpty) return const [];
    return BudgetTransaction.decodeList(raw);
  }

  Future<void> saveBudget(List<BudgetTransaction> items) async {
    await init();
    await _prefs?.setString(StorageKeys.budget, BudgetTransaction.encodeList(items));
  }
}

class AccentPaletteSpec {
  final String id;
  final String label;
  final Color swatch;
  final Color outerBg;
  final Color frameBg;
  final Color frameBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color pillBg;
  final Color pillHover;
  final Color pillBorder;
  final Color digitBg;
  final Color digitHover;
  final Color opBg;
  final Color opHover;
  final Color opBorder;
  final Color opText;
  final Color primaryBtnBg;
  final Color primaryBtnHover;
  final Color primaryBtnFg;
  final Color accentText;
  final Color accentSoftBg;
  final Color accentSoftBorder;
  final Color accentSoftFg;
  final Color focusBorder;
  final Color inputBg;
  final Color inputBorder;
  final Color inputHint;
  final Color menuBg;
  final Color menuItemActiveBg;
  final Color menuItemActiveFg;
  final Color menuItemActiveBorder;
  final Color menuItemIdleFg;
  final Color expenseActiveBg;
  final Color expenseActiveFg;
  final Color expenseSoftBg;
  final Color expenseSoftBorder;
  final Color expenseAmountText;
  final Color incomeSoftBg;
  final Color incomeSoftBorder;

  const AccentPaletteSpec({
    required this.id,
    required this.label,
    required this.swatch,
    required this.outerBg,
    required this.frameBg,
    required this.frameBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.pillBg,
    required this.pillHover,
    required this.pillBorder,
    required this.digitBg,
    required this.digitHover,
    required this.opBg,
    required this.opHover,
    required this.opBorder,
    required this.opText,
    required this.primaryBtnBg,
    required this.primaryBtnHover,
    required this.primaryBtnFg,
    required this.accentText,
    required this.accentSoftBg,
    required this.accentSoftBorder,
    required this.accentSoftFg,
    required this.focusBorder,
    required this.inputBg,
    required this.inputBorder,
    required this.inputHint,
    required this.menuBg,
    required this.menuItemActiveBg,
    required this.menuItemActiveFg,
    required this.menuItemActiveBorder,
    required this.menuItemIdleFg,
    required this.expenseActiveBg,
    required this.expenseActiveFg,
    required this.expenseSoftBg,
    required this.expenseSoftBorder,
    required this.expenseAmountText,
    required this.incomeSoftBg,
    required this.incomeSoftBorder,
  });
}

class ThemePalettes {
  static AccentPaletteSpec resolve(String accentId, bool isDark) {
    final list = isDark ? _darkPalettes : _lightPalettes;
    return list[accentId] ?? list['emerald']!;
  }

  static List<AccentPaletteSpec> swatches() {
    return [
      _lightPalettes['emerald']!,
      _lightPalettes['indigo']!,
      _lightPalettes['amber']!,
      _lightPalettes['rose']!,
      _lightPalettes['slate']!,
    ];
  }

  static final Map<String, AccentPaletteSpec> _lightPalettes = {
    'emerald': const AccentPaletteSpec(
      id: 'emerald',
      label: 'Emerald',
      swatch: Color(0xFF10B981),
      outerBg: Color(0xFFF2FBF7),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFA7F3D0),
      textPrimary: Color(0xFF06281E),
      textSecondary: Color(0xFF3F6A5B),
      textMuted: Color(0xFF5B8577),
      pillBg: Color(0xFFEAF7F1),
      pillHover: Color(0xFFDAF1E6),
      pillBorder: Color(0xFFCDE9DC),
      digitBg: Color(0xFFF6FCFA),
      digitHover: Color(0xFFE8F6F0),
      opBg: Color(0xFFECFDF5),
      opHover: Color(0xFFD1FAE5),
      opBorder: Color(0xFFA7F3D0),
      opText: Color(0xFF047857),
      primaryBtnBg: Color(0xFF059669),
      primaryBtnHover: Color(0xFF10B981),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF059669),
      accentSoftBg: Color(0x2610B981),
      accentSoftBorder: Color(0x6610B981),
      accentSoftFg: Color(0xFF064E3B),
      focusBorder: Color(0xFF10B981),
      inputBg: Color(0xFFF4FBF7),
      inputBorder: Color(0xFFCDE9DC),
      inputHint: Color(0xFF6D9487),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFECFDF5),
      menuItemActiveFg: Color(0xFF022C22),
      menuItemActiveBorder: Color(0xFFA7F3D0),
      menuItemIdleFg: Color(0xFF1F4739),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'indigo': const AccentPaletteSpec(
      id: 'indigo',
      label: 'Royal Indigo',
      swatch: Color(0xFF6366F1),
      outerBg: Color(0xFFF3F5FF),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFC7D2FE),
      textPrimary: Color(0xFF12163A),
      textSecondary: Color(0xFF48507D),
      textMuted: Color(0xFF6A739E),
      pillBg: Color(0xFFECEFFF),
      pillHover: Color(0xFFDFE4FF),
      pillBorder: Color(0xFFCFD6FF),
      digitBg: Color(0xFFF7F8FF),
      digitHover: Color(0xFFEBEEFF),
      opBg: Color(0xFFEEF2FF),
      opHover: Color(0xFFE0E7FF),
      opBorder: Color(0xFFC7D2FE),
      opText: Color(0xFF4338CA),
      primaryBtnBg: Color(0xFF4F46E5),
      primaryBtnHover: Color(0xFF6366F1),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF4F46E5),
      accentSoftBg: Color(0x266366F1),
      accentSoftBorder: Color(0x666366F1),
      accentSoftFg: Color(0xFF312E81),
      focusBorder: Color(0xFF6366F1),
      inputBg: Color(0xFFF4F6FF),
      inputBorder: Color(0xFFCFD6FF),
      inputHint: Color(0xFF7880AB),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFEEF2FF),
      menuItemActiveFg: Color(0xFF1E1B4B),
      menuItemActiveBorder: Color(0xFFC7D2FE),
      menuItemIdleFg: Color(0xFF28305E),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'amber': const AccentPaletteSpec(
      id: 'amber',
      label: 'Amber Gold',
      swatch: Color(0xFFD97706),
      outerBg: Color(0xFFFDF8EF),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFFDE68A),
      textPrimary: Color(0xFF2B1A04),
      textSecondary: Color(0xFF6E522B),
      textMuted: Color(0xFF8C6E45),
      pillBg: Color(0xFFFAF1E1),
      pillHover: Color(0xFFF4E5C8),
      pillBorder: Color(0xFFEAD3AB),
      digitBg: Color(0xFFFEFBF5),
      digitHover: Color(0xFFF7EDD9),
      opBg: Color(0xFFFFFBEB),
      opHover: Color(0xFFFEF3C7),
      opBorder: Color(0xFFFDE68A),
      opText: Color(0xFF92400E),
      primaryBtnBg: Color(0xFFD97706),
      primaryBtnHover: Color(0xFFF59E0B),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFD97706),
      accentSoftBg: Color(0x26D97706),
      accentSoftBorder: Color(0x66D97706),
      accentSoftFg: Color(0xFF78350F),
      focusBorder: Color(0xFFD97706),
      inputBg: Color(0xFFFCF7ED),
      inputBorder: Color(0xFFEAD3AB),
      inputHint: Color(0xFF9C7E54),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFFFFBEB),
      menuItemActiveFg: Color(0xFF451A03),
      menuItemActiveBorder: Color(0xFFFDE68A),
      menuItemIdleFg: Color(0xFF4D3719),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'rose': const AccentPaletteSpec(
      id: 'rose',
      label: 'Rose Quartz',
      swatch: Color(0xFFE11D48),
      outerBg: Color(0xFFFFF3F6),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFFECDD3),
      textPrimary: Color(0xFF2E0914),
      textSecondary: Color(0xFF754352),
      textMuted: Color(0xFF946070),
      pillBg: Color(0xFFFCE9EE),
      pillHover: Color(0xFFF8D8E1),
      pillBorder: Color(0xFFF2C2CF),
      digitBg: Color(0xFFFFF8FA),
      digitHover: Color(0xFFFAE6EC),
      opBg: Color(0xFFFFF1F2),
      opHover: Color(0xFFFFE4E6),
      opBorder: Color(0xFFFECDD3),
      opText: Color(0xFFBE123C),
      primaryBtnBg: Color(0xFFE11D48),
      primaryBtnHover: Color(0xFFF43F5E),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFE11D48),
      accentSoftBg: Color(0x26E11D48),
      accentSoftBorder: Color(0x66E11D48),
      accentSoftFg: Color(0xFF881337),
      focusBorder: Color(0xFFE11D48),
      inputBg: Color(0xFFFFF5F8),
      inputBorder: Color(0xFFF2C2CF),
      inputHint: Color(0xFFA36F7F),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFFFF1F2),
      menuItemActiveFg: Color(0xFF4C0519),
      menuItemActiveBorder: Color(0xFFFECDD3),
      menuItemIdleFg: Color(0xFF542936),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'slate': const AccentPaletteSpec(
      id: 'slate',
      label: 'Slate Mono',
      swatch: Color(0xFF475569),
      outerBg: Color(0xFFF4F6F8),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFE2E8F0),
      textPrimary: Color(0xFF0F172A),
      textSecondary: Color(0xFF475569),
      textMuted: Color(0xFF64748B),
      pillBg: Color(0xFFEEF1F5),
      pillHover: Color(0xFFE2E7EE),
      pillBorder: Color(0xFFCBD5E1),
      digitBg: Color(0xFFF8FAFC),
      digitHover: Color(0xFFEDF1F6),
      opBg: Color(0xFFF1F5F9),
      opHover: Color(0xFFE2E8F0),
      opBorder: Color(0xFFCBD5E1),
      opText: Color(0xFF1E293B),
      primaryBtnBg: Color(0xFF1E293B),
      primaryBtnHover: Color(0xFF334155),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF334155),
      accentSoftBg: Color(0x26475569),
      accentSoftBorder: Color(0x66475569),
      accentSoftFg: Color(0xFF0F172A),
      focusBorder: Color(0xFF64748B),
      inputBg: Color(0xFFF6F8FA),
      inputBorder: Color(0xFFCBD5E1),
      inputHint: Color(0xFF738296),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFF1F5F9),
      menuItemActiveFg: Color(0xFF020617),
      menuItemActiveBorder: Color(0xFFCBD5E1),
      menuItemIdleFg: Color(0xFF334155),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
  };

  static final Map<String, AccentPaletteSpec> _darkPalettes = {
    'emerald': const AccentPaletteSpec(
      id: 'emerald',
      label: 'Emerald',
      swatch: Color(0xFF10B981),
      outerBg: Color(0xFF041712),
      frameBg: Color(0xFF08221A),
      frameBorder: Color(0xFF154738),
      textPrimary: Color(0xFFECFDF5),
      textSecondary: Color(0xBFA7F3D0),
      textMuted: Color(0x996EE7B7),
      pillBg: Color(0xFF0D2F25),
      pillHover: Color(0xFF123D30),
      pillBorder: Color(0xFF154738),
      digitBg: Color(0xFF0A281F),
      digitHover: Color(0xFF0F382B),
      opBg: Color(0xFF022C22),
      opHover: Color(0xFF064E3B),
      opBorder: Color(0x99047857),
      opText: Color(0xFF6EE7B7),
      primaryBtnBg: Color(0xFF10B981),
      primaryBtnHover: Color(0xFF34D399),
      primaryBtnFg: Color(0xFF022C22),
      accentText: Color(0xFF34D399),
      accentSoftBg: Color(0x3310B981),
      accentSoftBorder: Color(0x7310B981),
      accentSoftFg: Color(0xFFA7F3D0),
      focusBorder: Color(0xFF34D399),
      inputBg: Color(0xFF0D2F25),
      inputBorder: Color(0xFF154738),
      inputHint: Color(0x66A7F3D0),
      menuBg: Color(0xFF0B2A20),
      menuItemActiveBg: Color(0xB3064E3B),
      menuItemActiveFg: Color(0xFFD1FAE5),
      menuItemActiveBorder: Color(0x99059669),
      menuItemIdleFg: Color(0xD9D1FAE5),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'indigo': const AccentPaletteSpec(
      id: 'indigo',
      label: 'Royal Indigo',
      swatch: Color(0xFF6366F1),
      outerBg: Color(0xFF090C1F),
      frameBg: Color(0xFF0F1430),
      frameBorder: Color(0xFF242E63),
      textPrimary: Color(0xFFEEF2FF),
      textSecondary: Color(0xBFC7D2FE),
      textMuted: Color(0x99A5B4FC),
      pillBg: Color(0xFF161E45),
      pillHover: Color(0xFF1E2859),
      pillBorder: Color(0xFF242E63),
      digitBg: Color(0xFF121838),
      digitHover: Color(0xFF19224D),
      opBg: Color(0xFF1E1B4B),
      opHover: Color(0xFF312E81),
      opBorder: Color(0x994338CA),
      opText: Color(0xFFA5B4FC),
      primaryBtnBg: Color(0xFF6366F1),
      primaryBtnHover: Color(0xFF818CF8),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF818CF8),
      accentSoftBg: Color(0x336366F1),
      accentSoftBorder: Color(0x736366F1),
      accentSoftFg: Color(0xFFC7D2FE),
      focusBorder: Color(0xFF818CF8),
      inputBg: Color(0xFF161E45),
      inputBorder: Color(0xFF242E63),
      inputHint: Color(0x66C7D2FE),
      menuBg: Color(0xFF131A3D),
      menuItemActiveBg: Color(0xB3312E81),
      menuItemActiveFg: Color(0xFFE0E7FF),
      menuItemActiveBorder: Color(0x994F46E5),
      menuItemIdleFg: Color(0xD9E0E7FF),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'amber': const AccentPaletteSpec(
      id: 'amber',
      label: 'Amber Gold',
      swatch: Color(0xFFD97706),
      outerBg: Color(0xFF171005),
      frameBg: Color(0xFF221808),
      frameBorder: Color(0xFF4A3512),
      textPrimary: Color(0xFFFFFBEB),
      textSecondary: Color(0xBFFDE68A),
      textMuted: Color(0x99FCD34D),
      pillBg: Color(0xFF2E210C),
      pillHover: Color(0xFF3D2C10),
      pillBorder: Color(0xFF4A3512),
      digitBg: Color(0xFF271B0A),
      digitHover: Color(0xFF36260E),
      opBg: Color(0xFF451A03),
      opHover: Color(0xFF78350F),
      opBorder: Color(0x99B45309),
      opText: Color(0xFFFCD34D),
      primaryBtnBg: Color(0xFFF59E0B),
      primaryBtnHover: Color(0xFFFBBF24),
      primaryBtnFg: Color(0xFF451A03),
      accentText: Color(0xFFFBBF24),
      accentSoftBg: Color(0x33F59E0B),
      accentSoftBorder: Color(0x73F59E0B),
      accentSoftFg: Color(0xFFFDE68A),
      focusBorder: Color(0xFFFBBF24),
      inputBg: Color(0xFF2E210C),
      inputBorder: Color(0xFF4A3512),
      inputHint: Color(0x66FDE68A),
      menuBg: Color(0xFF291D0A),
      menuItemActiveBg: Color(0xB378350F),
      menuItemActiveFg: Color(0xFFFEF3C7),
      menuItemActiveBorder: Color(0x99D97706),
      menuItemIdleFg: Color(0xD9FEF3C7),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'rose': const AccentPaletteSpec(
      id: 'rose',
      label: 'Rose Quartz',
      swatch: Color(0xFFE11D48),
      outerBg: Color(0xFF19070D),
      frameBg: Color(0xFF240B14),
      frameBorder: Color(0xFF521A2D),
      textPrimary: Color(0xFFFFF1F2),
      textSecondary: Color(0xBFFECDD3),
      textMuted: Color(0x99FDA4AF),
      pillBg: Color(0xFF300F1B),
      pillHover: Color(0xFF401524),
      pillBorder: Color(0xFF521A2D),
      digitBg: Color(0xFF290D17),
      digitHover: Color(0xFF381220),
      opBg: Color(0xFF4C0519),
      opHover: Color(0xFF881337),
      opBorder: Color(0x99BE123C),
      opText: Color(0xFFFDA4AF),
      primaryBtnBg: Color(0xFFF43F5E),
      primaryBtnHover: Color(0xFFFB7185),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFFB7185),
      accentSoftBg: Color(0x33F43F5E),
      accentSoftBorder: Color(0x73F43F5E),
      accentSoftFg: Color(0xFFFECDD3),
      focusBorder: Color(0xFFFB7185),
      inputBg: Color(0xFF300F1B),
      inputBorder: Color(0xFF521A2D),
      inputHint: Color(0x66FECDD3),
      menuBg: Color(0xFF2B0E18),
      menuItemActiveBg: Color(0xB3881337),
      menuItemActiveFg: Color(0xFFFFE4E6),
      menuItemActiveBorder: Color(0x99E11D48),
      menuItemIdleFg: Color(0xD9FFE4E6),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'slate': const AccentPaletteSpec(
      id: 'slate',
      label: 'Slate Mono',
      swatch: Color(0xFF475569),
      outerBg: Color(0xFF090D14),
      frameBg: Color(0xFF101622),
      frameBorder: Color(0xFF263247),
      textPrimary: Color(0xFFF8FAFC),
      textSecondary: Color(0xBFCBD5E1),
      textMuted: Color(0xA694A3B8),
      pillBg: Color(0xFF182133),
      pillHover: Color(0xFF212D45),
      pillBorder: Color(0xFF263247),
      digitBg: Color(0xFF131B29),
      digitHover: Color(0xFF1B263A),
      opBg: Color(0xFF1E293B),
      opHover: Color(0xFF334155),
      opBorder: Color(0x99475569),
      opText: Color(0xFFE2E8F0),
      primaryBtnBg: Color(0xFFE2E8F0),
      primaryBtnHover: Color(0xFFFFFFFF),
      primaryBtnFg: Color(0xFF020617),
      accentText: Color(0xFFCBD5E1),
      accentSoftBg: Color(0x3364748B),
      accentSoftBorder: Color(0x7394A3B8),
      accentSoftFg: Color(0xFFE2E8F0),
      focusBorder: Color(0xFF94A3B8),
      inputBg: Color(0xFF182133),
      inputBorder: Color(0xFF263247),
      inputHint: Color(0x66CBD5E1),
      menuBg: Color(0xFF151D2E),
      menuItemActiveBg: Color(0xB3334155),
      menuItemActiveFg: Color(0xFFFFFFFF),
      menuItemActiveBorder: Color(0x9964748B),
      menuItemIdleFg: Color(0xD9E2E8F0),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
  };
}

class NumberFormatter {
  static String formatNumberRaw(double numVal, String precision) {
    if (!numVal.isFinite) return 'Error';
    if (numVal == 0.0) return '0';
    if (numVal.abs() > 1e13) {
      final expStr = numVal.toStringAsExponential(4);
      return expStr;
    }

    if (precision != 'auto') {
      final places = int.tryParse(precision);
      if (places != null && places >= 0 && places <= 8) {
        final factor = math.pow(10, places).toDouble();
        final fixed = (numVal * factor).round() / factor;
        if (places == 0) {
          return fixed.round().toString();
        }
        var asStr = fixed.toStringAsFixed(places);
        if (asStr.contains('.')) {
          asStr = asStr.replaceFirst(RegExp(r'0+$'), '');
          asStr = asStr.replaceFirst(RegExp(r'\.$'), '');
        }
        if (asStr == '-0') return '0';
        return asStr;
      }
    }

    final rounded = (numVal * 1e8).round() / 1e8;
    if (rounded.abs() < 1e-8) return '0';
    if ((rounded - rounded.roundToDouble()).abs() < 1e-9) {
      final intVal = rounded.round();
      return intVal.toString();
    }
    var asStr = rounded.toString();
    if (asStr.contains('e') || asStr.contains('E')) return asStr;
    if (asStr.contains('.')) {
      asStr = asStr.replaceFirst(RegExp(r'0+$'), '');
      asStr = asStr.replaceFirst(RegExp(r'\.$'), '');
    }
    return asStr == '-0' ? '0' : asStr;
  }

  static String formatGroupedNumber(String rawStr, NumberGrouping grouping) {
    if (rawStr.isEmpty ||
        rawStr == 'Error' ||
        rawStr.contains('e') ||
        rawStr.contains('E')) {
      return rawStr;
    }

    final isNeg = rawStr.startsWith('-');
    final unsigned = isNeg ? rawStr.substring(1) : rawStr;
    final dotIdx = unsigned.indexOf('.');
    final intPart = dotIdx >= 0 ? unsigned.substring(0, dotIdx) : unsigned;
    final decPart = dotIdx >= 0 ? unsigned.substring(dotIdx) : '';

    if (!RegExp(r'^\d+$').hasMatch(intPart)) return rawStr;
    if (intPart.length > 15) return rawStr;

    final groupedInt = grouping == NumberGrouping.indian
        ? _groupIndian(intPart)
        : _groupInternational(intPart);

    return '${isNeg ? '-' : ''}$groupedInt$decPart';
  }

  static String _groupInternational(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final firstGroupLen = digits.length % 3;
    var index = 0;
    if (firstGroupLen > 0) {
      buffer.write(digits.substring(0, firstGroupLen));
      index = firstGroupLen;
    }
    while (index < digits.length) {
      if (buffer.isNotEmpty) buffer.write(',');
      buffer.write(digits.substring(index, index + 3));
      index += 3;
    }
    return buffer.toString();
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rem = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rem.length > 2) {
      groups.add(rem.substring(rem.length - 2));
      rem = rem.substring(0, rem.length - 2);
    }
    if (rem.isNotEmpty) {
      groups.add(rem);
    }
    return '${groups.reversed.join(',')},$lastThree';
  }

  static String formatSignedCurrency(double amount, NumberGrouping grouping) {
    final safeVal = amount.isFinite ? amount : 0.0;
    final isNeg = safeVal < -0.004;
    final absFixed = safeVal.abs().toStringAsFixed(2);
    final grouped = formatGroupedNumber(absFixed, grouping);
    return isNeg ? '−₹$grouped' : '₹$grouped';
  }
}

class ExpressionEvaluator {
  static double computeFactorial(double n) {
    if (n != n.roundToDouble() || n < 0) return double.nan;
    final intVal = n.round();
    if (intVal > 170) return double.infinity;
    double res = 1.0;
    for (int i = 2; i <= intVal; i++) {
      res *= i;
    }
    return res;
  }

  static String resolvePercentTokens(String rawExpr, String precision) {
    var expr = rawExpr;
    var prevExpr = '';
    var guard = 0;
    final pctPattern = RegExp(r'([+\-×÷*/−]\s*)?(\d+(?:\.\d+)?)%');

    while (expr != prevExpr && guard < 20) {
      prevExpr = expr;
      guard++;
      final match = pctPattern.firstMatch(expr);
      if (match == null) break;

      final fullMatch = match.group(0)!;
      final opPart = match.group(1);
      final numStr = match.group(2)!;
      final offset = match.start;
      final pctNum = double.tryParse(numStr);
      if (pctNum == null || !pctNum.isFinite) {
        break;
      }

      String replacement;
      if (opPart == null) {
        replacement = '($pctNum / 100)';
      } else {
        final cleanOp = opPart.trim();
        final beforeOp = expr.substring(0, offset).trim();
        if (cleanOp == '+' || cleanOp == '-' || cleanOp == '−') {
          final baseVal = evaluateStandardExpression(
            beforeOp,
            skipPercent: true,
            precision: precision,
          );
          final baseNum = double.tryParse(baseVal);
          if (baseVal != 'Error' && baseNum != null && baseNum.isFinite) {
            final delta = (baseNum.abs() * pctNum) / 100.0;
            replacement = '${cleanOp == '+' ? '+' : '-'} $delta';
          } else {
            final mappedOp = cleanOp == '−' ? '-' : cleanOp;
            replacement = '$mappedOp ($pctNum / 100)';
          }
        } else {
          final mappedOp = cleanOp == '−' ? '-' : cleanOp;
          replacement = '$mappedOp ($pctNum / 100)';
        }
      }

      expr = expr.replaceRange(match.start, match.end, replacement);
      if (expr == prevExpr && fullMatch.isNotEmpty) {
        break;
      }
    }

    return expr;
  }

  static String evaluateStandardExpression(
    String expr, {
    bool skipPercent = false,
    String precision = 'auto',
  }) {
    if (expr.trim().isEmpty) return '0';
    final prepared = skipPercent ? expr : resolvePercentTokens(expr, precision);

    var sanitized = prepared
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('^', '**');

    sanitized = sanitized.replaceAllMapped(
      RegExp(r'(\d|\))\s*\('),
      (m) => '${m.group(1)}*(',
    );
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'\)\s*(\d)'),
      (m) => ')*${m.group(1)}',
    );

    sanitized = sanitized.replaceAll(RegExp(r'[+\-*/.]+$'), '');

    final openCount = '('.allMatches(sanitized).length;
    final closeCount = ')'.allMatches(sanitized).length;
    if (openCount > closeCount) {
      sanitized = '$sanitized${')' * (openCount - closeCount)}';
    }

    if (sanitized.trim().isEmpty) return '0';
    if (!RegExp(r'^[0-9+\-*/().eE\s]+$').hasMatch(sanitized)) {
      return 'Error';
    }

    try {
      final tokens = _tokenize(sanitized);
      if (tokens == null || tokens.isEmpty) return 'Error';
      final parser = _Parser(tokens);
      final value = parser.parseExpression();
      if (!parser.isAtEnd || !value.isFinite) return 'Error';
      return NumberFormatter.formatNumberRaw(value, precision);
    } catch (_) {
      return 'Error';
    }
  }

  static List<_Token>? _tokenize(String input) {
    final tokens = <_Token>[];
    var i = 0;
    while (i < input.length) {
      final ch = input[i];
      if (ch.trim().isEmpty) {
        i++;
        continue;
      }
      if (RegExp(r'[0-9.]').hasMatch(ch)) {
        final start = i;
        var hasDot = ch == '.';
        i++;
        while (i < input.length) {
          final c = input[i];
          if (c == '.') {
            if (hasDot) return null;
            hasDot = true;
            i++;
          } else if (RegExp(r'[0-9]').hasMatch(c)) {
            i++;
          } else if ((c == 'e' || c == 'E') &&
              i + 1 < input.length &&
              (RegExp(r'[0-9]').hasMatch(input[i + 1]) ||
                  ((input[i + 1] == '+' || input[i + 1] == '-') &&
                      i + 2 < input.length &&
                      RegExp(r'[0-9]').hasMatch(input[i + 2])))) {
            i++;
            if (input[i] == '+' || input[i] == '-') i++;
            while (i < input.length && RegExp(r'[0-9]').hasMatch(input[i])) {
              i++;
            }
          } else {
            break;
          }
        }
        final numText = input.substring(start, i);
        final parsed = double.tryParse(numText);
        if (parsed == null) return null;
        tokens.add(_Token(_TokenType.number, parsed, numText));
        continue;
      }
      if (ch == '+' || ch == '-') {
        tokens.add(_Token(_TokenType.plusMinus, 0, ch));
        i++;
        continue;
      }
      if (ch == '*' && i + 1 < input.length && input[i + 1] == '*') {
        tokens.add(_Token(_TokenType.pow, 0, '**'));
        i += 2;
        continue;
      }
      if (ch == '*') {
        tokens.add(_Token(_TokenType.mul, 0, '*'));
        i++;
        continue;
      }
      if (ch == '/') {
        tokens.add(_Token(_TokenType.div, 0, '/'));
        i++;
        continue;
      }
      if (ch == '(') {
        tokens.add(_Token(_TokenType.lparen, 0, '('));
        i++;
        continue;
      }
      if (ch == ')') {
        tokens.add(_Token(_TokenType.rparen, 0, ')'));
        i++;
        continue;
      }
      return null;
    }
    return tokens;
  }
}

enum _TokenType { number, plusMinus, mul, div, pow, lparen, rparen }

class _Token {
  final _TokenType type;
  final double value;
  final String lexeme;

  const _Token(this.type, this.value, this.lexeme);
}

class _Parser {
  final List<_Token> tokens;
  int pos = 0;

  _Parser(this.tokens);

  bool get isAtEnd => pos >= tokens.length;

  _Token? get _current => pos < tokens.length ? tokens[pos] : null;

  _Token _consume() => tokens[pos++];

  double parseExpression() => _parseAddSub();

  double _parseAddSub() {
    var left = _parseMulDiv();
    while (!isAtEnd) {
      final tok = _current!;
      if (tok.type == _TokenType.plusMinus && (tok.lexeme == '+' || tok.lexeme == '-')) {
        _consume();
        final right = _parseMulDiv();
        left = tok.lexeme == '+' ? left + right : left - right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parseMulDiv() {
    var left = _parsePower();
    while (!isAtEnd) {
      final tok = _current!;
      if (tok.type == _TokenType.mul || tok.type == _TokenType.div) {
        _consume();
        final right = _parsePower();
        if (tok.type == _TokenType.mul) {
          left = left * right;
        } else {
          if (right == 0.0) return double.nan;
          left = left / right;
        }
      } else {
        break;
      }
    }
    return left;
  }

  double _parsePower() {
    final base = _parseUnary();
    if (!isAtEnd && _current!.type == _TokenType.pow) {
      _consume();
      final exp = _parsePower();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    if (!isAtEnd && _current!.type == _TokenType.plusMinus) {
      final op = _consume().lexeme;
      final val = _parseUnary();
      return op == '-' ? -val : val;
    }
    return _parsePrimary();
  }

  double _parsePrimary() {
    if (isAtEnd) throw const FormatException('Unexpected end of expression');
    final tok = _consume();
    if (tok.type == _TokenType.number) {
      return tok.value;
    }
    if (tok.type == _TokenType.lparen) {
      final val = _parseAddSub();
      if (!isAtEnd && _current!.type == _TokenType.rparen) {
        _consume();
      }
      return val;
    }
    throw FormatException('Unexpected token ${tok.lexeme}');
  }
}

class BalanceCalculator {
  static List<BudgetTransaction> recomputeRunningBalances(List<BudgetTransaction> txList) {
    if (txList.isEmpty) return const [];
    final chronological = txList.reversed.toList();
    double running = 0.0;
    final updatedChronological = chronological.map((tx) {
      final delta = tx.type == TransactionType.income ? tx.amount : -tx.amount;
      running = ((running + delta) * 100.0).round() / 100.0;
      return tx.copyWith(balanceAfter: running);
    }).toList();
    return updatedChronological.reversed.toList();
  }

  static double availableBalance(List<BudgetTransaction> txList) {
    if (txList.isEmpty) return 0.0;
    final latest = txList.first.balanceAfter;
    return latest.isFinite ? latest : 0.0;
  }

  static double projectedBalanceAfter({
    required double currentBalance,
    required double amountInput,
    required TransactionType txType,
  }) {
    final validAmount = (amountInput.isFinite && amountInput > 0) ? amountInput : 0.0;
    final delta = txType == TransactionType.income ? validAmount : -validAmount;
    return ((currentBalance + delta) * 100.0).round() / 100.0;
  }
}

class UndoActionPayload {
  final HistoryItem historyItem;
  const UndoActionPayload.history(this.historyItem);
}

class NumberBounds {
  final int start;
  final int end;
  final String token;
  const NumberBounds({required this.start, required this.end, required this.token});
}

class CalculatorController extends ChangeNotifier {
  final LocalStorageService _storage;

  CalculatorController(this._storage) {
    _prefs = _storage.loadPrefs();
    _historyItems = _storage.loadHistory();
    _budgetTransactions = BalanceCalculator.recomputeRunningBalances(_storage.loadBudget());
  }

  CalculatorPrefs _prefs = const CalculatorPrefs();
  List<HistoryItem> _historyItems = const [];
  List<BudgetTransaction> _budgetTransactions = const [];

  String _statusBanner = '';
  UndoActionPayload? _undoPayload;
  Timer? _toastTimer;

  CalcMode _mode = CalcMode.standard;
  String _formula = '0';
  int? _cursorPos;
  AngleUnit _angleUnit = AngleUnit.deg;
  bool _justEvaluated = false;

  double _memoryValue = 0.0;
  bool _hasMemory = false;
  String _lastAnswer = '0';

  GstMode _gstMode = GstMode.add;
  bool _splitPopoverOpen = false;

  ProgBase _progBase = ProgBase.dec;
  int _progValue = 0;
  String? _progPendingOp;
  int? _progOperandA;
  bool _progResetNext = false;

  bool _customizeOpen = false;
  bool _historyOpen = false;
  String _historySearch = '';

  bool _budgetModalOpen = false;
  TransactionType _txType = TransactionType.expense;
  String _txAmount = '0.00';
  String _txDescription = '';
  String _txCategory = 'Shopping';
  String _txAccount = 'UPI';
  String _txDate = '2026-12-02';
  String _txRepeat = 'None';
  String _txTag = '';
  String? _openSelectField;
  String? _addingInlineType;
  String _inlineNewLabel = '';

  CalculatorPrefs get prefs => _prefs;
  bool get isDarkTheme => _prefs.isDarkTheme;
  String get accentId => _prefs.accentId;
  bool get soundEnabled => _prefs.soundEnabled;
  bool get hapticEnabled => _prefs.hapticEnabled;
  KeyShape get keyShape => _prefs.keyShape;
  KeyDensity get keyDensity => _prefs.keyDensity;
  NumberGrouping get numberGrouping => _prefs.numberGrouping;
  String get decimalPrecision => _prefs.decimalPrecision;
  List<String> get customCategories => _prefs.customCategories;
  List<String> get customAccounts => _prefs.customAccounts;

  String get statusBanner => _statusBanner;
  UndoActionPayload? get undoPayload => _undoPayload;

  CalcMode get mode => _mode;
  String get formula => _formula;
  int? get cursorPos => _cursorPos;
  AngleUnit get angleUnit => _angleUnit;
  bool get justEvaluated => _justEvaluated;

  double get memoryValue => _memoryValue;
  bool get hasMemory => _hasMemory;
  String get lastAnswer => _lastAnswer;

  GstMode get gstMode => _gstMode;
  bool get splitPopoverOpen => _splitPopoverOpen;

  ProgBase get progBase => _progBase;
  int get progValue => _progValue;
  String? get progPendingOp => _progPendingOp;

  bool get customizeOpen => _customizeOpen;
  bool get historyOpen => _historyOpen;
  String get historySearch => _historySearch;
  List<HistoryItem> get historyItems => _historyItems;

  bool get budgetModalOpen => _budgetModalOpen;
  TransactionType get txType => _txType;
  String get txAmount => _txAmount;
  String get txDescription => _txDescription;
  String get txCategory => _txCategory;
  String get txAccount => _txAccount;
  String get txDate => _txDate;
  String get txRepeat => _txRepeat;
  String get txTag => _txTag;
  String? get openSelectField => _openSelectField;
  String? get addingInlineType => _addingInlineType;
  String get inlineNewLabel => _inlineNewLabel;

  bool get isCompactMode => _mode == CalcMode.scientific || _mode == CalcMode.programmer;

  int get effectiveCursorPos {
    final pos = _cursorPos;
    if (pos == null || pos < 0 || pos > _formula.length) {
      return _formula.length;
    }
    return pos;
  }

  double get availableBalance {
    if (_arthaAccounts.isNotEmpty) {
      final acc = _arthaAccounts.firstWhere(
        (a) => a['id'] == _selectedArthaAccountId,
        orElse: () => _arthaAccounts.first,
      );
      if (acc['balance'] is num) return (acc['balance'] as num).toDouble();
    }
    return BalanceCalculator.availableBalance(_budgetTransactions);
  }

  List<Map<String, dynamic>> _arthaAccounts = [];
  List<Map<String, dynamic>> get arthaAccounts => _arthaAccounts;
  String? _selectedArthaAccountId;
  String? get selectedArthaAccountId => _selectedArthaAccountId;

  void setSelectedArthaAccount(String? id) {
    _selectedArthaAccountId = id;
    notifyListeners();
  }

  Future<void> syncArthaFlowAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        if (decoded['accounts'] is List) {
          final list = <Map<String, dynamic>>[];
          final accLabels = <String>[];
          for (final a in decoded['accounts'] as List) {
            if (a is Map<String, dynamic>) {
              list.add(a);
              final name = (a['name'] ?? '').toString().trim();
              final bal = (a['balance'] is num)
                  ? (a['balance'] as num).toDouble().toStringAsFixed(0)
                  : '0';
              final label = '$name (₹$bal)';
              if (name.isNotEmpty && !accLabels.contains(label)) {
                accLabels.add(label);
              }
            }
          }
          if (list.isNotEmpty) {
            _arthaAccounts = list;
            _selectedArthaAccountId ??= list.first['id']?.toString();
            _prefs = _prefs.copyWith(customAccounts: accLabels);
          }
        }
        if (decoded['categories'] is List) {
          final merged = <String>[];
          for (final c in decoded['categories'] as List) {
            if (c is Map) {
              final name = (c['name'] ?? '').toString().trim();
              if (name.isNotEmpty && !merged.contains(name)) {
                merged.add(name);
              }
            }
          }
          if (merged.isNotEmpty) {
            _prefs = _prefs.copyWith(customCategories: merged);
          }
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveToArthaFlow({
    required double amount,
    required bool isIncome,
    required String category,
    required String note,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final accId = _selectedArthaAccountId ??
          ((decoded['accounts'] as List?)?.isNotEmpty == true
              ? (decoded['accounts'] as List).first['id']?.toString()
              : 'acc-1');
      final accounts = List<Map<String, dynamic>>.from(
        (decoded['accounts'] as List? ?? const []).whereType<Map<String, dynamic>>(),
      );
      for (var i = 0; i < accounts.length; i++) {
        if (accounts[i]['id']?.toString() == accId) {
          final cur = (accounts[i]['balance'] is num)
              ? (accounts[i]['balance'] as num).toDouble()
              : 0.0;
          accounts[i] = {
            ...accounts[i],
            'balance': isIncome ? cur + amount : cur - amount,
          };
        }
      }
      final txs = List<dynamic>.from(decoded['transactions'] as List? ?? const []);
      final now = DateTime.now();
      txs.insert(0, {
        'id': 'calc-${now.microsecondsSinceEpoch}',
        'title': note.isEmpty ? category : note,
        'amount': amount,
        'type': isIncome ? 'income' : 'expense',
        'category': category,
        'accountId': accId,
        'date': now.toIso8601String(),
        'paymentMethod': 'UPI',
        'notes': note.isEmpty ? category : note,
      });
      decoded['accounts'] = accounts;
      decoded['transactions'] = txs;
      await prefs.setString('arthaflow_fintech_flutter_v1', jsonEncode(decoded));
      _arthaAccounts = accounts;
      notifyListeners();
    } catch (_) {}
  }

  double get projectedBalanceAfter {
    final parsed = double.tryParse(_txAmount) ?? 0.0;
    return BalanceCalculator.projectedBalanceAfter(
      currentBalance: availableBalance,
      amountInput: parsed,
      txType: _txType,
    );
  }

  String get livePreview {
    if (_mode == CalcMode.programmer) {
      final absInt = _progValue.abs();
      return 'DEC $_progValue · HEX 0x${absInt.toRadixString(16).toUpperCase()}';
    }
    if (_formula.isEmpty || _formula == 'Error') return '';
    final withoutLeadingSign = _formula.startsWith('-') ? _formula.substring(1) : _formula;
    final hasOpOrParen = RegExp(r'[+\-×÷^()%]').hasMatch(withoutLeadingSign);
    if (!hasOpOrParen) return '';
    final evalResult = ExpressionEvaluator.evaluateStandardExpression(
      _formula,
      precision: _prefs.decimalPrecision,
    );
    if (evalResult == 'Error') return '';
    return '= ${NumberFormatter.formatGroupedNumber(evalResult, _prefs.numberGrouping)}';
  }

  double get activeNumericAmount {
    if (_mode == CalcMode.programmer) {
      return _progValue.abs().toDouble();
    }
    if (_formula.isNotEmpty && _formula != 'Error') {
      final evaluated = ExpressionEvaluator.evaluateStandardExpression(
        _formula,
        precision: _prefs.decimalPrecision,
      );
      if (evaluated != 'Error') {
        final parsed = double.tryParse(evaluated);
        if (parsed != null && parsed.isFinite) return parsed.abs();
      }
      final bounds = getActiveNumberBounds(_formula, effectiveCursorPos);
      final parsedToken = double.tryParse(bounds.token);
      if (parsedToken != null && parsedToken.isFinite) return parsedToken.abs();
    }
    return 0.0;
  }

  String get mainDisplayValue {
    if (_mode == CalcMode.programmer) {
      return formatInBase(_progValue, _progBase);
    }
    return _formula.isEmpty ? '0' : _formula;
  }

  List<HistoryItem> get filteredHistory {
    final q = _historySearch.trim().toLowerCase();
    final list = q.isEmpty
        ? List<HistoryItem>.from(_historyItems)
        : _historyItems.where((h) {
            return h.expression.toLowerCase().contains(q) ||
                h.result.toLowerCase().contains(q) ||
                h.tag.toLowerCase().contains(q) ||
                h.timestamp.toLowerCase().contains(q);
          }).toList();

    list.sort((a, b) {
      final aPin = a.pinned ? 1 : 0;
      final bPin = b.pinned ? 1 : 0;
      return bPin.compareTo(aPin);
    });
    return list;
  }

  void triggerKeyFeedback(String kind) {
    if (_prefs.hapticEnabled) {
      try {
        if (kind == 'primary') {
          HapticFeedback.mediumImpact();
        } else {
          HapticFeedback.lightImpact();
        }
      } catch (_) {}
    }
    if (_prefs.soundEnabled) {
      _CalcSoundPlayer.playClick();
    }
  }

  void showToast(String msg, {UndoActionPayload? undo}) {
    _toastTimer?.cancel();
    _statusBanner = msg;
    _undoPayload = undo;
    notifyListeners();

    final currentMsg = msg;
    final currentUndo = undo;
    _toastTimer = Timer(const Duration(milliseconds: 3400), () {
      var changed = false;
      if (_statusBanner == currentMsg) {
        _statusBanner = '';
        changed = true;
      }
      if (_undoPayload == currentUndo) {
        _undoPayload = null;
        changed = true;
      }
      if (changed) notifyListeners();
    });
  }

  void handleUndoAction() {
    final payload = _undoPayload;
    if (payload == null) return;
    _historyItems = [payload.historyItem, ..._historyItems];
    _undoPayload = null;
    _statusBanner = 'Restored calculation';
    notifyListeners();
    unawaited(_storage.saveHistory(_historyItems));
  }

  Future<void> _updatePrefs(CalculatorPrefs next) async {
    _prefs = next;
    notifyListeners();
    await _storage.savePrefs(next);
  }

  void toggleSound() {
    final next = !_prefs.soundEnabled;
    unawaited(_updatePrefs(_prefs.copyWith(soundEnabled: next)));
    showToast(next ? 'Key sound on' : 'Key sound muted');
  }

  void toggleHaptics() {
    final next = !_prefs.hapticEnabled;
    unawaited(_updatePrefs(_prefs.copyWith(hapticEnabled: next)));
    showToast(next ? 'Haptics on' : 'Haptics off');
  }

  void toggleDarkTheme() {
    triggerKeyFeedback('tap');
    final next = !_prefs.isDarkTheme;
    unawaited(_updatePrefs(_prefs.copyWith(isDarkTheme: next)));
    showToast(next ? 'Dark theme enabled' : 'Light theme enabled');
  }

  void setAccentId(String id) {
    triggerKeyFeedback('tap');
    unawaited(_updatePrefs(_prefs.copyWith(accentId: id)));
  }

  void setKeyShape(KeyShape shape) {
    triggerKeyFeedback('tap');
    unawaited(_updatePrefs(_prefs.copyWith(keyShape: shape)));
  }

  void setKeyDensity(KeyDensity density) {
    triggerKeyFeedback('tap');
    unawaited(_updatePrefs(_prefs.copyWith(keyDensity: density)));
  }

  void setNumberGrouping(NumberGrouping grouping) {
    triggerKeyFeedback('tap');
    unawaited(_updatePrefs(_prefs.copyWith(numberGrouping: grouping)));
  }

  void setDecimalPrecision(String precision) {
    triggerKeyFeedback('tap');
    unawaited(_updatePrefs(_prefs.copyWith(decimalPrecision: precision)));
  }

  Future<void> resetCalculatorAfterError() async {
    await _storage.clearPrefs();
    _prefs = const CalculatorPrefs();
    _formula = '0';
    _cursorPos = null;
    _justEvaluated = false;
    notifyListeners();
  }

  void setCustomizeOpen(bool open) {
    triggerKeyFeedback('tap');
    _customizeOpen = open;
    notifyListeners();
  }

  void setHistoryOpen(bool open) {
    triggerKeyFeedback('tap');
    _historyOpen = open;
    notifyListeners();
  }

  void setHistorySearch(String query) {
    _historySearch = query;
    notifyListeners();
  }

  void clearHistorySearch() {
    triggerKeyFeedback('tap');
    _historySearch = '';
    notifyListeners();
  }

  void clearAllHistory() {
    triggerKeyFeedback('op');
    _historyItems = const [];
    notifyListeners();
    unawaited(_storage.saveHistory(_historyItems));
  }

  void togglePinHistoryItem(String id) {
    triggerKeyFeedback('tap');
    _historyItems = _historyItems
        .map((entry) => entry.id == id ? entry.copyWith(pinned: !entry.pinned) : entry)
        .toList();
    notifyListeners();
    unawaited(_storage.saveHistory(_historyItems));
  }

  void deleteHistoryItem(String id) {
    HistoryItem? target;
    for (final entry in _historyItems) {
      if (entry.id == id) {
        target = entry;
        break;
      }
    }
    _historyItems = _historyItems.where((entry) => entry.id != id).toList();
    notifyListeners();
    unawaited(_storage.saveHistory(_historyItems));
    if (target != null) {
      showToast('History entry removed', undo: UndoActionPayload.history(target));
    }
  }

  void insertHistoryResult(String val) {
    triggerKeyFeedback('tap');
    if (_mode == CalcMode.programmer) {
      final parsedInt = int.tryParse(val);
      if (parsedInt != null) {
        _progValue = parsedInt;
      }
    } else {
      _formula = val;
      _cursorPos = null;
      _justEvaluated = true;
    }
    _historyOpen = false;
    notifyListeners();
    showToast('Inserted $val');
  }

  Future<void> copyTextToClipboard(String text, String toastLabel) async {
    triggerKeyFeedback('primary');
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}
    showToast(toastLabel);
  }

  void setMode(CalcMode nextMode) {
    triggerKeyFeedback('tap');
    _mode = nextMode;
    if (nextMode != CalcMode.standard) {
      _splitPopoverOpen = false;
    }
    notifyListeners();
  }

  void toggleAngleUnit() {
    triggerKeyFeedback('tap');
    _angleUnit = _angleUnit == AngleUnit.deg ? AngleUnit.rad : AngleUnit.deg;
    notifyListeners();
  }

  void toggleGstMode() {
    triggerKeyFeedback('tap');
    _gstMode = _gstMode == GstMode.add ? GstMode.remove : GstMode.add;
    notifyListeners();
  }

  void toggleSplitPopover() {
    triggerKeyFeedback('tap');
    _splitPopoverOpen = !_splitPopoverOpen;
    notifyListeners();
  }

  void setProgBase(ProgBase base) {
    triggerKeyFeedback('tap');
    _progBase = base;
    notifyListeners();
  }

  void placeMobileCursor(int index) {
    triggerKeyFeedback('tap');
    final clamped = index.clamp(0, _formula.length);
    _cursorPos = clamped >= _formula.length ? null : clamped;
    _justEvaluated = false;
    notifyListeners();
  }

  NumberBounds getActiveNumberBounds(String str, int pos) {
    if (str.isEmpty || str == 'Error') {
      return const NumberBounds(start: 0, end: 0, token: '0');
    }
    final safePos = pos.clamp(0, str.length);
    var start = safePos;
    while (start > 0 && RegExp(r'[0-9.]').hasMatch(str[start - 1])) {
      start--;
    }
    if (start > 0 &&
        str[start - 1] == '-' &&
        (start - 1 == 0 || RegExp(r'[+\-×÷^(]').hasMatch(str[start - 2]))) {
      start--;
    }
    var end = safePos;
    while (end < str.length && RegExp(r'[0-9.]').hasMatch(str[end])) {
      end++;
    }
    return NumberBounds(
      start: start,
      end: end,
      token: str.substring(start, end),
    );
  }

  void _insertAtCursor(
    String snippet, {
    bool resetIfEvaluated = false,
    bool replaceError = true,
  }) {
    final base = ((replaceError && _formula == 'Error') ||
            (resetIfEvaluated && _justEvaluated && _cursorPos == null))
        ? ''
        : _formula;

    final pos = base.isEmpty
        ? 0
        : (_cursorPos == null || _cursorPos! < 0 || _cursorPos! > base.length)
            ? base.length
            : _cursorPos!;

    if (base == '0' && pos == 1 && RegExp(r'^[0-9(]$').hasMatch(snippet)) {
      _formula = snippet;
      _cursorPos = snippet.length >= _formula.length ? null : snippet.length;
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    final nextFormula = '${base.substring(0, pos)}$snippet${base.substring(pos)}';
    final nextPos = pos + snippet.length;
    _formula = nextFormula;
    _cursorPos = nextPos >= nextFormula.length ? null : nextPos;
    _justEvaluated = false;
    notifyListeners();
  }

  void _recordHistory(String exprStr, String resStr, {String tagBadge = ''}) {
    if (resStr.isEmpty || resStr == 'Error') return;
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minuteStr = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final nowTime = '$hour12:$minuteStr $period';

    final item = HistoryItem(
      id: 'h-${now.microsecondsSinceEpoch}-${_historyItems.length}',
      expression: exprStr,
      result: resStr,
      tag: tagBadge,
      pinned: false,
      timestamp: '$nowTime · Today',
    );

    final updated = [item, ..._historyItems];
    _historyItems = updated.length > 50 ? updated.sublist(0, 50) : updated;
    unawaited(_storage.saveHistory(_historyItems));
  }

  void handleDigitInput(String digit) {
    triggerKeyFeedback('tap');
    if (_mode == CalcMode.programmer) {
      final radix = switch (_progBase) {
        ProgBase.hex => 16,
        ProgBase.dec => 10,
        ProgBase.oct => 8,
        ProgBase.bin => 2,
      };
      final validChars = switch (_progBase) {
        ProgBase.hex => '0123456789ABCDEF',
        ProgBase.dec => '0123456789',
        ProgBase.oct => '01234567',
        ProgBase.bin => '01',
      };
      final normalized = digit.toUpperCase();
      final charsToProcess = normalized == '00' ? ['0', '0'] : [normalized];
      var nextVal = _progResetNext ? 0 : _progValue;

      for (final ch in charsToProcess) {
        if (!validChars.contains(ch)) {
          showToast('$ch is not valid in ${_progBase.name.toUpperCase()} mode');
          return;
        }
        final digitVal = int.parse(ch, radix: radix);
        nextVal = nextVal * radix + digitVal;
      }

      _progValue = nextVal;
      _progResetNext = false;
      notifyListeners();
      return;
    }

    if (_justEvaluated && _cursorPos == null) {
      if (digit == '.') {
        _formula = '0.';
        _cursorPos = null;
      } else if (digit == '00') {
        _formula = '0';
        _cursorPos = null;
      } else {
        _formula = digit;
        _cursorPos = null;
      }
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    if (digit == '.') {
      final bounds = getActiveNumberBounds(_formula, effectiveCursorPos);
      if (bounds.token.contains('.')) return;
      if (bounds.token.isEmpty || bounds.token == '-') {
        _insertAtCursor('0.', replaceError: true);
        return;
      }
    }

    if (digit == '00') {
      final bounds = getActiveNumberBounds(_formula, effectiveCursorPos);
      if (bounds.token == '0' || bounds.token.isEmpty) return;
    }

    _insertAtCursor(digit, replaceError: true);
  }

  void handleOperator(String op) {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) {
      final currentInt = _progValue;
      if (_progPendingOp != null && _progOperandA != null && !_progResetNext) {
        var res = currentInt;
        switch (_progPendingOp) {
          case '+':
            res = _progOperandA! + currentInt;
          case '-':
            res = _progOperandA! - currentInt;
          case '&':
            res = _progOperandA! & currentInt;
          case '|':
            res = _progOperandA! | currentInt;
          case '^':
            res = _progOperandA! ^ currentInt;
          case '<<':
            res = _progOperandA! << (currentInt & 31);
          case '>>':
            res = _progOperandA! >> (currentInt & 31);
        }
        _progValue = res;
        _progOperandA = res;
      } else {
        _progOperandA = currentInt;
      }
      _progPendingOp = op;
      _progResetNext = true;
      notifyListeners();
      return;
    }

    if (_justEvaluated && _cursorPos == null) {
      final prefix = _formula == 'Error' ? '0' : _formula;
      _formula = '$prefix$op';
      _cursorPos = null;
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    final base = _formula == 'Error' ? '0' : _formula;
    final pos = effectiveCursorPos;
    if (pos > 0 && RegExp(r'[+\-×÷^]').hasMatch(base[pos - 1])) {
      final nextFormula = '${base.substring(0, pos - 1)}$op${base.substring(pos)}';
      _formula = nextFormula;
      _cursorPos = pos >= nextFormula.length ? null : pos;
      notifyListeners();
      return;
    }

    _insertAtCursor(op, replaceError: true);
  }

  void handleParenthesis(String paren) {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) return;
    if (_justEvaluated && _cursorPos == null) {
      if (paren == '(') {
        _formula = '(';
        _cursorPos = null;
        _justEvaluated = false;
        notifyListeners();
      }
      return;
    }

    if (paren == ')') {
      final prefix = _formula.substring(0, effectiveCursorPos);
      final openCount = '('.allMatches(prefix).length;
      final closeCount = ')'.allMatches(prefix).length;
      if (openCount <= closeCount) return;
    }

    _insertAtCursor(paren, replaceError: true);
  }

  void handleSignToggle() {
    triggerKeyFeedback('tap');
    if (_mode == CalcMode.programmer) {
      _progValue = -_progValue;
      notifyListeners();
      return;
    }
    if (_formula.isEmpty || _formula == '0' || _formula == 'Error') return;
    final bounds = getActiveNumberBounds(_formula, effectiveCursorPos);
    if (bounds.token.isEmpty || bounds.token == '0') return;
    final toggled = bounds.token.startsWith('-')
        ? bounds.token.substring(1)
        : '-${bounds.token}';
    final nextFormula =
        '${_formula.substring(0, bounds.start)}$toggled${_formula.substring(bounds.end)}';
    final delta = toggled.length - bounds.token.length;
    final nextPos = effectiveCursorPos + delta;
    _formula = nextFormula;
    _cursorPos = (_cursorPos == null || nextPos >= nextFormula.length)
        ? null
        : math.max(0, nextPos);
    _justEvaluated = false;
    notifyListeners();
  }

  void handleReciprocal() {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) return;
    final x = activeNumericAmount;
    if (!x.isFinite || x == 0.0) {
      _formula = 'Error';
      _cursorPos = null;
      _justEvaluated = true;
      notifyListeners();
      return;
    }
    final res = NumberFormatter.formatNumberRaw(1.0 / x, _prefs.decimalPrecision);
    _recordHistory('1 / ($x)', res);
    _formula = res;
    _cursorPos = null;
    _lastAnswer = res;
    _justEvaluated = true;
    notifyListeners();
  }

  void handleProgrammerNot() {
    triggerKeyFeedback('op');
    final inverted = ~_progValue;
    _recordHistory('NOT($_progValue)', '$inverted', tagBadge: 'BITWISE');
    _progValue = inverted;
    _progResetNext = true;
    notifyListeners();
  }

  void handleEquals() {
    triggerKeyFeedback('primary');
    if (_mode == CalcMode.programmer) {
      if (_progPendingOp != null && _progOperandA != null) {
        final currentInt = _progValue;
        var res = currentInt;
        switch (_progPendingOp) {
          case '+':
            res = _progOperandA! + currentInt;
          case '-':
            res = _progOperandA! - currentInt;
          case '&':
            res = _progOperandA! & currentInt;
          case '|':
            res = _progOperandA! | currentInt;
          case '^':
            res = _progOperandA! ^ currentInt;
          case '<<':
            res = _progOperandA! << (currentInt & 31);
          case '>>':
            res = _progOperandA! >> (currentInt & 31);
        }
        _recordHistory(
          '$_progOperandA $_progPendingOp $currentInt',
          '$res',
          tagBadge: _progBase.name.toUpperCase(),
        );
        _progValue = res;
        _progPendingOp = null;
        _progOperandA = null;
        _progResetNext = true;
        notifyListeners();
      }
      return;
    }

    final fullExpr = _formula.isEmpty ? '0' : _formula;
    final result = ExpressionEvaluator.evaluateStandardExpression(
      fullExpr,
      precision: _prefs.decimalPrecision,
    );
    if (result != 'Error') {
      _recordHistory(fullExpr.trim(), result);
      _formula = result;
      _cursorPos = null;
      _lastAnswer = result;
      _justEvaluated = true;
    } else {
      _formula = 'Error';
      _cursorPos = null;
      _justEvaluated = true;
    }
    notifyListeners();
  }

  void handleClearAll() {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) {
      _progValue = 0;
      _progOperandA = null;
      _progPendingOp = null;
      _progResetNext = false;
      notifyListeners();
      return;
    }
    _formula = '0';
    _cursorPos = null;
    _justEvaluated = false;
    notifyListeners();
  }

  void handleBackspace() {
    triggerKeyFeedback('tap');
    if (_mode == CalcMode.programmer) {
      final radix = switch (_progBase) {
        ProgBase.hex => 16,
        ProgBase.dec => 10,
        ProgBase.oct => 8,
        ProgBase.bin => 2,
      };
      final str = _progValue.toRadixString(radix);
      if (str.length <= 1 || (str.startsWith('-') && str.length == 2)) {
        _progValue = 0;
      } else {
        _progValue = int.tryParse(str.substring(0, str.length - 1), radix: radix) ?? 0;
      }
      notifyListeners();
      return;
    }

    if (_formula == 'Error') {
      _formula = '0';
      _cursorPos = null;
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    final pos = effectiveCursorPos;
    if (pos <= 0) return;

    final nextRaw = '${_formula.substring(0, pos - 1)}${_formula.substring(pos)}';
    final cleaned = (nextRaw.isEmpty || nextRaw == '-') ? '0' : nextRaw;
    final nextPos = (nextRaw.isEmpty || nextRaw == '-') ? null : pos - 1;

    _formula = cleaned;
    _cursorPos = (nextPos == null || nextPos >= cleaned.length) ? null : nextPos;
    _justEvaluated = false;
    notifyListeners();
  }

  void handlePercent() {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) return;
    if (_formula.isEmpty || _formula == 'Error') return;
    final pos = effectiveCursorPos;
    if (pos > 0 && RegExp(r'[0-9)]').hasMatch(_formula[pos - 1])) {
      _insertAtCursor('%', replaceError: true);
    }
  }

  void handleApplyGst(int rate) {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) return;
    final base = activeNumericAmount;
    if (!base.isFinite || base == 0.0) {
      showToast('Enter an amount first for GST');
      return;
    }

    final resultNum = _gstMode == GstMode.add
        ? base + (base * rate) / 100.0
        : base / (1.0 + rate / 100.0);
    final exprLabel = _gstMode == GstMode.add
        ? '₹$base + $rate% GST'
        : '₹$base − $rate% GST (Excl.)';

    final precision = _prefs.decimalPrecision == 'auto' ? '2' : _prefs.decimalPrecision;
    final formatted = NumberFormatter.formatNumberRaw(resultNum, precision);
    _recordHistory(exprLabel, formatted, tagBadge: 'GST $rate%');
    _formula = formatted;
    _cursorPos = null;
    _lastAnswer = formatted;
    _justEvaluated = true;
    notifyListeners();
    showToast('${_gstMode == GstMode.add ? 'Added' : 'Removed'} $rate% GST');
  }

  void handleQuickSplit(int ways) {
    triggerKeyFeedback('op');
    if (_mode == CalcMode.programmer) return;
    final total = activeNumericAmount;
    if (!total.isFinite || total == 0.0) {
      showToast('Enter an amount to split');
      return;
    }
    final each = total / ways;
    final precision = _prefs.decimalPrecision == 'auto' ? '2' : _prefs.decimalPrecision;
    final formatted = NumberFormatter.formatNumberRaw(each, precision);
    _recordHistory('₹$total ÷ $ways people', formatted, tagBadge: 'Split ÷$ways');
    _formula = formatted;
    _cursorPos = null;
    _lastAnswer = formatted;
    _justEvaluated = true;
    _splitPopoverOpen = false;
    notifyListeners();
    showToast('Split ÷$ways: ₹$formatted each');
  }

  void handleMemoryAction(String action) {
    triggerKeyFeedback('op');
    final currentNum =
        _mode == CalcMode.programmer ? _progValue.toDouble() : activeNumericAmount;
    switch (action) {
      case 'MC':
        _memoryValue = 0.0;
        _hasMemory = false;
        notifyListeners();
        showToast('Memory cleared');
      case 'MR':
        if (!_hasMemory) {
          showToast('Memory is empty');
          return;
        }
        if (_mode == CalcMode.programmer) {
          _progValue = _memoryValue.truncate();
          notifyListeners();
        } else {
          _insertAtCursor(
            NumberFormatter.formatNumberRaw(_memoryValue, _prefs.decimalPrecision),
            resetIfEvaluated: true,
          );
        }
        showToast('Recalled M = $_memoryValue');
      case 'M+':
        final next = _memoryValue + currentNum;
        _memoryValue = next;
        _hasMemory = true;
        notifyListeners();
        showToast('M = ${NumberFormatter.formatNumberRaw(next, _prefs.decimalPrecision)}');
      case 'M-':
        final next = _memoryValue - currentNum;
        _memoryValue = next;
        _hasMemory = true;
        notifyListeners();
        showToast('M = ${NumberFormatter.formatNumberRaw(next, _prefs.decimalPrecision)}');
      case 'ANS':
        if (_mode == CalcMode.programmer) {
          _progValue = int.tryParse(_lastAnswer) ?? 0;
          notifyListeners();
        } else {
          _insertAtCursor(_lastAnswer, resetIfEvaluated: true);
        }
    }
  }

  void handleScientificOp(String fnName) {
    triggerKeyFeedback('op');
    double toRad(double deg) => (deg * math.pi) / 180.0;

    if (fnName == 'pi') {
      _insertAtCursor(
        NumberFormatter.formatNumberRaw(math.pi, _prefs.decimalPrecision),
        resetIfEvaluated: true,
      );
      return;
    }
    if (fnName == 'e') {
      _insertAtCursor(
        NumberFormatter.formatNumberRaw(math.e, _prefs.decimalPrecision),
        resetIfEvaluated: true,
      );
      return;
    }

    final bounds = getActiveNumberBounds(_formula, effectiveCursorPos);
    final parsedToken = double.tryParse(bounds.token);
    final x = (parsedToken != null && parsedToken.isFinite) ? parsedToken : activeNumericAmount;
    if (!x.isFinite) return;

    double out = x;
    var label = '$fnName($x)';
    final angleArg = _angleUnit == AngleUnit.deg ? toRad(x) : x;

    switch (fnName) {
      case 'sin':
        out = math.sin(angleArg);
      case 'cos':
        out = math.cos(angleArg);
      case 'tan':
        out = math.tan(angleArg);
      case 'log':
        out = x > 0 ? math.log(x) / math.ln10 : double.nan;
      case 'ln':
        out = x > 0 ? math.log(x) : double.nan;
      case 'sqrt':
        out = x >= 0 ? math.sqrt(x) : double.nan;
        label = '√($x)';
      case 'sq':
        out = x * x;
        label = '($x)²';
      case 'fact':
        out = ExpressionEvaluator.computeFactorial(x);
        label = '$x!';
    }

    if (!out.isFinite) {
      _formula = 'Error';
      _cursorPos = null;
      _justEvaluated = true;
      notifyListeners();
      return;
    }

    final formatted = NumberFormatter.formatNumberRaw(out, _prefs.decimalPrecision);
    _recordHistory(label, formatted);
    _formula = formatted;
    _cursorPos = null;
    _lastAnswer = formatted;
    _justEvaluated = true;
    notifyListeners();
  }

  String formatInBase(int numVal, ProgBase base) {
    final sign = numVal < 0 ? '-' : '';
    final absVal = numVal.abs();
    return switch (base) {
      ProgBase.hex => '$sign${absVal.toRadixString(16).toUpperCase()}',
      ProgBase.oct => '$sign${absVal.toRadixString(8)}',
      ProgBase.bin => '$sign${absVal.toRadixString(2)}',
      ProgBase.dec => '$numVal',
    };
  }

  void openBudgetWithAmount(double amountValue, {String presetDesc = ''}) {
    triggerKeyFeedback('primary');
    final safeNum = amountValue.isFinite ? amountValue.abs() : 0.0;
    _txAmount = safeNum > 0 ? safeNum.toStringAsFixed(2) : '0.00';
    _txType = TransactionType.expense;
    if (!_prefs.customCategories.contains(_txCategory)) {
      _txCategory = _prefs.customCategories.isNotEmpty
          ? _prefs.customCategories.first
          : 'General';
    }
    if (!_prefs.customAccounts.contains(_txAccount)) {
      _txAccount = _prefs.customAccounts.isNotEmpty
          ? _prefs.customAccounts.first
          : 'UPI';
    }
    _txDescription = presetDesc;
    _txTag = '';
    _openSelectField = null;
    _addingInlineType = null;
    _inlineNewLabel = '';
    _budgetModalOpen = true;
    unawaited(syncArthaFlowAccounts());
    notifyListeners();
  }

  void closeBudgetModal() {
    _openSelectField = null;
    _addingInlineType = null;
    _budgetModalOpen = false;
    notifyListeners();
  }

  void setTxType(TransactionType type) {
    _txType = type;
    notifyListeners();
  }

  void setTxAmount(String val) {
    _txAmount = val;
    notifyListeners();
  }

  void stepBudgetAmount(double delta) {
    triggerKeyFeedback('tap');
    final current = double.tryParse(_txAmount) ?? 0.0;
    final next = math.max(0.0, current + delta);
    _txAmount = next.toStringAsFixed(2);
    notifyListeners();
  }

  void setTxDescription(String val) {
    _txDescription = val;
    notifyListeners();
  }

  void setTxTag(String val) {
    _txTag = val;
    notifyListeners();
  }

  void setTxDate(String val) {
    _txDate = val;
    notifyListeners();
  }

  void setTxRepeat(String val) {
    _txRepeat = val;
    _openSelectField = null;
    notifyListeners();
  }

  void setTxCategory(String val) {
    _txCategory = val;
    _openSelectField = null;
    notifyListeners();
  }

  void setTxAccount(String val) {
    _txAccount = val;
    _openSelectField = null;
    notifyListeners();
  }

  void toggleSelectField(String field) {
    _addingInlineType = null;
    _openSelectField = _openSelectField == field ? null : field;
    notifyListeners();
  }

  void startInlineAdd(String type) {
    _openSelectField = null;
    _addingInlineType = type;
    _inlineNewLabel = '';
    notifyListeners();
  }

  void setInlineNewLabel(String val) {
    _inlineNewLabel = val;
    notifyListeners();
  }

  void cancelInlineAdd() {
    _addingInlineType = null;
    _inlineNewLabel = '';
    notifyListeners();
  }

  void saveInlineCustomItem() {
    final cleaned = _inlineNewLabel.trim();
    if (cleaned.isEmpty) {
      _addingInlineType = null;
      notifyListeners();
      return;
    }
    if (_addingInlineType == 'category') {
      final nextCats = _prefs.customCategories.contains(cleaned)
          ? _prefs.customCategories
          : [..._prefs.customCategories, cleaned];
      _txCategory = cleaned;
      unawaited(_updatePrefs(_prefs.copyWith(customCategories: nextCats)));
      showToast('Added category "$cleaned"');
    } else if (_addingInlineType == 'account') {
      final nextAccs = _prefs.customAccounts.contains(cleaned)
          ? _prefs.customAccounts
          : [..._prefs.customAccounts, cleaned];
      _txAccount = cleaned;
      unawaited(_updatePrefs(_prefs.copyWith(customAccounts: nextAccs)));
      showToast('Added account "$cleaned"');
    }
    _inlineNewLabel = '';
    _addingInlineType = null;
    _openSelectField = null;
    notifyListeners();
  }

  void handleAddTransaction() {
    triggerKeyFeedback('primary');
    _openSelectField = null;
    final numericVal = double.tryParse(_txAmount);
    if (numericVal == null || !numericVal.isFinite || numericVal <= 0.0) {
      showToast('Enter an amount greater than 0');
      return;
    }

    final label = _txDescription.trim().isNotEmpty ? _txDescription.trim() : _txCategory;
    final roundedAmt = (numericVal * 100.0).round() / 100.0;
    final newEntry = BudgetTransaction(
      id: 'tx-${DateTime.now().microsecondsSinceEpoch}-${_budgetTransactions.length}',
      type: _txType,
      amount: roundedAmt,
      description: label,
      category: _txCategory,
      account: _txAccount,
      date: _txDate,
      repeat: _txRepeat,
      tag: _txTag.trim(),
      balanceAfter: 0.0,
    );

    final nextTransactions =
        BalanceCalculator.recomputeRunningBalances([newEntry, ..._budgetTransactions]);
    final nextBalance = BalanceCalculator.availableBalance(nextTransactions);
    unawaited(_saveToArthaFlow(
      amount: newEntry.amount,
      isIncome: _txType == TransactionType.income,
      category: _txCategory,
      note: _txCategory,
    ));
    _budgetTransactions = nextTransactions;
    _budgetModalOpen = false;
    notifyListeners();
    unawaited(_storage.saveBudget(_budgetTransactions));

    showToast(
      'Logged ${_txType == TransactionType.expense ? 'Expense' : 'Income'} ₹${numericVal.toStringAsFixed(2)} · Bal: ${NumberFormatter.formatSignedCurrency(nextBalance, _prefs.numberGrouping)}',
    );
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}

class TopHeaderBar extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const TopHeaderBar({
    super.key,
    required this.controller,
    required this.palette,
  });

  Widget _iconCircleButton({
    required BuildContext context,
    required Widget icon,
    required VoidCallback onPressed,
    required String tooltip,
    required String semanticLabel,
  }) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: Material(
          color: palette.pillBg,
          shape: CircleBorder(
            side: BorderSide(color: palette.pillBorder, width: 1),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 30,
              height: 30,
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _iconCircleButton(
          context: context,
          tooltip: 'Back',
          semanticLabel: 'Back',
          onPressed: () {
            controller.triggerKeyFeedback('tap');
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              controller.showToast('Returning to Hub');
            }
          },
          icon: Icon(LucideIcons.arrowLeft, size: 15, color: palette.accentText),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: palette.swatch,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Calculator',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconCircleButton(
              context: context,
              tooltip: controller.soundEnabled ? 'Mute key sound' : 'Enable key sound',
              semanticLabel: 'Toggle Sound Feedback',
              onPressed: controller.toggleSound,
              icon: Icon(
                controller.soundEnabled ? LucideIcons.volume2 : LucideIcons.volumeX,
                size: 14,
                color: controller.soundEnabled ? palette.accentText : palette.textMuted,
              ),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: 'Customize Theme, Keypad & Feedback',
              semanticLabel: 'Customize Calculator',
              onPressed: () => controller.setCustomizeOpen(true),
              icon: Icon(LucideIcons.slidersHorizontal, size: 14, color: palette.accentText),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: controller.isDarkTheme ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              semanticLabel: 'Toggle Light or Dark Theme',
              onPressed: controller.toggleDarkTheme,
              icon: Icon(
                controller.isDarkTheme ? LucideIcons.sun : LucideIcons.moon,
                size: 14,
                color: palette.accentText,
              ),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: 'Close Calculator',
              semanticLabel: 'Close Calculator',
              onPressed: () {
                controller.triggerKeyFeedback('tap');
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  controller.showToast('Closed Calculator tool');
                }
              },
              icon: Icon(LucideIcons.x, size: 14, color: palette.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class DisplaySection extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const DisplaySection({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<DisplaySection> createState() => _DisplaySectionState();
}

class _DisplaySectionState extends State<DisplaySection> {
  Timer? _blinkTimer;
  bool _caretVisible = true;
  double _dragAccumX = 0.0;

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 525), (_) {
      if (mounted) {
        setState(() {
          _caretVisible = !_caretVisible;
        });
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final isNegBal = c.availableBalance < -0.004;
    final isProg = c.mode == CalcMode.programmer;

    return GestureDetector(
      onHorizontalDragStart: (_) {
        _dragAccumX = 0.0;
      },
      onHorizontalDragUpdate: (details) {
        _dragAccumX += details.delta.dx;
      },
      onHorizontalDragEnd: (_) {
        if (_dragAccumX < -36.0) {
          c.handleBackspace();
          c.showToast('Backspace');
        }
        _dragAccumX = 0.0;
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 4,
          right: 4,
          top: c.isCompactMode ? 6 : 12,
          bottom: c.isCompactMode ? 4 : 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isNegBal ? p.expenseSoftBg : p.pillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isNegBal ? p.expenseSoftBorder : p.pillBorder,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Bal: ${NumberFormatter.formatSignedCurrency(c.availableBalance, c.numberGrouping)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: isNegBal ? p.expenseAmountText : p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (c.hasMemory && c.mode != CalcMode.scientific) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: () => c.handleMemoryAction('MR'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.accentSoftBg,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: p.accentSoftBorder, width: 1),
                            ),
                            child: Text(
                              'M = ${NumberFormatter.formatGroupedNumber(NumberFormatter.formatNumberRaw(c.memoryValue, c.decimalPrecision), c.numberGrouping)}',
                              style: TextStyle(
                                fontSize: 10,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                                color: p.accentSoftFg,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (c.livePreview.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      final cleaned = c.livePreview.replaceFirst(RegExp(r'^=\s*'), '');
                      c.copyTextToClipboard(cleaned, 'Copied $cleaned');
                    },
                    child: Text(
                      c.livePreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: p.accentText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            if (isProg)
              GestureDetector(
                onTap: () => c.copyTextToClipboard(
                  c.mainDisplayValue,
                  'Copied ${c.mainDisplayValue}',
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    c.mainDisplayValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: c.mainDisplayValue.length > 10 ? 25.6 : 36.0,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.6,
                      height: 1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: p.textPrimary,
                    ),
                  ),
                ),
              )
            else
              GestureDetector(
                onLongPress: () => c.copyTextToClipboard(c.formula, 'Copied ${c.formula}'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: p.accentText.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: _buildCursorFormulaRow(c, p),
                      ),
                    ),
                  ],
                ),
              ),
            if (isProg) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.pillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.pillBorder, width: 1),
                ),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 4.4,
                  children: ProgBase.values.map((b) {
                    final selected = c.progBase == b;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => c.setProgBase(b),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: selected ? p.accentSoftBg : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: selected
                              ? Border.all(color: p.accentSoftBorder, width: 1)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              b.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontFamily: 'monospace',
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                color: selected ? p.accentSoftFg : p.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                c.formatInBase(c.progValue, b),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCursorFormulaRow(CalculatorController c, AccentPaletteSpec p) {
    final len = c.formula.length;
    final fontSize = c.isCompactMode
        ? (len > 12 ? 23.2 : 33.6)
        : (len > 13 ? 30.4 : 45.6);

    final children = <Widget>[];
    final effectivePos = c.effectiveCursorPos;

    children.add(
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => c.placeMobileCursor(0),
        child: const SizedBox(width: 8, height: 32),
      ),
    );

    if (effectivePos == 0) {
      children.add(_buildCaret(fontSize, p.swatch));
    }

    for (var i = 0; i < len; i++) {
      final ch = c.formula[i];
      final isOpChar = RegExp(r'[+\-×÷^()%]').hasMatch(ch);
      children.add(
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapDown: (details) {
            const width = 18.0;
            if (details.localPosition.dx < width * 0.5) {
              c.placeMobileCursor(i);
            } else {
              c.placeMobileCursor(i + 1);
            }
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isOpChar ? 1.0 : 0.0),
            child: Text(
              ch,
              style: TextStyle(
                fontSize: fontSize,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                letterSpacing: -0.6,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isOpChar ? p.accentText : p.textPrimary,
              ),
            ),
          ),
        ),
      );

      if (effectivePos == i + 1) {
        children.add(_buildCaret(fontSize, p.swatch));
      }
    }

    children.add(
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => c.placeMobileCursor(len),
        child: const SizedBox(width: 8, height: 32),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  Widget _buildCaret(double fontSize, Color color) {
    return Container(
      width: 2.5,
      height: fontSize * 0.95,
      margin: const EdgeInsets.symmetric(horizontal: 1.0),
      decoration: BoxDecoration(
        color: _caretVisible ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class ModeSelectorBar extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ModeSelectorBar({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final modes = [
      (CalcMode.standard, 'Standard', LucideIcons.calculator),
      (CalcMode.scientific, 'Scientific', LucideIcons.zap),
      (CalcMode.programmer, 'Programmer', LucideIcons.cpu),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.pillBorder, width: 1),
      ),
      child: Row(
        children: modes.map((entry) {
          final calcMode = entry.$1;
          final label = entry.$2;
          final iconData = entry.$3;
          final active = controller.mode == calcMode;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: active ? palette.primaryBtnBg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                elevation: active ? 1 : 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => controller.setMode(calcMode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          iconData,
                          size: 13,
                          color: active ? palette.primaryBtnFg : palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active ? palette.primaryBtnFg : palette.textSecondary,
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
        }).toList(),
      ),
    );
  }
}

class StandardToolsSection extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const StandardToolsSection({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final isAddGst = c.gstMode == GstMode.add;

    final memButtons = [
      ('MC', 'MC', !c.hasMemory),
      ('MR', 'MR', !c.hasMemory),
      ('M+', 'M+', false),
      ('M-', 'M−', false),
      ('ANS', 'Ans', false),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: c.toggleGstMode,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.opBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.opBorder, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.percent, size: 10, color: p.opText),
                    const SizedBox(width: 3),
                    Text(
                      isAddGst ? '+GST' : '−GST',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: p.opText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...kGstRates.map((rate) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => c.handleApplyGst(rate),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          isAddGst ? '+$rate%' : '−$rate%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w500,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(width: 4),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: c.toggleSplitPopover,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.splitPopoverOpen ? p.primaryBtnBg : p.opBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: c.splitPopoverOpen ? Colors.transparent : p.opBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.split,
                      size: 10,
                      color: c.splitPopoverOpen ? p.primaryBtnFg : p.opText,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Split',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: c.splitPopoverOpen ? p.primaryBtnFg : p.opText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (c.splitPopoverOpen) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: p.menuBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.pillBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Split ÷',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: p.textSecondary,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: kSplitWays.map((ways) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => c.handleQuickSplit(ways),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.pillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.pillBorder, width: 1),
                          ),
                          child: Text(
                            '$ways',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        Row(
          children: List.generate(memButtons.length, (idx) {
            final item = memButtons[idx];
            final action = item.$1;
            final label = item.$2;
            final disabled = item.$3;
            final isAns = action == 'ANS';

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: idx == 0 ? 0 : 4),
                child: Opacity(
                  opacity: disabled ? 0.4 : 1.0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: disabled ? null : () => c.handleMemoryAction(action),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: isAns ? p.opText : p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class ScientificKeypad extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ScientificKeypad({
    super.key,
    required this.controller,
    required this.palette,
  });

  Widget _sciKey({
    required String label,
    required VoidCallback onTap,
    required Color bg,
    required Color border,
    required Color fg,
    bool bold = false,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border, width: 1),
              ),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                    color: fg,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _sciKey(
                label: c.angleUnit == AngleUnit.deg ? 'DEG' : 'RAD',
                onTap: c.toggleAngleUnit,
                bg: p.opBg,
                border: p.opBorder,
                fg: p.opText,
                bold: true,
              ),
              _sciKey(
                label: 'sin',
                onTap: () => c.handleScientificOp('sin'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'cos',
                onTap: () => c.handleScientificOp('cos'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'tan',
                onTap: () => c.handleScientificOp('tan'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: '√x',
                onTap: () => c.handleScientificOp('sqrt'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _sciKey(
                label: 'log',
                onTap: () => c.handleScientificOp('log'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'ln',
                onTap: () => c.handleScientificOp('ln'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'x²',
                onTap: () => c.handleScientificOp('sq'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'xʸ',
                onTap: () => c.handleOperator('^'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: '1/x',
                onTap: c.handleReciprocal,
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _sciKey(
                label: '(',
                onTap: () => c.handleParenthesis('('),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: ')',
                onTap: () => c.handleParenthesis(')'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'n!',
                onTap: () => c.handleScientificOp('fact'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'π',
                onTap: () => c.handleScientificOp('pi'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'e',
                onTap: () => c.handleScientificOp('e'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProgrammerKeypad extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ProgrammerKeypad({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final bitwiseOps = [
      ('&', 'AND'),
      ('|', 'OR'),
      ('^', 'XOR'),
      ('<<', 'LSH'),
      ('>>', 'RSH'),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ...bitwiseOps.map((bOp) {
                final op = bOp.$1;
                final label = bOp.$2;
                final isPending = c.progPendingOp == op;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => c.handleOperator(op),
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: isPending ? p.primaryBtnBg : p.pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPending ? Colors.transparent : p.pillBorder,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: isPending ? p.primaryBtnFg : p.opText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: c.handleProgrammerNot,
                    child: Container(
                      height: 28,
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          'NOT',
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: p.opText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (c.progBase == ProgBase.hex) ...[
            const SizedBox(height: 4),
            Row(
              children: ['A', 'B', 'C', 'D', 'E', 'F'].map((hexChar) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => c.handleDigitInput(hexChar),
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.opBorder, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            hexChar,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.opText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class MainKeypadGrid extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const MainKeypadGrid({
    super.key,
    required this.controller,
    required this.palette,
  });

  BorderRadius _shapeRadius() {
    switch (controller.keyShape) {
      case KeyShape.pill:
        return BorderRadius.circular(999);
      case KeyShape.sharp:
        return BorderRadius.circular(8);
      case KeyShape.squircle:
        return BorderRadius.circular(16);
    }
  }

  double _keyHeight() {
    if (controller.isCompactMode) {
      return controller.keyDensity == KeyDensity.compact ? 36.0 : 40.0;
    }
    return controller.keyDensity == KeyDensity.compact ? 44.0 : 56.0;
  }

  Widget _buildKey({
    required String? label,
    Widget? childWidget,
    required Color bg,
    required Color border,
    required Color fg,
    required double fontSize,
    required FontWeight fontWeight,
    required String tooltip,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    bool isPrimary = false,
  }) {
    final radius = _shapeRadius();
    final height = _keyHeight();

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        borderRadius: radius,
        elevation: isPrimary ? 1 : 0,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: border, width: 1),
            ),
            child: Center(
              child: childWidget ??
                  Text(
                    label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontFamily: 'monospace',
                      fontWeight: fontWeight,
                      color: fg,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowOf(List<Widget> cells, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
      child: Row(
        children: List.generate(cells.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: cells[i],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;

    Widget digitBtn(String d) => _buildKey(
          label: d,
          bg: p.digitBg,
          border: p.pillBorder,
          fg: p.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          tooltip: 'Digit $d',
          onTap: () => c.handleDigitInput(d),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _rowOf([
          _buildKey(
            label: 'AC',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            tooltip: 'Tap to clear, long-press to copy',
            onTap: c.handleClearAll,
            onLongPress: () => c.copyTextToClipboard(
              c.formula,
              'Copied ${c.mainDisplayValue}',
            ),
          ),
          _buildKey(
            label: '%',
            bg: p.pillBg,
            border: p.pillBorder,
            fg: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            tooltip: 'Tap for %, long-press for ±',
            onTap: c.handlePercent,
            onLongPress: c.handleSignToggle,
          ),
          _buildKey(
            label: null,
            childWidget: Icon(LucideIcons.delete, size: 16, color: p.textPrimary),
            bg: p.pillBg,
            border: p.pillBorder,
            fg: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            tooltip: 'Backspace',
            onTap: c.handleBackspace,
          ),
          _buildKey(
            label: '÷',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Divide',
            onTap: () => c.handleOperator('÷'),
          ),
        ]),
        _rowOf([
          digitBtn('7'),
          digitBtn('8'),
          digitBtn('9'),
          _buildKey(
            label: '×',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Multiply',
            onTap: () => c.handleOperator('×'),
          ),
        ]),
        _rowOf([
          digitBtn('4'),
          digitBtn('5'),
          digitBtn('6'),
          _buildKey(
            label: '−',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Subtract',
            onTap: () => c.handleOperator('-'),
          ),
        ]),
        _rowOf([
          digitBtn('1'),
          digitBtn('2'),
          digitBtn('3'),
          _buildKey(
            label: '+',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Add',
            onTap: () => c.handleOperator('+'),
          ),
        ]),
        _rowOf(
          [
            _buildKey(
              label: '±',
              bg: p.digitBg,
              border: p.pillBorder,
              fg: p.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              tooltip: 'Toggle positive / negative sign',
              onTap: c.handleSignToggle,
            ),
            digitBtn('0'),
            _buildKey(
              label: '.',
              bg: p.digitBg,
              border: p.pillBorder,
              fg: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              tooltip: 'Decimal point',
              onTap: () => c.handleDigitInput('.'),
            ),
            _buildKey(
              label: '=',
              bg: p.primaryBtnBg,
              border: Colors.transparent,
              fg: p.primaryBtnFg,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              tooltip: 'Tap for result, long-press to copy',
              onTap: c.handleEquals,
              onLongPress: () => c.copyTextToClipboard(
                c.formula,
                'Copied ${c.mainDisplayValue}',
              ),
              isPrimary: true,
            ),
          ],
          isLast: true,
        ),
      ],
    );
  }
}

class CustomizeSheet extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const CustomizeSheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final swatches = ThemePalettes.swatches();

    return Container(
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.pillBorder, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.palette, size: 16, color: p.accentText),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customize',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              'Themes, keypad layout, formatting & feedback',
                              style: TextStyle(
                                fontSize: 11,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        c.setCustomizeOpen(false);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'COLOR PALETTE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(swatches.length, (i) {
                  final pal = swatches[i];
                  final selected = c.accentId == pal.id;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => c.setAccentId(pal.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            color: selected ? p.menuItemActiveBg : p.pillBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected ? p.menuItemActiveBorder : p.pillBorder,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: pal.swatch,
                                  shape: BoxShape.circle,
                                ),
                                child: selected
                                    ? const Icon(LucideIcons.check, size: 12, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                pal.label.split(' ').first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? p.menuItemActiveFg : p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _togglePill(
                      label: 'Click Audio',
                      enabled: c.soundEnabled,
                      onTap: c.toggleSound,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _togglePill(
                      label: 'Haptics',
                      enabled: c.hapticEnabled,
                      onTap: c.toggleHaptics,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KEYCAP SHAPE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (KeyShape.squircle, 'Soft'),
                          (KeyShape.pill, 'Pill'),
                          (KeyShape.sharp, 'Sharp'),
                        ], c.keyShape, c.setKeyShape),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KEYPAD DENSITY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (KeyDensity.compact, 'Compact'),
                          (KeyDensity.spacious, 'Spacious'),
                        ], c.keyDensity, c.setKeyDensity),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NUMBER FORMAT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (NumberGrouping.indian, '1,23,456'),
                          (NumberGrouping.international, '123,456'),
                        ], c.numberGrouping, c.setNumberGrouping, mono: true),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DECIMALS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox(
                          kDecimalOptions.map((d) => (d, d)).toList(),
                          c.decimalPrecision,
                          c.setDecimalPrecision,
                          mono: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Material(
                color: p.primaryBtnBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    c.setCustomizeOpen(false);
                    Navigator.of(context).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: p.primaryBtnFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _togglePill({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.pillBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.pillBorder, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: palette.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: enabled ? palette.primaryBtnBg : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                enabled ? 'On' : 'Off',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: enabled ? palette.primaryBtnFg : palette.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentedBox<T>(
    List<(T, String)> options,
    T currentValue,
    void Function(T) onSelect, {
    bool mono = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.pillBorder, width: 1),
      ),
      child: Row(
        children: options.map((opt) {
          final val = opt.$1;
          final title = opt.$2;
          final active = currentValue == val;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(val),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                decoration: BoxDecoration(
                  color: active ? palette.primaryBtnBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: mono ? 'monospace' : null,
                      fontWeight: FontWeight.w600,
                      color: active ? palette.primaryBtnFg : palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class HistorySheet extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const HistorySheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<HistorySheet> {
  late final TextEditingController _searchCtrl;
  late final FocusNode _searchFocus;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.historySearch);
    _searchFocus = FocusNode()
      ..addListener(() {
        if (mounted) {
          setState(() => _focused = _searchFocus.hasFocus);
        }
      });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final items = c.filteredHistory;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.pillBorder, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.history, size: 16, color: p.accentText),
                        const SizedBox(width: 8),
                        Text(
                          'Calculation History',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.accentSoftBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${c.historyItems.length}',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.accentSoftFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (c.historyItems.isNotEmpty) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: c.clearAllHistory,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: p.pillBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.pillBorder, width: 1),
                              ),
                              child: Icon(LucideIcons.rotateCcw, size: 14, color: p.textSecondary),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            c.setHistoryOpen(false);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: p.pillBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                onChanged: c.setHistorySearch,
                style: TextStyle(fontSize: 12, color: p.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search expression, result, or badge...',
                  hintStyle: TextStyle(fontSize: 12, color: p.inputHint),
                  filled: true,
                  fillColor: p.inputBg,
                  prefixIcon: Icon(
                    LucideIcons.search,
                    size: 15,
                    color: _focused ? p.opText : p.textMuted,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(LucideIcons.x, size: 14, color: p.textMuted),
                          onPressed: () {
                            _searchCtrl.clear();
                            c.clearHistorySearch();
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.inputBorder, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.focusBorder, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'No calculation history yet.',
                          style: TextStyle(fontSize: 14, color: p.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.pinned ? p.opBg : p.pillBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: item.pinned ? p.opBorder : p.pillBorder,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => c.insertHistoryResult(item.result),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.expression,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontFamily: 'monospace',
                                                  color: p.textSecondary,
                                                ),
                                              ),
                                            ),
                                            if (item.tag.isNotEmpty) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: p.accentSoftBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  item.tag,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontFamily: 'monospace',
                                                    fontWeight: FontWeight.w600,
                                                    color: p.accentSoftFg,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          NumberFormatter.formatGroupedNumber(
                                            item.result,
                                            c.numberGrouping,
                                          ),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w600,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.timestamp,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontFamily: 'monospace',
                                            color: p.accentText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _actionIconBtn(
                                  icon: LucideIcons.pin,
                                  color: item.pinned ? p.accentText : p.textMuted,
                                  tooltip: item.pinned ? 'Unpin formula' : 'Pin formula to top',
                                  onTap: () => c.togglePinHistoryItem(item.id),
                                ),
                                const SizedBox(width: 4),
                                _actionIconBtn(
                                  icon: LucideIcons.copy,
                                  color: p.textSecondary,
                                  tooltip: 'Copy calculation',
                                  onTap: () => c.copyTextToClipboard(
                                    '${item.expression} = ${item.result}',
                                    'Copied calculation',
                                  ),
                                ),
                                const SizedBox(width: 4),
                                _actionIconBtn(
                                  icon: LucideIcons.trash2,
                                  color: const Color(0xFFEF4444),
                                  tooltip: 'Delete history entry',
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    c.deleteHistoryItem(item.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionIconBtn({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final p = widget.palette;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.frameBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.pillBorder, width: 1),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}

class AddBudgetSheet extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const AddBudgetSheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<AddBudgetSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _tagCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _inlineCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _amountCtrl = TextEditingController(text: c.txAmount);
    _descCtrl = TextEditingController(text: c.txDescription);
    _tagCtrl = TextEditingController(text: c.txTag);
    _dateCtrl = TextEditingController(text: c.txDate);
    _inlineCtrl = TextEditingController(text: c.inlineNewLabel);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _tagCtrl.dispose();
    _dateCtrl.dispose();
    _inlineCtrl.dispose();
    super.dispose();
  }

  void _syncAmountController(String nextVal) {
    if (_amountCtrl.text != nextVal) {
      _amountCtrl.text = nextVal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final isExpense = c.txType == TransactionType.expense;
    final isBalNeg = c.availableBalance < -0.004;
    final isProjNeg = c.projectedBalanceAfter < -0.004;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
          ),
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
                        'Add to Budget',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        'Balance starts at ₹0.00 (supports negative)',
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      c.closeBudgetModal();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isProjNeg ? p.expenseSoftBg : p.pillBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isProjNeg ? p.expenseSoftBorder : p.pillBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AVAILABLE BALANCE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormatter.formatSignedCurrency(
                            c.availableBalance,
                            c.numberGrouping,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isBalNeg
                                ? p.expenseAmountText
                                : (c.availableBalance > 0.004
                                    ? p.accentText
                                    : p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'BALANCE AFTER TX',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormatter.formatSignedCurrency(
                            c.projectedBalanceAfter,
                            c.numberGrouping,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isProjNeg
                                ? p.expenseAmountText
                                : (c.projectedBalanceAfter > 0.004
                                    ? p.accentText
                                    : p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.pillBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.pillBorder, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setTxType(TransactionType.expense),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isExpense ? p.expenseActiveBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.arrowUpRight,
                                size: 15,
                                color: isExpense ? p.expenseActiveFg : p.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Expense (−)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isExpense ? p.expenseActiveFg : p.textSecondary,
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
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setTxType(TransactionType.income),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !isExpense ? p.primaryBtnBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.arrowDownLeft,
                                size: 15,
                                color: !isExpense ? p.primaryBtnFg : p.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Income (+)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: !isExpense ? p.primaryBtnFg : p.textSecondary,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isExpense ? p.expenseSoftBg : p.incomeSoftBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isExpense ? p.expenseSoftBorder : p.incomeSoftBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      isExpense ? '−₹' : '+₹',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isExpense ? p.expenseAmountText : p.accentText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: c.setTxAmount,
                        style: TextStyle(
                          fontSize: 28,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isExpense ? p.expenseAmountText : p.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            c.stepBudgetAmount(10);
                            _syncAmountController(c.txAmount);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: p.frameBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.pillBorder, width: 1),
                            ),
                            child: Icon(LucideIcons.chevronUp, size: 14, color: p.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () {
                            c.stepBudgetAmount(-10);
                            _syncAmountController(c.txAmount);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: p.frameBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.pillBorder, width: 1),
                            ),
                            child: Icon(LucideIcons.chevronDown, size: 14, color: p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DESCRIPTION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _descCtrl,
                          onChanged: c.setTxDescription,
                          style: TextStyle(fontSize: 13, color: p.textPrimary),
                          decoration: _inputDecoration('What is this for?'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.tag, size: 11, color: p.accentText),
                            const SizedBox(width: 4),
                            Text(
                              'TAG',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tagCtrl,
                          onChanged: c.setTxTag,
                          style: TextStyle(fontSize: 13, color: p.textPrimary),
                          decoration: _inputDecoration('shared'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _dropdownField(
                      label: 'CATEGORY',
                      value: c.txCategory,
                      isOpen: c.openSelectField == 'category',
                      onToggle: () => c.toggleSelectField('category'),
                      options: c.customCategories,
                      onSelect: c.setTxCategory,
                      addNewLabel: '+ New Category',
                      onAddNew: () {
                        _inlineCtrl.clear();
                        c.startInlineAdd('category');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdownField(
                      label: 'ACCOUNT',
                      value: c.txAccount,
                      isOpen: c.openSelectField == 'account',
                      onToggle: () => c.toggleSelectField('account'),
                      options: c.customAccounts,
                      onSelect: c.setTxAccount,
                      addNewLabel: '+ New Account',
                      onAddNew: () {
                        _inlineCtrl.clear();
                        c.startInlineAdd('account');
                      },
                    ),
                  ),
                ],
              ),
              if (c.addingInlineType != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.pillBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.pillBorder, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inlineCtrl,
                          autofocus: true,
                          onChanged: c.setInlineNewLabel,
                          style: TextStyle(fontSize: 12, color: p.textPrimary),
                          decoration: _inputDecoration(
                            'Enter new ${c.addingInlineType} name...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: c.saveInlineCustomItem,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.primaryBtnBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.primaryBtnFg,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: c.cancelInlineAdd,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(LucideIcons.x, size: 14, color: p.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.calendar, size: 11, color: p.accentText),
                            const SizedBox(width: 4),
                            Text(
                              'DATE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _dateCtrl,
                          readOnly: true,
                          onTap: () async {
                            final initial =
                                DateTime.tryParse(_dateCtrl.text) ?? DateTime.now();
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: initial,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              final formatted =
                                  '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              _dateCtrl.text = formatted;
                              c.setTxDate(formatted);
                            }
                          },
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: p.textPrimary,
                          ),
                          decoration: _inputDecoration('YYYY-MM-DD'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdownField(
                      label: 'REPEAT',
                      icon: LucideIcons.repeat,
                      value: c.txRepeat,
                      isOpen: c.openSelectField == 'repeat',
                      onToggle: () => c.toggleSelectField('repeat'),
                      options: kRepeatOptions,
                      onSelect: c.setTxRepeat,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                      FocusScope.of(context).unfocus();
                      c.closeBudgetModal();
                      Navigator.of(context).pop();
                    },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.pillBorder, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        c.handleAddTransaction();
                        if (!c.budgetModalOpen && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isExpense ? p.expenseActiveBg : p.primaryBtnBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.check,
                              size: 16,
                              color: isExpense ? p.expenseActiveFg : p.primaryBtnFg,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Add Transaction',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isExpense ? p.expenseActiveFg : p.primaryBtnFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    final p = widget.palette;
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: p.inputHint),
      filled: true,
      fillColor: p.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.inputBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.focusBorder, width: 1.5),
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    IconData? icon,
    required String value,
    required bool isOpen,
    required VoidCallback onToggle,
    required List<String> options,
    required void Function(String) onSelect,
    String? addNewLabel,
    VoidCallback? onAddNew,
  }) {
    final p = widget.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 11, color: p.accentText),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                  color: isOpen ? p.accentText : p.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (isOpen) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 190),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.menuBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.pillBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...options.map((opt) {
                    final selected = value == opt;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(opt),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: selected ? p.menuItemActiveBg : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: selected
                              ? Border.all(color: p.menuItemActiveBorder, width: 1)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                opt,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? p.menuItemActiveFg : p.menuItemIdleFg,
                                ),
                              ),
                            ),
                            if (selected)
                              Icon(LucideIcons.check, size: 14, color: p.accentText),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (addNewLabel != null && onAddNew != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onAddNew,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 8, left: 10, right: 10, bottom: 6),
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: p.pillBorder, width: 1)),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.plus, size: 14, color: p.accentText),
                            const SizedBox(width: 6),
                            Text(
                              addNewLabel.replaceFirst('+ ', ''),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.accentText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final bool darkMode;
  final String? initialExpression;

  const CalculatorScreen({
    super.key,
    this.darkMode = false,
    this.initialExpression,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final LocalStorageService _storage = LocalStorageService();
  CalculatorController? _controller;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    await _storage.init();
    if (!mounted) return;
    final ctrl = CalculatorController(_storage);
    if (widget.initialExpression != null && widget.initialExpression!.isNotEmpty) {
      ctrl.insertHistoryResult(widget.initialExpression!);
    }
    setState(() {
      _controller = ctrl;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    if (ctrl == null) {
      final p = ThemePalettes.resolve('emerald', widget.darkMode);
      return Scaffold(
        backgroundColor: p.outerBg,
        body: Center(
          child: CircularProgressIndicator(color: p.swatch),
        ),
      );
    }

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final palette = ThemePalettes.resolve(
          ctrl.accentId,
          ctrl.isDarkTheme,
        );
        return CalculatorHomeScreen(
          controller: ctrl,
          palette: palette,
        );
      },
    );
  }
}

class CalculatorHomeScreen extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const CalculatorHomeScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<CalculatorHomeScreen> createState() => _CalculatorHomeScreenState();
}

class _CalculatorHomeScreenState extends State<CalculatorHomeScreen> {
  bool _openingCustomize = false;
  bool _openingHistory = false;
  bool _openingBudget = false;

  @override
  void didUpdateWidget(covariant CalculatorHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSheets();
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncSheets);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSheets);
    super.dispose();
  }

  void _syncSheets() {
    if (!mounted) return;
    final c = widget.controller;

    if (c.customizeOpen && !_openingCustomize) {
      _openingCustomize = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => CustomizeSheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingCustomize = false;
          if (c.customizeOpen) c.setCustomizeOpen(false);
        });
      });
    }

    if (c.historyOpen && !_openingHistory) {
      _openingHistory = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => HistorySheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingHistory = false;
          if (c.historyOpen) c.setHistoryOpen(false);
        });
      });
    }

    if (c.budgetModalOpen && !_openingBudget) {
      _openingBudget = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => AddBudgetSheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingBudget = false;
          if (c.budgetModalOpen) c.closeBudgetModal();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideFrame = screenWidth >= 600;

    return Scaffold(
      backgroundColor: p.outerBg,
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 448),
            margin: EdgeInsets.symmetric(
              vertical: isWideFrame ? 8 : 0,
              horizontal: isWideFrame ? 12 : 0,
            ),
            padding: const EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 12),
            decoration: BoxDecoration(
              color: p.frameBg,
              borderRadius: isWideFrame ? BorderRadius.circular(24) : BorderRadius.zero,
              border: isWideFrame
                  ? Border.all(color: p.frameBorder, width: 1)
                  : null,
              boxShadow: isWideFrame
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TopHeaderBar(controller: c, palette: p),
                if (c.statusBanner.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.accentSoftBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.accentSoftBorder, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            c.statusBanner,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: p.accentSoftFg,
                            ),
                          ),
                        ),
                        if (c.undoPayload != null) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: c.handleUndoAction,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.primaryBtnBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Undo',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: p.primaryBtnFg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
                      color: p.pillBg,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setHistoryOpen(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.pillBorder, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.history, size: 14, color: p.accentText),
                              const SizedBox(width: 6),
                              Text(
                                'History',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${c.historyItems.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.accentText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: p.primaryBtnBg,
                      borderRadius: BorderRadius.circular(12),
                      elevation: 1,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.openBudgetWithAmount(c.activeNumericAmount),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.plus, size: 14, color: p.primaryBtnFg),
                              const SizedBox(width: 4),
                              Text(
                                'Add to Budget',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.primaryBtnFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: DisplaySection(controller: c, palette: p),
                ),
                ModeSelectorBar(controller: c, palette: p),
                const SizedBox(height: 8),
                if (c.mode == CalcMode.standard) ...[
                  StandardToolsSection(controller: c, palette: p),
                  const SizedBox(height: 6),
                ],
                if (c.mode == CalcMode.scientific)
                  ScientificKeypad(controller: c, palette: p),
                if (c.mode == CalcMode.programmer)
                  ProgrammerKeypad(controller: c, palette: p),
                MainKeypadGrid(controller: c, palette: p),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
