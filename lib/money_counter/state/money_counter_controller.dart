import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../models/money_counter_models.dart';

const String kMoneyCounterPrefsKey = 'sutradhaar_money_counter_v2';

class MoneyCounterController extends ChangeNotifier {
  Map<int, int> _noteCounts = {
    for (final d in kStandardNoteDenominations) d: 0,
  };
  Map<int, int> _coinCounts = {
    for (final d in kStandardCoinDenominations) d: 0,
  };
  List<CustomDenomItem> _customNotes = [];
  List<CustomDenomItem> _customCoins = [];
  int _looseCoins = 0;
  int _targetAmount = 0;
  String _note = '';
  bool _isHindi = false;

  Map<int, int> get noteCounts => Map.unmodifiable(_noteCounts);
  Map<int, int> get coinCounts => Map.unmodifiable(_coinCounts);
  List<CustomDenomItem> get customNotes => List.unmodifiable(_customNotes);
  List<CustomDenomItem> get customCoins => List.unmodifiable(_customCoins);
  int get looseCoins => _looseCoins;
  int get targetAmount => _targetAmount;
  String get note => _note;
  bool get isHindi => _isHindi;

  MoneyCounterModel get stateModel => MoneyCounterModel(
        noteCounts: _noteCounts,
        coinCounts: _coinCounts,
        customNotes: _customNotes,
        customCoins: _customCoins,
        looseCoins: _looseCoins,
        targetAmount: _targetAmount,
        note: _note,
      );

  MoneyCounterController() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _looseCoins = prefs.getInt('${kMoneyCounterPrefsKey}_coins') ?? 0;
      for (final d in kStandardNoteDenominations) {
        _noteCounts[d] = prefs.getInt('${kMoneyCounterPrefsKey}_note_$d') ?? 0;
      }
      for (final d in kStandardCoinDenominations) {
        _coinCounts[d] = prefs.getInt('${kMoneyCounterPrefsKey}_coin_$d') ?? 0;
      }
      final rawCustomNotes = prefs.getString('${kMoneyCounterPrefsKey}_custom_notes');
      if (rawCustomNotes != null && rawCustomNotes.isNotEmpty) {
        final decoded = jsonDecode(rawCustomNotes) as List?;
        if (decoded != null) {
          _customNotes = decoded.whereType<Map<String, dynamic>>().map(CustomDenomItem.fromJson).toList();
        }
      }
      final rawCustomCoins = prefs.getString('${kMoneyCounterPrefsKey}_custom_coins');
      if (rawCustomCoins != null && rawCustomCoins.isNotEmpty) {
        final decoded = jsonDecode(rawCustomCoins) as List?;
        if (decoded != null) {
          _customCoins = decoded.whereType<Map<String, dynamic>>().map(CustomDenomItem.fromJson).toList();
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('${kMoneyCounterPrefsKey}_coins', _looseCoins);
      for (final d in kStandardNoteDenominations) {
        await prefs.setInt('${kMoneyCounterPrefsKey}_note_$d', _noteCounts[d] ?? 0);
      }
      for (final d in kStandardCoinDenominations) {
        await prefs.setInt('${kMoneyCounterPrefsKey}_coin_$d', _coinCounts[d] ?? 0);
      }
      await prefs.setString('${kMoneyCounterPrefsKey}_custom_notes', jsonEncode(_customNotes.map((c) => c.toJson()).toList()));
      await prefs.setString('${kMoneyCounterPrefsKey}_custom_coins', jsonEncode(_customCoins.map((c) => c.toJson()).toList()));
    } catch (_) {}
  }

  void updateNoteCount(int denom, int count) {
    if (count < 0) return;
    _noteCounts[denom] = count;
    HapticFeedback.lightImpact();
    _persist();
    notifyListeners();
  }

  void incrementNoteCount(int denom) {
    _noteCounts[denom] = (_noteCounts[denom] ?? 0) + 1;
    HapticFeedback.selectionClick();
    _persist();
    notifyListeners();
  }

  void decrementNoteCount(int denom) {
    final current = _noteCounts[denom] ?? 0;
    if (current > 0) {
      _noteCounts[denom] = current - 1;
      HapticFeedback.selectionClick();
      _persist();
      notifyListeners();
    }
  }

