import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/mandi_seed_data.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../models/mandi_models.dart';
import '../services/feedback_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/mandi_formatters.dart';

enum MainNavTab { mandi, compare, weigh, galla }

class MandiAppController extends ChangeNotifier {
  final StorageService _storage;

  MainNavTab _activeTab = MainNavTab.mandi;
  AppThemeMode _themeMode = AppThemeMode.light;
  bool _isOfflineMode = false;
  String _selectedState = 'उत्तर प्रदेश';
  String _selectedDistrict = 'मैनपुरी';
  String _selectedSubMandi = 'सभी मंडियाँ';
  String _selectedDate = getCurrentLocalIsoDate();
  String _priceUnit = 'Qtl';

  DateTime _liveNow = DateTime.now();
  String _lastSyncedAt = formatLiveHeaderStamp(DateTime.now());
  bool _isRefreshing = false;
  StatusBannerMessage? _statusBanner;
  WeighPrefillData? _weighPrefill;

  List<MandiRateRecord> _mandiRates = [];
  List<String> _favoriteKeys = [];
  Map<String, int> _targetAlerts = {};
  List<LocalBuyer> _localBuyers = [];

  String _gallaOpeningCash = '0';
  String _gallaCountedNotesCash = '0';
  List<GallaEntry> _gallaEntries = [];

  Timer? _clockTimer;
  Timer? _autoSyncTimer;

  MandiAppController(this._storage) {
    _hydrateFromStorage();
    _startTimers();
    fetchLiveMandiRates();
  }

  MainNavTab get activeTab => _activeTab;
  AppThemeMode get themeMode => _themeMode;
  AppThemeTokens get ui => AppThemeTokens.of(_themeMode);
  bool get isDarkEmerald => _themeMode == AppThemeMode.darkEmerald;
  bool get isOfflineMode => _isOfflineMode;
  String get selectedState => _selectedState;
  String get selectedDistrict => _selectedDistrict;
  String get selectedSubMandi => _selectedSubMandi;
  String get selectedDate => _selectedDate;
  String get priceUnit => _priceUnit;
  DateTime get liveNow => _liveNow;
  String get liveHeaderTimestamp => formatLiveHeaderStamp(_liveNow);
  String get lastSyncedAt => _lastSyncedAt;
  bool get isRefreshing => _isRefreshing;
  StatusBannerMessage? get statusBanner => _statusBanner;
  WeighPrefillData? get weighPrefill => _weighPrefill;
  List<MandiRateRecord> get mandiRates => _mandiRates;
  List<String> get favoriteKeys => _favoriteKeys;
  Map<String, int> get targetAlerts => _targetAlerts;
  List<LocalBuyer> get localBuyers => _localBuyers;

  String get gallaOpeningCash => _gallaOpeningCash;
  String get gallaCountedNotesCash => _gallaCountedNotesCash;
  List<GallaEntry> get gallaEntries => _gallaEntries;

  List<String> get availableDistricts =>
      kStateDistricts[_selectedState]?.districts ?? const ['मैनपुरी'];

  List<String> get availableSubMandis {
    final yards = kStateDistricts[_selectedState]?.subMandis[_selectedDistrict] ??
        ['$_selectedDistrict मुख्य मंडी'];
    return ['सभी मंडियाँ', ...yards];
  }

