import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_controller.dart';
import '../models/history_item.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';

class ToastMessage {
  final int id;
  final String message;

  const ToastMessage({required this.id, required this.message});
}

class HistoryController extends ChangeNotifier {
  bool _isDark = false;
  List<HistoryItem> _items = createDefaultHistoryItems();
  HistoryToolType _selectedCategory = HistoryToolType.all;
  String _searchQuery = '';
  bool _onlyFavorites = false;
  final Set<String> _expandedLapIds = <String>{};
  String? _copiedItemId;
  ToastMessage? _toast;
  HistoryItem? _selectedDetailItem;

  Timer? _toastTimer;
  Timer? _copiedResetTimer;
  StreamSubscription? _busSub;

  HistoryController() {
    loadRealHistory();
    _listenToGlobalEventBus();
  }

  void _listenToGlobalEventBus() {
    _busSub?.cancel();
    _busSub = SutradhaarEventBus.instance.on<SutradhaarBaseEvent>().listen((evt) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      if (evt is KhataSettledEvent) {
        _items = [
          HistoryItem(
            id: 'h-khata-${evt.timestamp.millisecondsSinceEpoch}',
            type: HistoryToolType.khata,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: 'Khata Ledger: ${evt.partyName}',
            result: '₹${evt.amount.toStringAsFixed(0)} (${evt.isGot ? "Received" : "Paid"})',
            subNote: evt.note,
          ),
          ..._items,
        ];
      } else if (evt is MandiGallaShiftClosedEvent) {
        _items = [
          HistoryItem(
            id: 'h-mandi-${evt.timestamp.millisecondsSinceEpoch}',
            type: HistoryToolType.mandi,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: 'Mandi Galla Shift Closed (${evt.shiftId})',
            result: 'Net Shift Cash: ₹${evt.netShiftBalance.toStringAsFixed(0)}',
            subNote: 'Collected: ₹${evt.totalCashCollected.toStringAsFixed(0)} | Expenses: ₹${evt.totalExpenses.toStringAsFixed(0)}',
          ),
          ..._items,
        ];
      } else if (evt is WarrantyAddedEvent) {
        _items = [
          HistoryItem(
            id: 'h-warranty-${evt.timestamp.millisecondsSinceEpoch}',
            type: HistoryToolType.warranty,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: 'Warranty Saved: ${evt.title}',
            result: 'Brand: ${evt.brand ?? "N/A"}',
          ),
          ..._items,
        ];
      } else if (evt is QrCodeScannedEvent) {
        _items = [
          HistoryItem(
            id: 'h-qr-${evt.timestamp.millisecondsSinceEpoch}',
            type: HistoryToolType.qrcode,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: 'QR Scanned (${evt.qrType.toUpperCase()})',
            result: evt.rawData,
            payload: evt.rawData,
          ),
          ..._items,
        ];
      } else if (evt is HabitCompletedEvent) {
        _items = [
          HistoryItem(
            id: 'h-habit-${evt.timestamp.millisecondsSinceEpoch}',
            type: HistoryToolType.habits,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: 'Habit Completed: ${evt.habitTitle}',
            result: evt.isCompleted ? '✓ Completed' : 'Pending',
          ),
          ..._items,
        ];
      } else if (evt is CalculatorResultDispatchedEvent) {
        final target = evt.targetTool.toLowerCase();
        HistoryToolType toolType = HistoryToolType.calculator;
        if (target.contains('artha') || target.contains('budget')) {
          toolType = HistoryToolType.budget;
        } else if (target.contains('khata')) {
          toolType = HistoryToolType.khata;
        } else if (target.contains('counter') || target.contains('money')) {
          toolType = HistoryToolType.money_counter;
        }

        _items = [
          HistoryItem(
            id: 'h-dispatch-${evt.timestamp.millisecondsSinceEpoch}',
            type: toolType,
            dateGroup: 'Today',
            timestamp: timeStr,
            expression: evt.expressionOrUnit,
            result: '₹${evt.resultValue}',
          ),
          ..._items,
        ];
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _busSub?.cancel();
    _toastTimer?.cancel();
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  Future<void> loadRealHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<HistoryItem> loaded = [];

      // 1. Calculator History
      final calcRaw = prefs.getString('sutradhaar_calc_history_v6');
      if (calcRaw != null && calcRaw.isNotEmpty) {
        final decoded = jsonDecode(calcRaw);
        if (decoded is List) {
          for (final e in decoded) {
            if (e is Map) {
              loaded.add(HistoryItem(
                id: (e['id'] ?? 'calc-${loaded.length}').toString(),
                type: HistoryToolType.calculator,
                dateGroup: 'Today',
                timestamp: (e['timestamp'] ?? 'Today').toString(),
                starred: e['starred'] == true,
                expression: (e['expression'] ?? '').toString(),
                result: (e['result'] ?? '').toString(),
              ));
            }
          }
        }
      }

      // 2. Unit FX Converter
      final convRaw = prefs.getString('sutradhaar_converter_themes_v2');
      if (convRaw != null && convRaw.isNotEmpty) {
        final decoded = jsonDecode(convRaw);
        if (decoded is Map && decoded['history'] is List) {
          for (final e in decoded['history'] as List) {
            if (e is Map) {
              loaded.add(HistoryItem(
                id: (e['id'] ?? 'conv-${loaded.length}').toString(),
                type: HistoryToolType.converter,
                dateGroup: 'Today',
                timestamp: (e['timestamp'] ?? 'Today').toString(),
                starred: e['starred'] == true,
                fromValue: (e['fromVal'] ?? e['fromValue'] ?? '').toString(),
                fromUnit: (e['fromSymbol'] ?? e['fromUnit'] ?? '').toString(),
                toValue: (e['toVal'] ?? e['toValue'] ?? '').toString(),
                toUnit: (e['toSymbol'] ?? e['toUnit'] ?? '').toString(),
                rateInfo: (e['category'] ?? '').toString(),
              ));
            }
          }
        }
      }

      // 3. Apna Khata Ledger
      try {
        String? khataRaw = prefs.getString('apna_khata_pro_state_v2');
        if (khataRaw == null || khataRaw.isEmpty) {
          final box = Hive.isBoxOpen('apna_khata_box')
              ? Hive.box('apna_khata_box')
              : await Hive.openBox('apna_khata_box');
          khataRaw = box.get('sutradhaar_khata_v2') as String?;
        }
        if (khataRaw != null && khataRaw.isNotEmpty) {
          final decoded = jsonDecode(khataRaw);
          if (decoded is Map && decoded['entries'] is List) {
            for (final e in decoded['entries'] as List) {
              if (e is Map) {
                final amt = (e['amount'] as num?)?.toDouble() ?? 0.0;
                final isGot = e['type'] == 'got' || e['type'] == 'received';
                loaded.add(HistoryItem(
                  id: (e['id'] ?? 'khata-${loaded.length}').toString(),
                  type: HistoryToolType.khata,
                  dateGroup: 'Today',
                  timestamp: (e['date'] ?? 'Today').toString(),
                  expression: 'Khata Ledger',
                  result: '₹${amt.toStringAsFixed(0)} (${isGot ? "Received" : "Paid"})',
                  subNote: (e['note'] ?? '').toString(),
                ));
              }
            }
          }
        }
      } catch (_) {}

      // 4. ArthaFlow Budget Transactions
      final budgetRaw = prefs.getString('arthaflow_fintech_flutter_v1') ?? prefs.getString('sutradhaar_arthaflow_v2');
      if (budgetRaw != null && budgetRaw.isNotEmpty) {
        final decoded = jsonDecode(budgetRaw);
        if (decoded is Map && decoded['transactions'] is List) {
          for (final tx in decoded['transactions'] as List) {
            if (tx is Map) {
              final amt = (tx['amount'] as num?)?.toDouble() ?? 0.0;
              final cat = (tx['category'] ?? tx['categoryId'] ?? 'General').toString();
              final isExpense = tx['type'] == 'expense' || tx['isExpense'] == true;
              loaded.add(HistoryItem(
                id: (tx['id'] ?? 'budget-${loaded.length}').toString(),
                type: HistoryToolType.budget,
                dateGroup: 'Today',
                timestamp: (tx['date'] ?? 'Today').toString(),
                expression: 'Budget ($cat)',
                result: '₹${amt.toStringAsFixed(0)} (${isExpense ? "Expense" : "Income"})',
                subNote: (tx['notes'] ?? tx['note'] ?? '').toString(),
              ));
            }
          }
        }
      }

      // 5. Warranty Vault Items
      try {
        String? warrantyRaw = prefs.getString('warranty_vault_items_v2');
        if (warrantyRaw == null || warrantyRaw.isEmpty) {
          final box = Hive.isBoxOpen('warranty_vault_box')
              ? Hive.box('warranty_vault_box')
              : await Hive.openBox('warranty_vault_box');
          warrantyRaw = box.get('sutradhaar_warranty_v2') as String?;
        }
        if (warrantyRaw != null && warrantyRaw.isNotEmpty) {
          final decoded = jsonDecode(warrantyRaw);
          final List list = decoded is List ? decoded : (decoded is Map ? (decoded['items'] as List? ?? []) : []);
          for (final w in list) {
            if (w is Map) {
              loaded.add(HistoryItem(
                id: (w['id'] ?? 'war-${loaded.length}').toString(),
                type: HistoryToolType.warranty,
                dateGroup: 'Today',
                timestamp: (w['purchaseDate'] ?? 'Today').toString().split(' ')[0],
                expression: (w['name'] ?? w['itemTitle'] ?? w['title'] ?? 'Warranty Item').toString(),
                result: 'Brand: ${(w['brand'] ?? "N/A")}',
                subNote: 'Expiry: ${(w['expirationDate'] ?? w['expiryDate'] ?? "N/A")}',
              ));
            }
          }
        }
      } catch (_) {}

      // 6. Pahchan Document Vault
      try {
        final box = Hive.isBoxOpen('notes_box')
            ? Hive.box('notes_box')
            : await Hive.openBox('notes_box');
        final docRaw = box.get('sutradhaar_doc_vault_v1') as String?;
        if (docRaw != null && docRaw.isNotEmpty) {
          final decoded = jsonDecode(docRaw) as List?;
          if (decoded != null) {
            for (final d in decoded) {
              if (d is Map) {
                loaded.add(HistoryItem(
                  id: (d['id'] ?? 'doc-${loaded.length}').toString(),
                  type: HistoryToolType.doc_vault,
                  dateGroup: 'Today',
                  timestamp: (d['createdAt'] ?? 'Today').toString().split(' ')[0],
                  expression: (d['title'] ?? 'Pahchan Document').toString(),
                  result: 'ID: ${(d['docNumber'] ?? "N/A")}',
                ));
              }
            }
          }
        }
      } catch (_) {}

      // 7. Date Calc
      final dateRaw = prefs.getString('sutradhaar_date_calc_v1');
      if (dateRaw != null && dateRaw.isNotEmpty) {
        final decoded = jsonDecode(dateRaw);
        if (decoded is Map && decoded['history'] is List) {
          for (final e in decoded['history'] as List) {
            if (e is Map) {
              loaded.add(HistoryItem(
                id: (e['id'] ?? 'date-${loaded.length}').toString(),
                type: HistoryToolType.datecalc,
                dateGroup: 'Today',
                timestamp: (e['timestamp'] ?? 'Today').toString(),
                starred: e['starred'] == true,
                mode: (e['mode'] ?? 'Date Calc').toString(),
                query: (e['query'] ?? e['title'] ?? '').toString(),
                result: (e['result'] ?? '').toString(),
              ));
            }
          }
        }
      }

      // 8. QR Hub
      final qrRaw = prefs.getString('qr_suite_history_v1') ?? prefs.getString('sutradhaar_qr_suite_v1');
      if (qrRaw != null && qrRaw.isNotEmpty) {
        final decoded = jsonDecode(qrRaw);
        final list = decoded is List ? decoded : (decoded is Map ? (decoded['history'] as List? ?? const []) : const []);
        for (final e in list) {
          if (e is Map) {
            loaded.add(HistoryItem(
              id: (e['id'] ?? 'qr-${loaded.length}').toString(),
              type: HistoryToolType.qrcode,
              dateGroup: 'Today',
              timestamp: (e['timestamp'] ?? 'Today').toString(),
              starred: e['starred'] == true,
              qrType: (e['qrType'] ?? e['type'] ?? 'QR').toString(),
              action: (e['action'] ?? 'Scanned').toString(),
              title: (e['title'] ?? e['label'] ?? 'QR Code').toString(),
              displayValue: (e['displayValue'] ?? e['payload'] ?? '').toString(),
              payload: (e['payload'] ?? '').toString(),
            ));
          }
        }
      }

      // 9. Timer & Stopwatch
      final timerRaw = prefs.getString('sutradhaar_timer_stopwatch_v1');
      if (timerRaw != null && timerRaw.isNotEmpty) {
        final decoded = jsonDecode(timerRaw);
        if (decoded is Map) {
          for (final e in (decoded['presets'] as List? ?? const [])) {
            if (e is Map) {
              loaded.add(HistoryItem(
                id: (e['id'] ?? 'tmr-${loaded.length}').toString(),
                type: HistoryToolType.timer,
                dateGroup: 'Today',
                timestamp: 'Preset',
                presetName: (e['label'] ?? 'Timer').toString(),
                duration: '${e['seconds'] ?? 0}s',
                status: 'Saved',
              ));
            }
          }
        }
      }

      final globalRaw = prefs.getString('sutradhaar_settings_v1');
      if (globalRaw != null && globalRaw.isNotEmpty) {
        final g = jsonDecode(globalRaw);
        if (g is Map && g['colorMode'] != null) {
          _isDark = g['colorMode'] == 'dark';
        }
      }
      if (loaded.isNotEmpty) {
        _items = loaded;
      }
      await ThemeController.instance.load();
      ThemeController.instance.addListener(_onThemeChanged);
      notifyListeners();
    } catch (_) {}
  }

  bool get isDark => ThemeController.instance.darkMode;
  AppThemeTokens get tokens =>
      ThemeController.instance.darkMode
          ? AppThemeTokens.dark
          : AppThemeTokens.light;

  void _onThemeChanged() {
    notifyListeners();
  }

  List<HistoryItem> get allItems => List.unmodifiable(_items);
  HistoryToolType get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get onlyFavorites => _onlyFavorites;
  String? get copiedItemId => _copiedItemId;
  ToastMessage? get toast => _toast;
  HistoryItem? get selectedDetailItem => _selectedDetailItem;

  bool isLapsExpanded(String id) => _expandedLapIds.contains(id);

  Map<HistoryToolType, int> get categoryCounts {
    final baseList =
        _onlyFavorites ? _items.where((i) => i.starred).toList() : _items;
    final counts = <HistoryToolType, int>{
      HistoryToolType.all: baseList.length,
    };
    for (final type in HistoryToolType.values) {
      if (type != HistoryToolType.all) {
        counts[type] = baseList.where((i) => i.type == type).length;
      }
    }
    return counts;
  }

  List<HistoryItem> get filteredItems {
    return _items.where((item) {
      if (_onlyFavorites && !item.starred) return false;
      if (_selectedCategory != HistoryToolType.all &&
          item.type != _selectedCategory) {
        return false;
      }
      return item.matchesSearch(_searchQuery);
    }).toList();
  }

  List<HistoryGroup> get groupedItems {
    const groupOrder = ['Today', 'Yesterday', 'Earlier this week'];
    final filtered = filteredItems;
    final result = <HistoryGroup>[];
    for (final group in groupOrder) {
      final matches = filtered.where((i) => i.dateGroup == group).toList();
      if (matches.isNotEmpty) {
        result.add(HistoryGroup(title: group, items: matches));
      }
    }
    return result;
  }

  void toggleTheme() {
    _isDark = !_isDark;
    FeedbackService.selection();
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    FeedbackService.selection();
    notifyListeners();
  }

  void selectCategory(HistoryToolType category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    FeedbackService.selection();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    FeedbackService.selection();
    notifyListeners();
  }

  void toggleLaps(String id) {
    if (_expandedLapIds.contains(id)) {
      _expandedLapIds.remove(id);
    } else {
      _expandedLapIds.add(id);
    }
    FeedbackService.selection();
    notifyListeners();
  }

  Future<void> copyItem(HistoryItem item) async {
    final text = item.formattedCopyText;
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}

    _copiedItemId = item.id;
    final preview = text.length > 32 ? '${text.substring(0, 32)}...' : text;
    _showToast('Copied: $preview');
    FeedbackService.lightImpact();
    notifyListeners();

    _copiedResetTimer?.cancel();
    _copiedResetTimer = Timer(const Duration(milliseconds: 1600), () {
      _copiedItemId = null;
      notifyListeners();
    });
  }