  void addNoteDelta(int denom, int delta) {
    final current = _noteCounts[denom] ?? 0;
    _noteCounts[denom] = (current + delta).clamp(0, 99999);
    HapticFeedback.lightImpact();
    _persist();
    notifyListeners();
  }

  void updateCoinCount(int denom, int count) {
    if (count < 0) return;
    _coinCounts[denom] = count;
    HapticFeedback.lightImpact();
    _persist();
    notifyListeners();
  }

  void incrementCoinCount(int denom) {
    _coinCounts[denom] = (_coinCounts[denom] ?? 0) + 1;
    HapticFeedback.selectionClick();
    _persist();
    notifyListeners();
  }

  void decrementCoinCount(int denom) {
    final current = _coinCounts[denom] ?? 0;
    if (current > 0) {
      _coinCounts[denom] = current - 1;
      HapticFeedback.selectionClick();
      _persist();
      notifyListeners();
    }
  }

  void addCoinDelta(int denom, int delta) {
    final current = _coinCounts[denom] ?? 0;
    _coinCounts[denom] = (current + delta).clamp(0, 99999);
    HapticFeedback.lightImpact();
    _persist();
    notifyListeners();
  }

  void addCustomNote(int value, int count) {
    if (value <= 0 || count <= 0) return;
    final item = CustomDenomItem(
      id: 'cn_${DateTime.now().millisecondsSinceEpoch}',
      value: value,
      count: count,
      isCoin: false,
    );
    _customNotes = [item, ..._customNotes];
    HapticFeedback.mediumImpact();
    _persist();
    notifyListeners();
  }

  void removeCustomNote(String id) {
    _customNotes = _customNotes.where((c) => c.id != id).toList();
    _persist();
    notifyListeners();
  }

  void addCustomCoin(int value, int count) {
    if (value <= 0 || count <= 0) return;
    final item = CustomDenomItem(
      id: 'cc_${DateTime.now().millisecondsSinceEpoch}',
      value: value,
      count: count,
      isCoin: true,
    );
    _customCoins = [item, ..._customCoins];
    HapticFeedback.mediumImpact();
    _persist();
    notifyListeners();
  }

  void removeCustomCoin(String id) {
    _customCoins = _customCoins.where((c) => c.id != id).toList();
    _persist();
    notifyListeners();
  }

  void updateLooseCoins(int coins) {
    _looseCoins = coins >= 0 ? coins : 0;
    _persist();
    notifyListeners();
  }

  void updateTargetAmount(int target) {
    _targetAmount = target >= 0 ? target : 0;
    notifyListeners();
  }

  void toggleLanguage() {
    _isHindi = !_isHindi;
    notifyListeners();
  }

  void resetAll() {
    HapticFeedback.mediumImpact();
    _noteCounts = {for (final d in kStandardNoteDenominations) d: 0};
    _coinCounts = {for (final d in kStandardCoinDenominations) d: 0};
    _customNotes = [];
    _customCoins = [];
    _looseCoins = 0;
    _targetAmount = 0;
    _note = '';
    _persist();
    notifyListeners();
  }

  void postToArthaFlow() {
    final total = stateModel.totalAmount;
    if (total <= 0) return;
    SutradhaarEventBus.instance.emit(
      CalculatorResultDispatchedEvent(
        resultValue: '$total',
        expressionOrUnit: 'Cash Counter (${stateModel.totalNotesCount} Notes + ${stateModel.totalCoinsCount} Coins)',
        targetTool: 'arthaflow',
      ),
    );
  }

  void postToKhata() {
    final total = stateModel.totalAmount;
    if (total <= 0) return;
    SutradhaarEventBus.instance.emit(
      KhataSettledEvent(
        partyId: 'p_money_count_${DateTime.now().millisecondsSinceEpoch}',
        partyName: 'Cash Galla Count',
        amount: total.toDouble(),
        isGot: true,
        paymentMode: 'Cash',
        note: 'Galla count: ${stateModel.totalNotesCount} Notes (₹${stateModel.totalNotesAmount}) + ${stateModel.totalCoinsCount} Coins (₹${stateModel.totalCoinsAmount}).',
      ),
    );
  }
}