  void _hydrateFromStorage() {
    final savedState = _storage.readMap(StorageKeys.state);
    if (savedState != null) {
      final tabName = savedState['activeTab']?.toString();
      _activeTab = MainNavTab.values.firstWhere(
        (t) => t.name == tabName,
        orElse: () => MainNavTab.mandi,
      );
      _themeMode = savedState['themeMode'] == 'darkEmerald'
          ? AppThemeMode.darkEmerald
          : AppThemeMode.light;
      _isOfflineMode = savedState['isOfflineMode'] == true;
      final st = savedState['selectedState']?.toString();
      if (st != null && kStateDistricts.containsKey(st)) {
        _selectedState = st;
      }
      final dist = savedState['selectedDistrict']?.toString();
      if (dist != null && availableDistricts.contains(dist)) {
        _selectedDistrict = dist;
      } else {
        _selectedDistrict = availableDistricts.first;
      }
      _selectedSubMandi =
          savedState['selectedSubMandi']?.toString() ?? 'सभी मंडियाँ';
      _selectedDate =
          resolveLatestAvailableIsoDate(savedState['selectedDate']?.toString());
      _priceUnit = savedState['priceUnit'] == 'kg' ? 'kg' : 'Qtl';
      final savedSync = savedState['lastSyncedAt']?.toString();
      if (savedSync != null && savedSync.isNotEmpty) {
        _lastSyncedAt = savedSync;
      }
    }

    final initialDate = resolveLatestAvailableIsoDate(_selectedDate);
    _selectedDate = initialDate;
    final baseline = buildDistrictMandiRecords(initialDate);
    final cached = _storage.readMap(StorageKeys.cache);
    final cachedList = cached?['records'];
    if (cachedList is List && cachedList.isNotEmpty) {
      final parsedCache = cachedList
          .whereType<Map<String, dynamic>>()
          .map(MandiRateRecord.fromJson)
          .toList();
      _mandiRates = parsedCache.isNotEmpty
          ? mergeLiveWithBaseline(parsedCache, baseline, initialDate)
          : baseline;
    } else {
      _mandiRates = baseline;
    }

    final savedFavs = _storage.readList(StorageKeys.favs);
    if (savedFavs != null) {
      _favoriteKeys = savedFavs.map((e) => e.toString()).toList();
    }

    final savedAlerts = _storage.readMap(StorageKeys.alerts);
    if (savedAlerts != null) {
      _targetAlerts = savedAlerts.map(
        (k, v) => MapEntry(k, (v as num?)?.round() ?? 0),
      );
    }

    final savedBuyers = _storage.readList(StorageKeys.buyers);
    if (savedBuyers != null) {
      _localBuyers = savedBuyers
          .whereType<Map<String, dynamic>>()
          .map(LocalBuyer.fromJson)
          .toList();
    }

    final savedGalla = _storage.readMap(StorageKeys.galla);
    if (savedGalla != null) {
      _gallaOpeningCash = savedGalla['openingCash']?.toString() ?? '2000';
      _gallaCountedNotesCash =
          savedGalla['countedNotesCash']?.toString() ?? '6850';
      final rawEntries = savedGalla['entries'];
      if (rawEntries is List) {
        _gallaEntries = rawEntries
            .whereType<Map<String, dynamic>>()
            .map(GallaEntry.fromJson)
            .toList();
      }
    }
  }

