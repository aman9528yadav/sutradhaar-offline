import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../logic/calc_engine.dart';
import '../models/calc_models.dart';
import '../services/app_feedback.dart';
import '../theme/pocket_theme.dart';

class PocketCalcController extends ChangeNotifier {
  static const String _prefPaletteKey = 'pocketcalc_palette_v1';
  static const String _prefDarkModeKey = 'pocketcalc_dark_mode_v1';
  static const String _prefCurrencyKey = 'pocketcalc_currency_v1';
  static const String _prefSoundKey = 'pocketcalc_sound_v1';

  PocketCalcController({CalcTab initialTab = CalcTab.discount})
      : _activeTab = initialTab;

  CalcTab _activeTab;
  final List<CalcTab> _tabHistory = [];

  PocketPalette _palette = PocketPalette.emerald;
  bool _isDarkMode = true;
  bool _isThemeMenuOpen = false;
  bool _soundEnabled = true;

  AppCurrencyCode _currencyCode = AppCurrencyCode.inr;

  String _discountPrice = '';
  String _discountPercent = '';
  String _extraDiscountPercent = '';
  String _discountTaxPercent = '';

  String _loanPrincipal = '';
  String _loanRate = '';
  String _loanTenure = '';
  TenureUnit _tenureUnit = TenureUnit.years;
  bool _showAmortization = false;

  String _splitBill = '';
  String _splitTipPercent = '';
  String _splitTaxPercent = '';
  String _splitPeopleCount = '';
  final List<SplitParticipant> _participants = [];

  CalcTab get activeTab => _activeTab;
  bool get canPopTabHistory => _tabHistory.isNotEmpty;
  PocketPalette get palette => _palette;
  bool get isDarkMode => _isDarkMode;
  bool get isThemeMenuOpen => _isThemeMenuOpen;
  bool get soundEnabled => _soundEnabled;
  AppCurrencyCode get currencyCode => _currencyCode;
  CurrencyConfig get currency => CurrencyConfig.all[_currencyCode]!;

  String get discountPrice => _discountPrice;
  String get discountPercent => _discountPercent;
  String get extraDiscountPercent => _extraDiscountPercent;
  String get discountTaxPercent => _discountTaxPercent;

  String get loanPrincipal => _loanPrincipal;
  String get loanRate => _loanRate;
  String get loanTenure => _loanTenure;
  TenureUnit get tenureUnit => _tenureUnit;
  bool get showAmortization => _showAmortization;

  String get splitBill => _splitBill;
  String get splitTipPercent => _splitTipPercent;
  String get splitTaxPercent => _splitTaxPercent;
  String get splitPeopleCount => _splitPeopleCount;
  List<SplitParticipant> get participants => List.unmodifiable(_participants);

  DiscountResult get discountResult => CalcEngine.computeDiscount(
        priceInput: _discountPrice,
        discountInput: _discountPercent,
        extraDiscountInput: _extraDiscountPercent,
        taxInput: _discountTaxPercent,
      );

  EmiResult get emiResult => CalcEngine.computeEmi(
        principalInput: _loanPrincipal,
        rateInput: _loanRate,
        tenureInput: _loanTenure,
        unit: _tenureUnit,
      );

  SplitBillResult get splitBillResult => CalcEngine.computeSplitBill(
        billInput: _splitBill,
        tipInput: _splitTipPercent,
        taxInput: _splitTaxPercent,
        peopleInput: _splitPeopleCount,
        participantListCount: _participants.length,
      );

  bool get hasActiveInputsOnCurrentTab {
    switch (_activeTab) {
      case CalcTab.discount:
        return _discountPrice.isNotEmpty ||
            _discountPercent.isNotEmpty ||
            _extraDiscountPercent.isNotEmpty ||
            _discountTaxPercent.isNotEmpty;
      case CalcTab.emi:
        return _loanPrincipal.isNotEmpty ||
            _loanRate.isNotEmpty ||
            _loanTenure.isNotEmpty;
      case CalcTab.splitBill:
        return _splitBill.isNotEmpty ||
            _splitTipPercent.isNotEmpty ||
            _splitTaxPercent.isNotEmpty ||
            _splitPeopleCount.isNotEmpty ||
            _participants.isNotEmpty;
    }
  }

