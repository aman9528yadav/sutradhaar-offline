import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/credential.dart';
import '../services/feedback_service.dart';
import '../services/security_engine.dart';
import '../../core/events/sutradhaar_event_bus.dart';

class VaultController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_password_vault_v1';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  bool _initialized = false;

  Future<void> init() async {
    try {
      String? raw;
      try {
        raw = await _secureStorage.read(key: _storageKey);
      } catch (_) {
        raw = null;
      }

      // Migrate legacy plain-text SharedPreferences data once.
      if (raw == null || raw.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final legacy = prefs.getString(_storageKey);
        if (legacy != null && legacy.isNotEmpty) {
          raw = legacy;
          try {
            await _secureStorage.write(key: _storageKey, value: legacy);
            await prefs.remove(_storageKey);
          } catch (_) {}
        }
      }

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final list = decoded
              .whereType<Map<String, dynamic>>()
              .map(Credential.fromJson)
              .toList();
          if (list.isNotEmpty) _credentials = list;
        }
      }
    } catch (_) {}
    _initialized = true;
    _setupEventBusSubscriptions();
    super.notifyListeners();
  }

  StreamSubscription? _qrSub;

  void _setupEventBusSubscriptions() {
    _qrSub?.cancel();
    _qrSub = SutradhaarEventBus.instance.on<QrCodeScannedEvent>().listen((evt) {
      if (evt.qrType == 'wifi' && evt.parsedFields != null) {
        final ssid = evt.parsedFields!['ssid'];
        final pass = evt.parsedFields!['password'] ?? '';
        if (ssid != null && ssid.isNotEmpty) {
          saveCredential(
            title: 'WiFi Network: $ssid',
            username: 'SSID: $ssid',
            password: pass,
            totpSecret: '',
            website: 'wifi://$ssid',
            category: 'Other',
            isFavorite: false,
            notes: 'Auto-saved from QR Hub scan.',
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _qrSub?.cancel();
    _totpTicker?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _saveLocal() async {
    if (!_initialized) return;
    final payload = jsonEncode(_credentials.map((c) => c.toJson()).toList());
    try {
      await _secureStorage.write(key: _storageKey, value: payload);
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_storageKey)) {
        await prefs.remove(_storageKey);
      }
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_storageKey, payload);
      } catch (_) {}
    }
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    unawaited(_saveLocal());
  }

  int _activeTabIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  AuditFilterType? _auditFilter;
  final Map<String, bool> _revealedIds = {};

  late int _nowSeconds;
  Timer? _totpTicker;
  Timer? _toastTimer;

  List<Credential> _credentials = List<Credential>.from(kInitialCredentials);
  ToastMessage? _toast;

  GeneratorMode _genMode = GeneratorMode.chars;
  int _genLength = 16;
  int _wordCount = 4;
  bool _includePhraseNumber = true;
  bool _optUppercase = true;
  bool _optLowercase = true;
  bool _optNumbers = true;
  bool _optSymbols = true;
  late String _generatedPassword;

  VaultController() {
    _nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _generatedPassword = SecurityEngine.generateSecurePassword(
      length: _genLength,
      uppercase: _optUppercase,
      lowercase: _optLowercase,
      numbers: _optNumbers,
      symbols: _optSymbols,
    );

    _totpTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      final int nextSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (nextSec != _nowSeconds) {
        _nowSeconds = nextSec;
        notifyListeners();
      }
    });
  }

  int get activeTabIndex => _activeTabIndex;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  AuditFilterType? get auditFilter => _auditFilter;
  List<Credential> get credentials => List.unmodifiable(_credentials);
  ToastMessage? get toast => _toast;

  int get totpTimeStep => _nowSeconds ~/ 30;
  int get totpRemaining => 30 - (_nowSeconds % 30);

  GeneratorMode get genMode => _genMode;
  int get genLength => _genLength;
  int get wordCount => _wordCount;
  bool get includePhraseNumber => _includePhraseNumber;
  bool get optUppercase => _optUppercase;
  bool get optLowercase => _optLowercase;
  bool get optNumbers => _optNumbers;
  bool get optSymbols => _optSymbols;
  String get generatedPassword => _generatedPassword;

  PasswordStrengthResult get generatedStrength =>
      SecurityEngine.evaluatePasswordStrength(_generatedPassword);

  bool isRevealed(String id) => _revealedIds[id] ?? false;

  Map<String, int> get passwordCounts {
    final Map<String, int> counts = {};
    for (final item in _credentials) {
      counts[item.password] = (counts[item.password] ?? 0) + 1;
    }
    return counts;
  }

  bool isPasswordReused(String password) =>
      (passwordCounts[password] ?? 0) > 1;

  List<Credential> get filteredCredentials {
    final String query = _searchQuery.trim().toLowerCase();
    final counts = passwordCounts;

    final List<Credential> matches = _credentials.where((item) {
      if (_auditFilter != null) {
        final strength = SecurityEngine.evaluatePasswordStrength(item.password);
        if (_auditFilter == AuditFilterType.weak &&
            strength.tier != StrengthTier.weak) {
          return false;
        }
        if (_auditFilter == AuditFilterType.shortOrPin &&
            !strength.isShortOrPin) {
          return false;
        }
        if (_auditFilter == AuditFilterType.reused &&
            (counts[item.password] ?? 0) <= 1) {
          return false;
        }
      } else if (_selectedCategory == 'Favorites') {
        if (!item.isFavorite) return false;
      } else if (_selectedCategory != 'All' &&
          item.category != _selectedCategory) {
        return false;
      }

      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.username.toLowerCase().contains(query) ||
          item.website.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    final List<Credential> favorites =
        matches.where((c) => c.isFavorite).toList();
    final List<Credential> nonFavorites =
        matches.where((c) => !c.isFavorite).toList();
    return [...favorites, ...nonFavorites];
  }

  VaultHealthSummary get vaultHealth {
    final int total = _credentials.length;
    if (total == 0) {
      return const VaultHealthSummary(
        total: 0,
        strongCount: 0,
        weakCount: 0,
        shortOrPinCount: 0,
        reusedCount: 0,
        healthScore: 100,
        statusLabel: 'Empty Vault',
      );
    }

    int strongCount = 0;
    int weakCount = 0;
    int shortOrPinCount = 0;
    int reusedCount = 0;
    final counts = passwordCounts;

    for (final item in _credentials) {
      final strength = SecurityEngine.evaluatePasswordStrength(item.password);
      if (strength.tier == StrengthTier.strong) strongCount += 1;
      if (strength.tier == StrengthTier.weak) weakCount += 1;
      if (strength.isShortOrPin) shortOrPinCount += 1;
      if ((counts[item.password] ?? 0) > 1) reusedCount += 1;
    }

    final int rawScore = (((strongCount * 1.0 +
                        (total - weakCount - strongCount) * 0.55) /
                    total) *
                100 -
            reusedCount * 10 -
            shortOrPinCount * 6)
        .round();
    final int healthScore = max(15, min(100, rawScore));

    final String statusLabel = healthScore >= 80
        ? 'Fortified'
        : healthScore >= 55
            ? 'Needs Attention'
            : 'At Risk';

    return VaultHealthSummary(
      total: total,
      strongCount: strongCount,
      weakCount: weakCount,
      shortOrPinCount: shortOrPinCount,
      reusedCount: reusedCount,
      healthScore: healthScore,
      statusLabel: statusLabel,
    );
  }

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    FeedbackService.selection();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String category) {
    _auditFilter = null;
    _selectedCategory = category;
    FeedbackService.selection();
    notifyListeners();
  }

  void clearAuditFilter() {
    _auditFilter = null;
    FeedbackService.selection();
    notifyListeners();
  }

  void resetAllFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _auditFilter = null;
    FeedbackService.selection();
    notifyListeners();
  }

  void applyAuditDrillDown(AuditFilterType filterType, String label) {
    _auditFilter = filterType;
    _selectedCategory = 'All';
    _searchQuery = '';
    _activeTabIndex = 0;
    FeedbackService.selection();
    triggerToast('Audit Filter: $label', 'Showing matching vault items');
    notifyListeners();
  }

  void toggleRevealPassword(String id) {
    _revealedIds[id] = !(_revealedIds[id] ?? false);
    FeedbackService.selection();
    notifyListeners();
  }

  void toggleFavorite(String id) {
    _credentials = _credentials.map((item) {
      if (item.id != id) return item;
      final bool nextFav = !item.isFavorite;
      triggerToast(
        nextFav ? 'Pinned to Favorites' : 'Unpinned',
        '${item.title} ${nextFav ? 'moved to top' : 'unpinned'}',
      );
      return item.copyWith(isFavorite: nextFav);
    }).toList();
    FeedbackService.selection();
    notifyListeners();
  }

  Future<void> copyToClipboard(String value, String label) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      await FeedbackService.lightTap();
      triggerToast('Copied $label', 'Clipboard auto-clears in 30s');
    } catch (_) {
      triggerToast('Copied $label', 'Ready to paste');
    }
  }

  void saveCredential({
    Credential? existing,
    required String title,
    required String username,
    required String password,
    required String totpSecret,
    required String website,
    required String category,
    required bool isFavorite,
    required String notes,
  }) {
    final String cleanTitle = title.trim();
    final String cleanUser = username.trim();
    final String cleanPassword = password.trim();
    final String cleanTotp = totpSecret.trim().toUpperCase();
    final String cleanWebsite = website.trim();
    final String cleanNotes = notes.trim();

    if (existing != null) {
      final bool passwordChanged = existing.password != cleanPassword;
      final List<PasswordHistoryEntry> nextHistory = passwordChanged
          ? [
              PasswordHistoryEntry(
                password: existing.password,
                changedAt: 'Just now',
              ),
              ...existing.passwordHistory,
            ].take(3).toList()
          : existing.passwordHistory;

      _credentials = _credentials.map((item) {
        if (item.id != existing.id) return item;
        return item.copyWith(
          title: cleanTitle,
          username: cleanUser,
          password: cleanPassword,
          totpSecret: cleanTotp,
          website: cleanWebsite,
          category: category,
          isFavorite: isFavorite,
          notes: cleanNotes,
          passwordHistory: nextHistory,
          updatedAt: 'Just now',
        );
      }).toList();

      FeedbackService.success();
      triggerToast('Credential Updated', '$cleanTitle saved to vault');
    } else {
      final Credential newEntry = Credential(
        id: 'cred-${DateTime.now().millisecondsSinceEpoch}',
        title: cleanTitle,
        username: cleanUser,
        password: cleanPassword,
        totpSecret: cleanTotp,
        website: cleanWebsite,
        category: category,
        isFavorite: isFavorite,
        notes: cleanNotes,
        passwordHistory: const [],
        updatedAt: 'Just now',
      );
      _credentials = [newEntry, ..._credentials];
      _activeTabIndex = 0;
      FeedbackService.success();
      triggerToast('Login Saved', '$cleanTitle added to vault');
    }

    notifyListeners();
  }

  void deleteCredential(Credential entry) {
    _credentials = _credentials.where((item) => item.id != entry.id).toList();
    _revealedIds.remove(entry.id);
    FeedbackService.warning();
    triggerToast('Credential Deleted', '${entry.title} removed from vault');
    notifyListeners();
  }

  void switchGeneratorMode(GeneratorMode nextMode) {
    _genMode = nextMode;
    if (nextMode == GeneratorMode.pin) {
      _genLength = 4;
      _optUppercase = false;
      _optLowercase = false;
      _optNumbers = true;
      _optSymbols = false;
    } else if (nextMode == GeneratorMode.chars) {
      if (!_optUppercase && !_optLowercase && !_optSymbols) {
        _optUppercase = true;
        _optLowercase = true;
        _optNumbers = true;
        _optSymbols = true;
      }
      if (_genLength < 8) {
        _genLength = 16;
      }
    }
    FeedbackService.selection();
    regenerateSecret(haptic: false);
  }

  void setGeneratorLength(int nextLength) {
    final int clamped = nextLength.clamp(4, 32);
    if (_genLength == clamped) return;
    _genLength = clamped;
    FeedbackService.selection();
    regenerateSecret(haptic: false);
  }

  void stepGeneratorLength(int delta) {
    setGeneratorLength(_genLength + delta);
  }

  void toggleCharOption(String key) {
    switch (key) {
      case 'uppercase':
        _optUppercase = !_optUppercase;
        break;
      case 'lowercase':
        _optLowercase = !_optLowercase;
        break;
      case 'numbers':
        _optNumbers = !_optNumbers;
        break;
      case 'symbols':
        _optSymbols = !_optSymbols;
        break;
    }
    FeedbackService.selection();
    regenerateSecret(haptic: false);
  }

  void setWordCount(int nextCount) {
    final int clamped = nextCount.clamp(3, 6);
    if (_wordCount == clamped) return;
    _wordCount = clamped;
    FeedbackService.selection();
    regenerateSecret(haptic: false);
  }

  void toggleIncludePhraseNumber() {
    _includePhraseNumber = !_includePhraseNumber;
    FeedbackService.selection();
    regenerateSecret(haptic: false);
  }

  void regenerateSecret({bool haptic = true}) {
    if (haptic) FeedbackService.lightTap();

    if (_genMode == GeneratorMode.pin) {
      _generatedPassword = SecurityEngine.generateSecurePassword(
        length: 4,
        uppercase: false,
        lowercase: false,
        numbers: true,
        symbols: false,
      );
    } else if (_genMode == GeneratorMode.passphrase) {
      _generatedPassword = SecurityEngine.generatePassphrase(
        wordCount: _wordCount,
        includeNumber: _includePhraseNumber,
      );
    } else {
      _generatedPassword = SecurityEngine.generateSecurePassword(
        length: _genLength,
        uppercase: _optUppercase,
        lowercase: _optLowercase,
        numbers: _optNumbers,
        symbols: _optSymbols,
      );
    }
    notifyListeners();
  }

  void triggerToast(String message, [String subtext = '']) {
    _toast = ToastMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      message: message,
      subtext: subtext,
    );
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      _toast = null;
      notifyListeners();
    });
    notifyListeners();
  }
}