  void _startTimers() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final prevIso = getCurrentLocalIsoDate(_liveNow);
      final nextNow = DateTime.now();
      final nextIso = getCurrentLocalIsoDate(nextNow);
      _liveNow = nextNow;
      if (nextIso != prevIso && _selectedDate == prevIso) {
        _selectedDate = nextIso;
        _persistAppState();
      }
      notifyListeners();
    });

    _autoSyncTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (_isOfflineMode) return;
      final autoLatestIso = resolveLatestAvailableIsoDate(_selectedDate);
      fetchLiveMandiRates(overrideDateIso: autoLatestIso);
    });
  }

  void _persistAppState() {
    _storage.writeJson(StorageKeys.state, {
      'activeTab': _activeTab.name,
      'themeMode':
          _themeMode == AppThemeMode.darkEmerald ? 'darkEmerald' : 'light',
      'isOfflineMode': _isOfflineMode,
      'selectedState': _selectedState,
      'selectedDistrict': _selectedDistrict,
      'selectedSubMandi': _selectedSubMandi,
      'selectedDate': _selectedDate,
      'priceUnit': _priceUnit,
      'lastSyncedAt': _lastSyncedAt,
    });
  }

  void _persistGalla() {
    _storage.writeJson(StorageKeys.galla, {
      'openingCash': _gallaOpeningCash,
      'countedNotesCash': _gallaCountedNotesCash,
      'entries': _gallaEntries.map((e) => e.toJson()).toList(),
    });
  }

  void setActiveTab(MainNavTab tab) {
    if (_activeTab == tab) return;
    FeedbackService.selection();
    _activeTab = tab;
    _persistAppState();
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    _themeMode = dark ? AppThemeMode.darkEmerald : AppThemeMode.light;
    notifyListeners();
  }

  void toggleThemeMode() {
    FeedbackService.lightTap();
    _themeMode = _themeMode == AppThemeMode.darkEmerald
        ? AppThemeMode.light
        : AppThemeMode.darkEmerald;
    _persistAppState();
    notifyListeners();
  }

  void toggleOfflineMode() {
    FeedbackService.mediumTap();
    _isOfflineMode = !_isOfflineMode;
    _persistAppState();
    notifyListeners();
    fetchLiveMandiRates();
  }

  void setStateSelection(String nextState) {
    if (_selectedState == nextState) return;
    FeedbackService.selection();
    _selectedState = nextState;
    final nextDistricts = kStateDistricts[nextState]?.districts ?? const [];
    _selectedDistrict = nextDistricts.isNotEmpty ? nextDistricts.first : '';
    _selectedSubMandi = 'सभी मंडियाँ';
    _persistAppState();
    notifyListeners();
    fetchLiveMandiRates();
  }

  void setDistrictSelection(String nextDistrict, {bool fetchRates = true}) {
    if (_selectedDistrict == nextDistrict) return;
    FeedbackService.selection();
    _selectedDistrict = nextDistrict;
    _selectedSubMandi = 'सभी मंडियाँ';
    _persistAppState();
    notifyListeners();
    if (fetchRates) {
      fetchLiveMandiRates();
    }
  }

  void setSubMandiSelection(String nextSubMandi) {
    if (_selectedSubMandi == nextSubMandi) return;
    FeedbackService.selection();
    _selectedSubMandi = nextSubMandi;
    _persistAppState();
    notifyListeners();
  }

  void setDateSelection(String nextDateIso) {
    final resolved = resolveLatestAvailableIsoDate(nextDateIso);
    FeedbackService.selection();
    _selectedDate = resolved;
    _persistAppState();
    notifyListeners();
    fetchLiveMandiRates(overrideDateIso: resolved);
  }

  void togglePriceUnit() {
    FeedbackService.lightTap();
    _priceUnit = _priceUnit == 'Qtl' ? 'kg' : 'Qtl';
    _persistAppState();
    notifyListeners();
  }

  void dismissBanner() {
    FeedbackService.selection();
    _statusBanner = null;
    notifyListeners();
  }

  void toggleFavorite(String cropName, String varietyName) {
    FeedbackService.lightTap();
    final key = '$cropName::$varietyName';
    if (_favoriteKeys.contains(key)) {
      _favoriteKeys = _favoriteKeys.where((item) => item != key).toList();
    } else {
      _favoriteKeys = [..._favoriteKeys, key];
    }
    _storage.writeJson(StorageKeys.favs, _favoriteKeys);
    notifyListeners();
  }

  void setTargetAlert(String cropName, String varietyName, int targetQtlValue) {
    FeedbackService.success();
    final key = '$cropName::$varietyName';
    final next = Map<String, int>.from(_targetAlerts);
    if (targetQtlValue <= 0) {
      next.remove(key);
    } else {
      next[key] = targetQtlValue;
    }
    _targetAlerts = next;
    _storage.writeJson(StorageKeys.alerts, _targetAlerts);
    notifyListeners();
  }

  void addLocalBuyer({
    required String name,
    required String phone,
    required String cropFocus,
    required String district,
    required String subMandi,
  }) {
    if (name.trim().isEmpty || phone.trim().isEmpty) return;
    FeedbackService.success();
    final entry = LocalBuyer(
      id: 'buyer-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      cropFocus: cropFocus.trim().isEmpty ? 'सभी फ़सलें' : cropFocus.trim(),
      district: district,
      subMandi: subMandi,
    );
    _localBuyers = [entry, ..._localBuyers];
    _storage.writeJson(
      StorageKeys.buyers,
      _localBuyers.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }

  void deleteLocalBuyer(String buyerId) {
    FeedbackService.warning();
    _localBuyers = _localBuyers.where((b) => b.id != buyerId).toList();
    _storage.writeJson(
      StorageKeys.buyers,
      _localBuyers.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }

  void openWeighWithRate(MandiRateRecord rateItem) {
    FeedbackService.mediumTap();
    final perKg = double.parse((rateItem.modalPrice / 100.0).toStringAsFixed(2));
    _weighPrefill = WeighPrefillData(
      cropName: '${rateItem.commodity} (${rateItem.variety})',
      marketName: rateItem.market,
      ratePerKg: perKg == perKg.roundToDouble()
          ? perKg.round().toString()
          : perKg.toString(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _activeTab = MainNavTab.weigh;
    _persistAppState();
    notifyListeners();
  }

  void clearWeighPrefill() {
    _weighPrefill = null;
  }

  void updateGallaOpeningCash(String val) {
    _gallaOpeningCash = val;
    _persistGalla();
    notifyListeners();
  }

  void updateGallaCountedNotesCash(String val) {
    _gallaCountedNotesCash = val;
    _persistGalla();
    notifyListeners();
  }

  void addGallaEntry({
    required String type,
    required double amount,
    required String note,
  }) {
    if (amount <= 0) return;
    FeedbackService.success();
    final newItem = GallaEntry(
      id: 'g-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      note: note.trim().isEmpty
          ? (type == 'in' ? 'गल्ला आवक एंट्री' : 'गल्ला खर्च एंट्री')
          : note.trim(),
      mode: 'नकद',
    );
    _gallaEntries = [newItem, ..._gallaEntries];
    _persistGalla();
    notifyListeners();
  }

  void closeAndPostGallaShift() {
    double cashIn = 0;
    double cashOut = 0;
    for (final e in _gallaEntries) {
      if (e.type == 'in') {
        cashIn += e.amount;
      } else {
        cashOut += e.amount;
      }
    }
    final net = cashIn - cashOut;
    FeedbackService.success();
    SutradhaarEventBus.instance.emit(
      MandiGallaShiftClosedEvent(
        shiftId: 'shift-${DateTime.now().millisecondsSinceEpoch}',
        totalCashCollected: cashIn,
        totalExpenses: cashOut,
        netShiftBalance: net,
      ),
    );
    resetGallaShift();
  }

  void resetGallaShift() {
    FeedbackService.warning();
    _gallaEntries = [];
    _gallaOpeningCash = '0';
    _gallaCountedNotesCash = '0';
    _persistGalla();
    notifyListeners();
  }

  Future<void> refreshNow() async {
    FeedbackService.mediumTap();
    final latestIso = resolveLatestAvailableIsoDate(_selectedDate);
    _selectedDate = latestIso;
    _persistAppState();
    await fetchLiveMandiRates(overrideDateIso: latestIso);
  }

  Future<void> fetchLiveMandiRates({String? overrideDateIso}) async {
    final latestIso = resolveLatestAvailableIsoDate(overrideDateIso ?? _selectedDate);
    final dateBaseline = buildDistrictMandiRecords(latestIso);

    if (_isOfflineMode) {
      final cached = _storage.readMap(StorageKeys.cache);
      final cachedList = cached?['records'];
      if (cachedList is List && cachedList.isNotEmpty) {
        final parsed = cachedList
            .whereType<Map<String, dynamic>>()
            .map(MandiRateRecord.fromJson)
            .toList();
        _mandiRates = mergeLiveWithBaseline(parsed, dateBaseline, latestIso);
        _lastSyncedAt = cached?['syncedAt']?.toString() ?? _lastSyncedAt;
        _statusBanner = StatusBannerMessage(
          type: 'offline',
          text:
              'ऑफ़लाइन मोड सक्रिय: ${formatIsoToDisplayDate(latestIso)} ($latestIso) का सहेजा गया स्थानीय मंडी डेटा दिख रहा है।',
        );
      } else {
        _mandiRates = dateBaseline;
        _statusBanner = StatusBannerMessage(
          type: 'offline',
          text:
              'ऑफ़लाइन मोड सक्रिय: ${formatIsoToDisplayDate(latestIso)} के स्थानीय मंडी भाव उपलब्ध हैं।',
        );
      }
      notifyListeners();
      return;
    }

    _isRefreshing = true;
    _statusBanner = null;
    notifyListeners();

    try {
      final uri = Uri.parse(kApiBaseUrl).replace(
        queryParameters: {
          'state': _selectedState,
          'district': _selectedDistrict,
          'date': latestIso,
          'limit': '100',
        },
      );
      final response =
          await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      final normalized =
          normalizeApiRecords(decoded, _selectedState, latestIso);

      String newestApiIso = latestIso;
      for (final row in normalized) {
        if (row.arrivalIsoDate.compareTo(newestApiIso) > 0) {
          newestApiIso = row.arrivalIsoDate;
        }
      }

      final activeIso =
          newestApiIso.compareTo(latestIso) > 0 ? newestApiIso : latestIso;
      if (activeIso != _selectedDate) {
        _selectedDate = activeIso;
      }

      final activeBaseline = buildDistrictMandiRecords(activeIso);
      final merged = normalized.isNotEmpty
          ? mergeLiveWithBaseline(normalized, activeBaseline, activeIso)
          : activeBaseline;

      final syncLabel =
          '${formatIsoToDisplayDate(activeIso)} • ${formatCurrentDisplayTime()}';

      _mandiRates = merged;
      _lastSyncedAt = syncLabel;
      _persistAppState();
      await _storage.writeJson(StorageKeys.cache, {
        'records': merged.map((e) => e.toJson()).toList(),
        'syncedAt': syncLabel,
        'dateIso': activeIso,
      });

      _statusBanner = StatusBannerMessage(
        type: 'live',
        text:
            '$_selectedState (${formatIsoToDisplayDate(activeIso)}) के ताज़ा मंडी भाव अपडेट हुए (${merged.length} भाव उपलब्ध)।',
      );
    } catch (_) {
      final cached = _storage.readMap(StorageKeys.cache);
      final cachedList = cached?['records'];
      if (cachedList is List && cachedList.isNotEmpty) {
        final parsed = cachedList
            .whereType<Map<String, dynamic>>()
            .map(MandiRateRecord.fromJson)
            .toList();
        _mandiRates = mergeLiveWithBaseline(parsed, dateBaseline, latestIso);
        _lastSyncedAt = cached?['syncedAt']?.toString() ?? _lastSyncedAt;
        _statusBanner = StatusBannerMessage(
          type: 'cached',
          text:
              'लाइव सर्वर उपलब्ध नहीं — ${formatIsoToDisplayDate(latestIso)} का सहेजा गया डेटा दिखाया जा रहा है।',
        );
      } else {
        _mandiRates = dateBaseline;
        _statusBanner = StatusBannerMessage(
          type: 'cached',
          text:
              'लाइव सर्वर उपलब्ध नहीं — ${formatIsoToDisplayDate(latestIso)} के स्थानीय मंडी भाव सक्रिय हैं।',
        );
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _autoSyncTimer?.cancel();
    super.dispose();
  }
}
