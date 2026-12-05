import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/security_models.dart';
import '../services/feedback_service.dart';

class SecurityController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_security_v1';

  SecuritySettingsState _settings = SecuritySettingsState.initial();
  bool _isLocked = true;
  GuardedSectionId? _sectionChallenge;
  final Set<GuardedSectionId> _sessionUnlockedSections = {};

  String _enteredPin = '';
  int _failedAttempts = 0;
  String? _pinErrorMessage;
  int _pinErrorSequence = 0;

  int _lockoutRemaining = 0;
  Timer? _lockoutTimer;

  int _autoLockRemaining = 60;
  Timer? _autoLockTimer;

  bool _intruderAlertCaptured = false;

  SecuritySettingsState get settings => _settings;
  bool get isLocked => _isLocked;
  GuardedSectionId? get sectionChallenge => _sectionChallenge;
  Set<GuardedSectionId> get sessionUnlockedSections =>
      Set.unmodifiable(_sessionUnlockedSections);
  String get enteredPin => _enteredPin;
  int get failedAttempts => _failedAttempts;
  String? get pinErrorMessage => _pinErrorMessage;
  int get pinErrorSequence => _pinErrorSequence;
  int get lockoutRemaining => _lockoutRemaining;
  bool get isLockedOut => _lockoutRemaining > 0;
  int get autoLockRemaining => _autoLockRemaining;
  bool get intruderAlertCaptured => _intruderAlertCaptured;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _settings = SecuritySettingsState.decode(raw);
      }
    } catch (_) {
      _settings = SecuritySettingsState.initial();
    }
    _isLocked = _settings.appLockEnabled;
    _autoLockRemaining = _settings.autoLockSeconds;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, _settings.encode());
    } catch (_) {}
  }

  void _addLog({
    required SecurityLogKind kind,
    required String titleEn,
    required String titleHi,
    required String detailEn,
    required String detailHi,
  }) {
    final entry = SecurityLogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: kind,
      titleEn: titleEn,
      titleHi: titleHi,
      detailEn: detailEn,
      detailHi: detailHi,
      timestamp: DateTime.now(),
    );
    final updated = [entry, ..._settings.logs].take(25).toList();
    _settings = _settings.copyWith(logs: updated);
  }

  void toggleLanguage() {
    FeedbackService.selection();
    final next = _settings.language == AppLanguage.en
        ? AppLanguage.hi
        : AppLanguage.en;
    _settings = _settings.copyWith(language: next);
    _persist();
    notifyListeners();
  }

  void lockAppNow({bool simulatedTimeout = false}) {
    FeedbackService.medium();
    _stopAutoLockCountdown();
    _sectionChallenge = null;
    _sessionUnlockedSections.clear();
    _enteredPin = '';
    _pinErrorMessage = null;
    _isLocked = true;
    if (simulatedTimeout) {
      _addLog(
        kind: SecurityLogKind.settingsUpdated,
        titleEn: 'Auto-Lock Timeout Triggered',
        titleHi: 'ऑटो-लॉक टाइमआउट सक्रिय हुआ',
        detailEn: 'Session secured after inactivity window',
        detailHi: 'निष्क्रियता अवधि के बाद सत्र सुरक्षित किया गया',
      );
      _persist();
    }
    notifyListeners();
  }

  void startSectionChallenge(GuardedSectionId id) {
    final isGuarded = _settings.sectionLocks[id] ?? false;
    if (!isGuarded) {
      FeedbackService.selection();
      return;
    }
    if (_sessionUnlockedSections.contains(id)) {
      FeedbackService.selection();
      _sessionUnlockedSections.remove(id);
      notifyListeners();
      return;
    }
    FeedbackService.medium();
    _enteredPin = '';
    _pinErrorMessage = null;
    _sectionChallenge = id;
    notifyListeners();
  }

  void cancelSectionChallenge() {
    FeedbackService.selection();
    _sectionChallenge = null;
    _enteredPin = '';
    _pinErrorMessage = null;
    notifyListeners();
  }

  void enterPinDigit(String digit) {
    if (isLockedOut || _enteredPin.length >= 4) return;
    FeedbackService.tapLight();
    _pinErrorMessage = null;
    _enteredPin += digit;
    notifyListeners();

    if (_enteredPin.length == 4) {
      if (_enteredPin == _settings.pinCode) {
        completeUnlock(AuthMethodType.pin);
      } else {
        _handleFailedPinAttempt();
      }
    }
  }

  void deletePinDigit() {
    if (isLockedOut || _enteredPin.isEmpty) return;
    FeedbackService.selection();
    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    _pinErrorMessage = null;
    notifyListeners();
  }

  void _handleFailedPinAttempt() {
    _failedAttempts += 1;
    _pinErrorSequence += 1;
    _enteredPin = '';
    FeedbackService.error(vibrate: _settings.vibrateOnError);

    if (_failedAttempts >= 3) {
      _startLockout(30);
      if (_settings.intruderSelfieAlert) {
        _intruderAlertCaptured = true;
        _addLog(
          kind: SecurityLogKind.intruderAlert,
          titleEn: 'Intruder Selfie Captured',
          titleHi: 'घुसपैठिया सेल्फी कैप्चर की गई',
          detailEn: '3 consecutive failed PIN attempts detected',
          detailHi: 'लगातार 3 गलत पिन प्रयासों का पता चला',
        );
      } else {
        _addLog(
          kind: SecurityLogKind.lockoutTriggered,
          titleEn: '30s Security Lockout Triggered',
          titleHi: '30 सेकंड का सुरक्षा लॉकआउट सक्रिय',
          detailEn: '3 failed PIN attempts recorded',
          detailHi: '3 गलत पिन प्रयास दर्ज किए गए',
        );
      }
    } else {
      _pinErrorMessage = 'wrong_pin';
      _addLog(
        kind: SecurityLogKind.unlockFailed,
        titleEn: 'Failed PIN Attempt ($_failedAttempts/3)',
        titleHi: 'गलत पिन प्रयास ($_failedAttempts/3)',
        detailEn: 'Incorrect 4-digit passcode entered',
        detailHi: 'गलत 4-अंकीय पासकोड दर्ज किया गया',
      );
    }
    _persist();
    notifyListeners();
  }

  void _startLockout(int seconds) {
    _lockoutTimer?.cancel();
    _lockoutRemaining = seconds;
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockoutRemaining <= 1) {
        timer.cancel();
        _lockoutRemaining = 0;
        _failedAttempts = 0;
        _pinErrorMessage = null;
        notifyListeners();
      } else {
        _lockoutRemaining -= 1;
        notifyListeners();
      }
    });
  }

  void completeUnlock(AuthMethodType method) {
    FeedbackService.success();
    _lockoutTimer?.cancel();
    _lockoutRemaining = 0;
    _failedAttempts = 0;
    _enteredPin = '';
    _pinErrorMessage = null;

    final methodLabelEn = switch (method) {
      AuthMethodType.touchId => 'Touch ID',
      AuthMethodType.faceId => 'Face ID',
      AuthMethodType.pin => '4-Digit PIN',
    };
    final methodLabelHi = switch (method) {
      AuthMethodType.touchId => 'Touch ID',
      AuthMethodType.faceId => 'Face ID',
      AuthMethodType.pin => '4-अंकीय पिन',
    };

    if (_sectionChallenge != null) {
      final target = _sectionChallenge!;
      final info = GuardedSectionInfo.all.firstWhere((e) => e.id == target);
      _sessionUnlockedSections.add(target);
      _sectionChallenge = null;
      _addLog(
        kind: SecurityLogKind.sectionUnlocked,
        titleEn: 'Section Unlocked: ${info.titleEn}',
        titleHi: 'अनुभाग अनलॉक: ${info.titleHi}',
        detailEn: 'Verified via $methodLabelEn',
        detailHi: '$methodLabelHi द्वारा सत्यापित',
      );
    } else {
      _isLocked = false;
      _addLog(
        kind: SecurityLogKind.unlockSuccess,
        titleEn: 'App Unlocked via $methodLabelEn',
        titleHi: '$methodLabelHi द्वारा ऐप अनलॉक किया गया',
        detailEn: 'Sutradhaar session authenticated',
        detailHi: 'सूत्रधार सत्र प्रमाणित',
      );
      _startAutoLockCountdown();
    }

    _persist();
    notifyListeners();
  }

  void resetUserActivityTimer() {
    if (_isLocked || !_settings.appLockEnabled) return;
    _startAutoLockCountdown();
  }

  void _startAutoLockCountdown() {
    _stopAutoLockCountdown();
    final duration = _settings.autoLockSeconds;
    if (!_settings.appLockEnabled || duration <= 0) {
      _autoLockRemaining = duration;
      return;
    }
    _autoLockRemaining = duration;
    _autoLockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isLocked || !_settings.appLockEnabled) {
        timer.cancel();
        return;
      }
      if (_autoLockRemaining <= 1) {
        timer.cancel();
        lockAppNow(simulatedTimeout: true);
      } else {
        _autoLockRemaining -= 1;
        notifyListeners();
      }
    });
  }

  void _stopAutoLockCountdown() {
    _autoLockTimer?.cancel();
    _autoLockTimer = null;
  }

  void setMasterLock(bool enabled) {
    FeedbackService.selection();
    _settings = _settings.copyWith(
      appLockEnabled: enabled,
      touchIdEnabled: enabled ? true : _settings.touchIdEnabled,
      pinFallbackEnabled: enabled ? true : _settings.pinFallbackEnabled,
    );
    _addLog(
      kind: SecurityLogKind.settingsUpdated,
      titleEn: enabled ? 'Master App Lock Enabled' : 'Master App Lock Disabled',
      titleHi: enabled ? 'मास्टर ऐप लॉक चालू किया गया' : 'मास्टर ऐप लॉक बंद किया गया',
      detailEn: enabled
          ? 'Biometric & PIN protection active'
          : 'App startup authentication paused',
      detailHi: enabled
          ? 'बायोमेट्रिक और पिन सुरक्षा सक्रिय'
          : 'ऐप स्टार्टअप प्रमाणीकरण रोका गया',
    );
    if (enabled) {
      _startAutoLockCountdown();
    } else {
      _stopAutoLockCountdown();
    }
    _persist();
    notifyListeners();
  }

  bool setAuthMethod({
    bool? touchId,
    bool? faceId,
    bool? pinFallback,
  }) {
    final nextTouch = touchId ?? _settings.touchIdEnabled;
    final nextFace = faceId ?? _settings.faceIdEnabled;
    final nextPin = pinFallback ?? _settings.pinFallbackEnabled;

    if (_settings.appLockEnabled && !nextTouch && !nextFace && !nextPin) {
      FeedbackService.error(vibrate: _settings.vibrateOnError);
      return false;
    }
    FeedbackService.selection();
    _settings = _settings.copyWith(
      touchIdEnabled: nextTouch,
      faceIdEnabled: nextFace,
      pinFallbackEnabled: nextPin,
    );
    _persist();
    notifyListeners();
    return true;
  }

  void setAutoLockSeconds(int seconds) {
    FeedbackService.selection();
    _settings = _settings.copyWith(autoLockSeconds: seconds);
    final option = AutoLockOption.presets.firstWhere(
      (e) => e.seconds == seconds,
      orElse: () => AutoLockOption.presets[2],
    );
    _addLog(
      kind: SecurityLogKind.settingsUpdated,
      titleEn: 'Auto-Lock Timer: ${option.labelEn}',
      titleHi: 'ऑटो-लॉक टाइमर: ${option.labelHi}',
      detailEn: 'Updated idle timeout threshold',
      detailHi: 'निष्क्रियता समयसीमा अपडेट की गई',
    );
    _startAutoLockCountdown();
    _persist();
    notifyListeners();
  }

  void toggleSectionGuard(GuardedSectionId id, bool enabled) {
    FeedbackService.selection();
    final updated = Map<GuardedSectionId, bool>.from(_settings.sectionLocks);
    updated[id] = enabled;
    if (!enabled) {
      _sessionUnlockedSections.remove(id);
    }
    _settings = _settings.copyWith(sectionLocks: updated);
    _persist();
    notifyListeners();
  }

  void updateStealthSettings({
    bool? maskNotifications,
    bool? blurRecentApps,
    bool? vibrateOnError,
    bool? intruderSelfieAlert,
  }) {
    FeedbackService.selection();
    _settings = _settings.copyWith(
      maskNotifications: maskNotifications ?? _settings.maskNotifications,
      blurRecentApps: blurRecentApps ?? _settings.blurRecentApps,
      vibrateOnError: vibrateOnError ?? _settings.vibrateOnError,
      intruderSelfieAlert: intruderSelfieAlert ?? _settings.intruderSelfieAlert,
    );
    if (intruderSelfieAlert == false) {
      _intruderAlertCaptured = false;
    }
    _persist();
    notifyListeners();
  }

  void dismissIntruderAlert() {
    FeedbackService.selection();
    _intruderAlertCaptured = false;
    notifyListeners();
  }

  void updatePinCode(String newPin, {bool viaRecovery = false}) {
    FeedbackService.success();
    _lockoutTimer?.cancel();
    _lockoutRemaining = 0;
    _failedAttempts = 0;
    _enteredPin = '';
    _pinErrorMessage = null;
    _settings = _settings.copyWith(pinCode: newPin, pinFallbackEnabled: true);
    _addLog(
      kind: SecurityLogKind.pinChanged,
      titleEn: viaRecovery ? 'PIN Reset via OTP' : 'App PIN Updated',
      titleHi: viaRecovery ? 'OTP द्वारा पिन रीसेट किया गया' : 'ऐप पिन अपडेट किया गया',
      detailEn: 'New 4-digit security passcode saved',
      detailHi: 'नया 4-अंकीय सुरक्षा पासकोड सहेजा गया',
    );
    _persist();
    notifyListeners();
  }

  void clearActivityLogs() {
    FeedbackService.selection();
    _settings = _settings.copyWith(logs: []);
    _persist();
    notifyListeners();
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    _autoLockTimer?.cancel();
    super.dispose();
  }
}
