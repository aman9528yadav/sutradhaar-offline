import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/expression_evaluator.dart';
import '../models/calculator_models.dart';
import '../services/calculator_storage_service.dart';
import '../utils/calculator_utils.dart';

import '../../security/state/security_controller.dart';
import '../../core/events/sutradhaar_event_bus.dart';

class CalculatorController extends ChangeNotifier {
  final LocalStorageService _storage;
  VoidCallback? onOpenHiddenVault;
  bool Function(String expr)? onStealthSingleEquals;
  bool _hiddenVaultEnabledCached = false;
  String? _hiddenVaultPinCached;
  String? _pendingVaultPinExpr;
  bool _awaitingSecondEquals = false;

  CalculatorController(this._storage) {
    _prefs = _storage.loadPrefs();
    _historyItems = _storage.loadHistory();
    _budgetTransactions = BalanceCalculator.recomputeRunningBalances(_storage.loadBudget());
    _loadHiddenVaultSetting();
  }

  void refreshHiddenVaultSetting() => _loadHiddenVaultSetting();

  void _loadHiddenVaultSetting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('sutradhaar_settings_v1');
      if (raw != null) {
        final map = jsonDecode(raw);
        _hiddenVaultEnabledCached = map['hiddenVaultEnabled'] == true;
      }
      const secure = FlutterSecureStorage();
      final pin = await secure.read(key: 'sutradhaar_hidden_vault_pin_v1');
      _hiddenVaultPinCached = pin?.trim();
    } catch (_) {}
  }

  void _clearPendingVaultPin() {
    _pendingVaultPinExpr = null;
    _awaitingSecondEquals = false;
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
  late String _txDate = () {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }();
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
    required String dateStr,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final accounts = List<Map<String, dynamic>>.from(
        (decoded['accounts'] as List? ?? const []).whereType<Map<String, dynamic>>(),
      );
      final categories = List<Map<String, dynamic>>.from(
        (decoded['categories'] as List? ?? const []).whereType<Map<String, dynamic>>(),
      );

      final accId = _selectedArthaAccountId ??
          (accounts.isNotEmpty ? accounts.first['id']?.toString() : 'acc_cash');

      String catId = '';
      final targetType = isIncome ? 'income' : 'expense';
      for (final cat in categories) {
        final cId = cat['id']?.toString() ?? '';
        final cName = cat['name']?.toString() ?? '';
        if (cId.toLowerCase() == category.toLowerCase() ||
            cName.toLowerCase() == category.toLowerCase()) {
          catId = cId;
          break;
        }
      }
      if (catId.isEmpty) {
        final fallback = categories.firstWhere(
          (c) => (c['type'] ?? 'expense') == targetType,
          orElse: () => categories.isNotEmpty ? categories.first : {'id': isIncome ? 'cat_income' : 'cat_expense'},
        );
        catId = fallback['id']?.toString() ?? (isIncome ? 'cat_income' : 'cat_expense');
      }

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
      final formattedDate = dateStr.isNotEmpty
          ? dateStr
          : "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      txs.insert(0, {
        'id': 'tx_calc_${now.microsecondsSinceEpoch}',
        'type': isIncome ? 'income' : 'expense',
        'amount': amount,
        'categoryId': catId,
        'subcategory': category,
        'accountId': accId,
        'paymentMethod': 'UPI',
        'date': formattedDate,
        'time': timeStr,
        'notes': note.isEmpty ? category : note,
        'tags': ['Calculator'],
        'recurring': false,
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
      CalcSoundPlayer.playClick();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
    final inverted = ~_progValue;
    _recordHistory('NOT($_progValue)', '$inverted', tagBadge: 'BITWISE');
    _progValue = inverted;
    _progResetNext = true;
    notifyListeners();
  }

  void handleEquals() {
    triggerKeyFeedback('primary');
    if (onStealthSingleEquals != null &&
        onStealthSingleEquals!(_formula.trim())) {
      _clearPendingVaultPin();
      _formula = '0';
      _cursorPos = null;
      _justEvaluated = false;
      notifyListeners();
      return;
    }
    if (_awaitingSecondEquals && _pendingVaultPinExpr != null && _justEvaluated) {
      final candidate = _pendingVaultPinExpr!;
      _clearPendingVaultPin();
      final pinMatched = (_hiddenVaultPinCached != null &&
              _hiddenVaultPinCached!.isNotEmpty)
          ? candidate == _hiddenVaultPinCached
          : SecurityController.instance.verifyPin(candidate);
      if (_hiddenVaultEnabledCached && pinMatched) {
        // Remove the accidental first-equals history entry for the PIN
        if (_historyItems.isNotEmpty && _historyItems.first.expression == candidate) {
          _historyItems = _historyItems.sublist(1);
          unawaited(_storage.saveHistory(_historyItems));
        }
        _formula = '0';
        _cursorPos = null;
        _justEvaluated = false;
        notifyListeners();
        if (onOpenHiddenVault != null) {
          onOpenHiddenVault!();
        }
        return;
      }
    }

    _clearPendingVaultPin();
    _loadHiddenVaultSetting();

    final fullExpr = _formula.isEmpty ? '0' : _formula.trim();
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

    final evalExpr = _formula.isEmpty ? '0' : _formula;
    final result = ExpressionEvaluator.evaluateStandardExpression(
      evalExpr,
      precision: _prefs.decimalPrecision,
    );
    if (result != 'Error') {
      _recordHistory(evalExpr.trim(), result);
      _formula = result;
      _cursorPos = null;
      _lastAnswer = result;
      _justEvaluated = true;
      _pendingVaultPinExpr = fullExpr;
      _awaitingSecondEquals = true;
    } else {
      _formula = 'Error';
      _cursorPos = null;
      _justEvaluated = true;
    }
    notifyListeners();
  }

  void handleClearAll() {
    triggerKeyFeedback('op');
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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
    _clearPendingVaultPin();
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

    _budgetTransactions = nextTransactions;
    _budgetModalOpen = false;
    notifyListeners();
    unawaited(_storage.saveBudget(_budgetTransactions));

    // Emit event to update ArthaFlow in real-time and trigger global sync engine (once, preventing dual entries)
    SutradhaarEventBus.instance.emit(
      CalculatorResultDispatchedEvent(
        resultValue: roundedAmt.toStringAsFixed(2),
        expressionOrUnit: '',
        targetTool: 'arthaflow',
        title: _txDescription.trim().isNotEmpty ? _txDescription.trim() : '',
        type: _txType == TransactionType.expense ? 'expense' : 'income',
        categoryId: _txCategory,
        subcategory: _txCategory != label ? _txCategory : '',
        accountId: _selectedArthaAccountId ?? _txAccount,
      ),
    );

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
