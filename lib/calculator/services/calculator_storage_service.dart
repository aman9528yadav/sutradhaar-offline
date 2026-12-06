import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculator_models.dart';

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
