import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';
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

  HistoryController() {
    loadRealHistory();
  }

  Future<void> loadRealHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<HistoryItem> loaded = [];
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
      // 2. Converter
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
      // 3. Date Calc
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
      // 4. QR Hub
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
      // 5. Timer & Stopwatch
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
      if (loaded.isNotEmpty) {
        _items = loaded;
        notifyListeners();
      }
    } catch (_) {}
  }

  bool get isDark => _isDark;
  AppThemeTokens get tokens =>
      _isDark ? AppThemeTokens.dark : AppThemeTokens.light;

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
    _showToast('Loaded into ${item.type.toolDestinationName}');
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

  @override
  void dispose() {
    _toastTimer?.cancel();
    _copiedResetTimer?.cancel();
    super.dispose();
  }
}