  void toggleStar(String id) {
    bool nextStar = false;
    _items = _items.map((item) {
      if (item.id == id) {
        nextStar = !item.starred;
        final updated = item.copyWith(starred: nextStar);
        if (_selectedDetailItem?.id == id) {
          _selectedDetailItem = updated;
        }
        return updated;
      }
      return item;
    }).toList();

    FeedbackService.lightImpact();
    _showToast(nextStar ? 'Saved to Favorites' : 'Removed from Favorites');
    notifyListeners();
  }

  void deleteItem(String id) {
    _items = _items.where((item) => item.id != id).toList();
    _expandedLapIds.remove(id);
    if (_selectedDetailItem?.id == id) {
      _selectedDetailItem = null;
    }
    FeedbackService.deleteFeedback();
    _showToast('History entry deleted');
    notifyListeners();
  }

  void clearHistoryForActiveScope() {
    if (_selectedCategory == HistoryToolType.all) {
      _items = [];
      _expandedLapIds.clear();
      _selectedDetailItem = null;
      _showToast('All history cleared');
    } else {
      final catLabel = _selectedCategory.label;
      _items = _items.where((i) => i.type != _selectedCategory).toList();
      if (_selectedDetailItem?.type == _selectedCategory) {
        _selectedDetailItem = null;
      }
      _showToast('Cleared $catLabel history');
    }
    FeedbackService.deleteFeedback();
    notifyListeners();
  }

  void openDetailSheet(HistoryItem item) {
    _selectedDetailItem = item;
    FeedbackService.selection();
    notifyListeners();
  }

  void closeDetailSheet() {
    _selectedDetailItem = null;
    notifyListeners();
  }

  void triggerReuseToast(HistoryItem item) {
    _selectedDetailItem = null;
    FeedbackService.mediumImpact();
    _showToast('Opening ${item.type.toolDestinationName}...');
    notifyListeners();
  }

  void _showToast(String message) {
    _toast = ToastMessage(
      id: DateTime.now().microsecondsSinceEpoch,
      message: message,
    );
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }
}