  Future<void> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPalette = prefs.getString(_prefPaletteKey);
      if (savedPalette != null) {
        _palette = PocketPaletteMeta.fromKey(savedPalette);
      }
      final globalRaw = prefs.getString('sutradhaar_settings_v1');
      if (globalRaw != null && globalRaw.isNotEmpty) {
        final g = jsonDecode(globalRaw);
        if (g is Map && g['colorMode'] != null) {
          _isDarkMode = g['colorMode'] == 'dark';
        }
      } else if (prefs.containsKey(_prefDarkModeKey)) {
        _isDarkMode = prefs.getBool(_prefDarkModeKey) ?? true;
      }
      final savedCurrency = prefs.getString(_prefCurrencyKey);
      if (savedCurrency != null) {
        for (final code in AppCurrencyCode.values) {
          if (code.name == savedCurrency) {
            _currencyCode = code;
            break;
          }
        }
      }
      if (prefs.containsKey(_prefSoundKey)) {
        _soundEnabled = prefs.getBool(_prefSoundKey) ?? true;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _savePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefPaletteKey, _palette.key);
      await prefs.setBool(_prefDarkModeKey, _isDarkMode);
      await prefs.setString(_prefCurrencyKey, _currencyCode.name);
      await prefs.setBool(_prefSoundKey, _soundEnabled);
    } catch (_) {}
  }

  void selectTab(CalcTab tab) {
    if (_activeTab == tab) return;
    _tabHistory.add(_activeTab);
    if (_tabHistory.length > 10) {
      _tabHistory.removeAt(0);
    }
    _activeTab = tab;
    _isThemeMenuOpen = false;
    AppFeedback.selection(playSound: _soundEnabled);
    notifyListeners();
  }

  bool handleHeaderBack() {
    if (_isThemeMenuOpen) {
      _isThemeMenuOpen = false;
      AppFeedback.light(playSound: false);
      notifyListeners();
      return true;
    }
    if (_tabHistory.isNotEmpty) {
      _activeTab = _tabHistory.removeLast();
      AppFeedback.light(playSound: _soundEnabled);
      notifyListeners();
      return true;
    }
    if (hasActiveInputsOnCurrentTab) {
      resetCurrentTab();
      return true;
    }
    return false;
  }

  void resetCurrentTab() {
    switch (_activeTab) {
      case CalcTab.discount:
        _discountPrice = '';
        _discountPercent = '';
        _extraDiscountPercent = '';
        _discountTaxPercent = '';
        break;
      case CalcTab.emi:
        _loanPrincipal = '';
        _loanRate = '';
        _loanTenure = '';
        _showAmortization = false;
        break;
      case CalcTab.splitBill:
        _splitBill = '';
        _splitTipPercent = '';
        _splitTaxPercent = '';
        _splitPeopleCount = '';
        _participants.clear();
        break;
    }
    AppFeedback.light(playSound: _soundEnabled);
    notifyListeners();
  }

  void cycleCurrency() {
    const order = AppCurrencyCode.values;
    final nextIndex = (order.indexOf(_currencyCode) + 1) % order.length;
    _currencyCode = order[nextIndex];
    AppFeedback.selection(playSound: _soundEnabled);
    _savePreferences();
    notifyListeners();
  }

  void setCurrency(AppCurrencyCode code) {
    if (_currencyCode == code) return;
    _currencyCode = code;
    AppFeedback.selection(playSound: _soundEnabled);
    _savePreferences();
    notifyListeners();
  }

  void toggleThemeMenu() {
    _isThemeMenuOpen = !_isThemeMenuOpen;
    AppFeedback.light(playSound: _soundEnabled);
    notifyListeners();
  }

  void closeThemeMenu() {
    if (!_isThemeMenuOpen) return;
    _isThemeMenuOpen = false;
    notifyListeners();
  }

  void setPalette(PocketPalette nextPalette) {
    if (_palette == nextPalette) return;
    _palette = nextPalette;
    AppFeedback.selection(playSound: _soundEnabled);
    _savePreferences();
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    if (_isDarkMode == dark) return;
    _isDarkMode = dark;
    AppFeedback.selection(playSound: _soundEnabled);
    _savePreferences();
    notifyListeners();
  }

  void toggleSoundEnabled() {
    _soundEnabled = !_soundEnabled;
    AppFeedback.selection(playSound: _soundEnabled);
    _savePreferences();
    notifyListeners();
  }

  void setDiscountPrice(String val) {
    _discountPrice = val;
    notifyListeners();
  }

  void setDiscountPercent(String val) {
    _discountPercent = val;
    notifyListeners();
  }

  void setExtraDiscountPercent(String val) {
    _extraDiscountPercent = val;
    notifyListeners();
  }

  void setDiscountTaxPercent(String val) {
    _discountTaxPercent = val;
    notifyListeners();
  }

  void setLoanPrincipal(String val) {
    _loanPrincipal = val;
    notifyListeners();
  }

  void setLoanRate(String val) {
    _loanRate = val;
    notifyListeners();
  }

  void setLoanTenure(String val) {
    _loanTenure = val;
    notifyListeners();
  }

  void setTenureUnit(TenureUnit unit) {
    if (_tenureUnit == unit) return;
    _tenureUnit = unit;
    AppFeedback.selection(playSound: _soundEnabled);
    notifyListeners();
  }

  void toggleAmortization() {
    _showAmortization = !_showAmortization;
    AppFeedback.light(playSound: _soundEnabled);
    notifyListeners();
  }

  void setSplitBill(String val) {
    _splitBill = val;
    notifyListeners();
  }

  void setSplitTipPercent(String val) {
    _splitTipPercent = val;
    notifyListeners();
  }

  void setSplitTaxPercent(String val) {
    _splitTaxPercent = val;
    notifyListeners();
  }

  void setSplitPeopleCount(String val) {
    _splitPeopleCount = val;
    notifyListeners();
  }

  void stepSplitPeople(int delta) {
    if (_participants.isNotEmpty) return;
    final current = _splitPeopleCount.trim().isEmpty
        ? CalcEngine.sampleSplitPeople
        : CalcEngine.parseSafeInt(_splitPeopleCount);
    final next = (current + delta).clamp(1, 99);
    _splitPeopleCount = next.toString();
    AppFeedback.selection(playSound: _soundEnabled);
    notifyListeners();
  }

  void addParticipant(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return;
    _participants.add(
      SplitParticipant(
        id: '${DateTime.now().microsecondsSinceEpoch}_${_participants.length}',
        name: trimmed,
      ),
    );
    AppFeedback.medium(playSound: _soundEnabled);
    notifyListeners();
  }

  void toggleParticipantSettled(String id) {
    final idx = _participants.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    _participants[idx] =
        _participants[idx].copyWith(isSettled: !_participants[idx].isSettled);
    AppFeedback.selection(playSound: _soundEnabled);
    notifyListeners();
  }

  void removeParticipant(String id) {
    _participants.removeWhere((p) => p.id == id);
    AppFeedback.light(playSound: _soundEnabled);
    notifyListeners();
  }
}
