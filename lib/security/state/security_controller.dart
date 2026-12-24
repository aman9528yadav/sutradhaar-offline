import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/security_models.dart';
import '../services/local_biometric_service.dart';
import '../services/feedback_service.dart';
import '../services/pin_crypto_store.dart';
import '../services/screen_privacy_service.dart';

class SecurityController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_security_v1';
  static final SecurityController instance = SecurityController(isSingleton: true);

  final bool _isSingleton;
  final SecurePinStore _pinStore;
  final BiometricAuthService _biometricService;
  final ScreenPrivacyService _screenPrivacyService;
  Future<void>? _initFuture;

  SecurityController({
    bool isSingleton = false,
    SecurePinStore? pinStore,
    BiometricAuthService? biometricService,
    ScreenPrivacyService? screenPrivacyService,
  })  : _isSingleton = isSingleton,
        _pinStore = pinStore ?? FlutterSecurePinStore(),
        _biometricService = biometricService ?? LocalBiometricAuthService(),
        _screenPrivacyService =
            screenPrivacyService ?? MethodChannelScreenPrivacyService();

  SecuritySettingsState _settings = SecuritySettingsState.initial();
  PinHashRecord? _pinRecord;
  bool _isLocked = false;
  GuardedSectionId? _sectionChallenge;
  final Set<GuardedSectionId> _sessionUnlockedSections = {};

  String _enteredPin = '';
  int _failedAttempts = 0;
  String? _pinErrorMessage;
  int _pinErrorSequence = 0;
  String? _biometricErrorKey;
  bool _isAuthenticatingBiometric = false;

  int _lockoutRemaining = 0;
  Timer? _lockoutTimer;

  int _autoLockRemaining = 60;
  Timer? _autoLockTimer;
  DateTime? _pausedAt;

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
  String? get biometricErrorKey => _biometricErrorKey;
  bool get isAuthenticatingBiometric => _isAuthenticatingBiometric;
  int get lockoutRemaining => _lockoutRemaining;
  bool get isLockedOut => _lockoutRemaining > 0;
  int get autoLockRemaining => _autoLockRemaining;
  bool get intruderAlertCaptured => _intruderAlertCaptured;

  bool get hasAuthMethod =>
      (_settings.pinFallbackEnabled && _settings.pinIsSet) ||
      _settings.touchIdEnabled ||
      _settings.faceIdEnabled;

  bool isSectionLocked(GuardedSectionId id) =>
      (_settings.sectionLocks[id] ?? false) && hasAuthMethod;

  bool verifyPin(String candidate) {
    if (candidate.length != 4 || _pinRecord == null) return false;
    return PinSecurityService.verifyPin(
      candidate,
      salt: _pinRecord!.salt,
      hash: _pinRecord!.hash,
    );
  }

  Future<bool> isBiometricHardwareAvailable() {
    return _biometricService.isBiometricAvailable();
  }

  Future<bool> isDeviceCredentialAvailable() {
    return _biometricService.isDeviceCredentialAvailable();
  }

  Future<BiometricAuthResult> verifyDeviceCredentialForPinReset({
    required String localizedReason,
  }) {
    return _biometricService.authenticateWithDeviceCredential(
      localizedReason: localizedReason,
    );
  }

  Future<void> initialize() {
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    String? raw;
    try {
      final prefs = await SharedPreferences.getInstance();
      raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _settings = SecuritySettingsState.decode(raw);
      }
    } catch (_) {
      _settings = SecuritySettingsState.initial();
    }

    // One-time migration: hash legacy plaintext PIN from SharedPreferences into
    // flutter_secure_storage and strip the plaintext pinCode key immediately.
    if (raw != null && raw.isNotEmpty) {
      final legacyPin = SecuritySettingsState.extractLegacyPin(raw);
      if (legacyPin != null) {
        final migrated = PinSecurityService.createRecord(legacyPin);
        _pinRecord = migrated;
        await _pinStore.write(migrated);
        _settings = _settings.copyWith(pinIsSet: true);
        await _persist();
      }
    }

    _pinRecord ??= await _pinStore.read();
    final hasValidPinRecord = _pinRecord != null &&
        _pinRecord!.hash.isNotEmpty &&
        _pinRecord!.salt.isNotEmpty;
    if (_settings.pinIsSet != hasValidPinRecord) {
      _settings = _settings.copyWith(pinIsSet: hasValidPinRecord);
    }

    _isLocked = _settings.appLockEnabled && hasAuthMethod;
    _autoLockRemaining = _settings.autoLockSeconds;
    unawaited(_screenPrivacyService.setSecureFlag(_settings.blurRecentApps));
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
    _settings = _settings.copyWith(language: AppLanguage.en);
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

  void lockAllSectionsNow({bool simulatedTimeout = false}) {
    _stopAutoLockCountdown();
    _sectionChallenge = null;
    _sessionUnlockedSections.clear();
    _enteredPin = '';
    _pinErrorMessage = null;
    if (simulatedTimeout) {
      _addLog(
        kind: SecurityLogKind.settingsUpdated,
        titleEn: 'Tool Auto-Lock Triggered',
        titleHi: 'टूल ऑटो-लॉक सक्रिय हुआ',
        detailEn: 'Locked tools secured after inactivity window',
        detailHi: 'निष्क्रियता अवधि के बाद लॉक किए गए टूल सुरक्षित किए गए',
      );
      _persist();
    }
    notifyListeners();
  }

  void relockSectionOnExit(GuardedSectionId id) {
    if (_settings.autoLockSeconds == 0) {
      _sessionUnlockedSections.remove(id);
    }
    clearSectionChallengeIfMatch(id);
  }

  void onAppPaused() {
    _pausedAt = DateTime.now();
    if (_settings.autoLockSeconds == 0) {
      final hadUnlockedSections = _sessionUnlockedSections.isNotEmpty;
      _sessionUnlockedSections.clear();
      if (_settings.appLockEnabled && hasAuthMethod) {
        lockAppNow();
      } else if (hadUnlockedSections) {
        notifyListeners();
      }
    }
  }

  void onAppResumed() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    final duration = _settings.autoLockSeconds;
    if (pausedAt != null && duration > 0) {
      final elapsed = DateTime.now().difference(pausedAt).inSeconds;
      if (elapsed >= duration) {
        if (_settings.appLockEnabled && hasAuthMethod) {
          lockAppNow(simulatedTimeout: true);
        } else if (_sessionUnlockedSections.isNotEmpty) {
          lockAllSectionsNow(simulatedTimeout: true);
        }
        return;
      }
    }
    resetUserActivityTimer();
  }

  void prepareSectionChallenge(GuardedSectionId id) {
    if (!isSectionLocked(id) || _sessionUnlockedSections.contains(id)) {
      return;
    }
    _enteredPin = '';
    _pinErrorMessage = null;
    _biometricErrorKey = null;
    _sectionChallenge = id;
  }

  void clearSectionChallengeIfMatch(GuardedSectionId id) {
    if (_sectionChallenge == id) {
      _sectionChallenge = null;
      _enteredPin = '';
      _pinErrorMessage = null;
      _biometricErrorKey = null;
    }
  }

  void clearSectionChallengeSilently() {
    _sectionChallenge = null;
    _enteredPin = '';
    _pinErrorMessage = null;
    _biometricErrorKey = null;
  }

  void clearBiometricError() {
    if (_biometricErrorKey == null) return;
    _biometricErrorKey = null;
    notifyListeners();
  }

  void startSectionChallenge(GuardedSectionId id) {
    if (!isSectionLocked(id) || _sessionUnlockedSections.contains(id)) {
      return;
    }
    FeedbackService.medium();
    _enteredPin = '';
    _pinErrorMessage = null;
    _biometricErrorKey = null;
    _sectionChallenge = id;
    notifyListeners();
  }

  void cancelSectionChallenge() {
    if (_sectionChallenge == null &&
        _enteredPin.isEmpty &&
        _pinErrorMessage == null &&
        _biometricErrorKey == null) {
      return;
    }
    FeedbackService.selection();
    _sectionChallenge = null;
    _enteredPin = '';
    _pinErrorMessage = null;
    _biometricErrorKey = null;
    notifyListeners();
  }

  Future<BiometricAuthResult> authenticateWithBiometrics(
    AuthMethodType method, {
    required String localizedReason,
  }) async {
    if (isLockedOut) {
      _biometricErrorKey = 'biometric_locked_out';
      notifyListeners();
      return const BiometricAuthResult(
        outcome: BiometricOutcome.lockedOut,
        errorKey: 'biometric_locked_out',
      );
    }

    _isAuthenticatingBiometric = true;
    _biometricErrorKey = null;
    notifyListeners();

    final result = await _biometricService.authenticate(
      localizedReason: localizedReason,
      biometricOnly: true,
    );

    _isAuthenticatingBiometric = false;

    if (result.isSuccess) {
      completeUnlock(method);
      return result;
    }

    if (result.outcome == BiometricOutcome.failed) {
      _handleFailedBiometricAttempt();
    } else if (result.outcome == BiometricOutcome.cancelled) {
      FeedbackService.selection();
    } else {
      FeedbackService.error(vibrate: _settings.vibrateOnError);
    }

    _biometricErrorKey = result.errorKey;
    notifyListeners();
    return result;
  }

  void _handleFailedBiometricAttempt() {
    _failedAttempts += 1;
    FeedbackService.error(vibrate: _settings.vibrateOnError);
    if (_failedAttempts >= 3) {
      _startLockout(30);
      _addLog(
        kind: SecurityLogKind.lockoutTriggered,
        titleEn: '30s Biometric Lockout Triggered',
        titleHi: '30 सेकंड का बायोमेट्रिक लॉकआउट सक्रिय',
        detailEn: '3 failed biometric attempts recorded',
        detailHi: '3 गलत बायोमेट्रिक प्रयास दर्ज किए गए',
      );
    } else {
      _addLog(
        kind: SecurityLogKind.unlockFailed,
        titleEn: 'Failed Biometric Attempt ($_failedAttempts/3)',
        titleHi: 'गलत बायोमेट्रिक प्रयास ($_failedAttempts/3)',
        detailEn: 'Biometric verification did not match',
        detailHi: 'बायोमेट्रिक पहचान मेल नहीं खाई',
      );
    }
    _persist();
  }

  void enterPinDigit(String digit) {
    if (isLockedOut || _enteredPin.length >= 4) return;
    FeedbackService.tapLight();
    _pinErrorMessage = null;
    _biometricErrorKey = null;
    _enteredPin += digit;
    notifyListeners();

    if (_enteredPin.length == 4) {
      if (verifyPin(_enteredPin)) {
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
    _biometricErrorKey = null;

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

    if (!_isLocked && _sectionChallenge != null) {
      final target = _sectionChallenge!;
      final matching =
          GuardedSectionInfo.all.where((e) => e.id == target).toList();
      final titleEn = matching.isNotEmpty ? matching.first.titleEn : target.name;
      final titleHi = matching.isNotEmpty ? matching.first.titleHi : target.name;
      _sessionUnlockedSections.add(target);
      _sectionChallenge = null;
      _addLog(
        kind: SecurityLogKind.sectionUnlocked,
        titleEn: 'Section Unlocked: $titleEn',
        titleHi: 'अनुभाग अनलॉक: $titleHi',
        detailEn: 'Verified via $methodLabelEn',
        detailHi: '$methodLabelHi द्वारा सत्यापित',
      );
      _startAutoLockCountdown();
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

  bool get _shouldRunAutoLockTimer =>
      !_isLocked &&
      _settings.autoLockSeconds > 0 &&
      ((_settings.appLockEnabled && hasAuthMethod) ||
          _sessionUnlockedSections.isNotEmpty);

  void resetUserActivityTimer() {
    if (!_shouldRunAutoLockTimer) return;
    _startAutoLockCountdown();
  }

  void _startAutoLockCountdown() {
    _stopAutoLockCountdown();
    final duration = _settings.autoLockSeconds;
    if (!_shouldRunAutoLockTimer) {
      _autoLockRemaining = duration;
      return;
    }
    _autoLockRemaining = duration;
    _autoLockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_shouldRunAutoLockTimer) {
        timer.cancel();
        return;
      }
      if (_autoLockRemaining <= 1) {
        timer.cancel();
        if (_settings.appLockEnabled && hasAuthMethod) {
          lockAppNow(simulatedTimeout: true);
        } else {
          lockAllSectionsNow(simulatedTimeout: true);
        }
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
      pinFallbackEnabled:
          enabled && !_settings.touchIdEnabled && !_settings.faceIdEnabled
              ? true
              : _settings.pinFallbackEnabled,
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
    if (seconds == 0) {
      _sessionUnlockedSections.clear();
    }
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
    final previousBlur = _settings.blurRecentApps;
    _settings = _settings.copyWith(
      maskNotifications: maskNotifications ?? _settings.maskNotifications,
      blurRecentApps: blurRecentApps ?? _settings.blurRecentApps,
      vibrateOnError: vibrateOnError ?? _settings.vibrateOnError,
      intruderSelfieAlert: intruderSelfieAlert ?? _settings.intruderSelfieAlert,
    );
    if (intruderSelfieAlert == false) {
      _intruderAlertCaptured = false;
    }
    if (blurRecentApps != null && blurRecentApps != previousBlur) {
      _screenPrivacyService.setSecureFlag(blurRecentApps);
    }
    _addLog(
      kind: SecurityLogKind.settingsUpdated,
      titleEn: 'Privacy & Stealth Updated',
      titleHi: 'गोपनीयता और सुरक्षा सेटिंग अपडेट की गई',
      detailEn:
          'Screen privacy ${_settings.blurRecentApps ? 'on' : 'off'} • Notifications ${_settings.maskNotifications ? 'masked' : 'visible'}',
      detailHi:
          'स्क्रीन गोपनीयता ${_settings.blurRecentApps ? 'चालू' : 'बंद'} • नोटिफिकेशन ${_settings.maskNotifications ? 'मास्क' : 'दृश्य'}',
    );
    _persist();
    notifyListeners();
  }

  void dismissIntruderAlert() {
    FeedbackService.selection();
    _intruderAlertCaptured = false;
    notifyListeners();
  }

  Future<void> updatePinCode(String newPin, {bool viaRecovery = false}) async {
    FeedbackService.success();
    _lockoutTimer?.cancel();
    _lockoutRemaining = 0;
    _failedAttempts = 0;
    _enteredPin = '';
    _pinErrorMessage = null;
    _biometricErrorKey = null;

    final record = PinSecurityService.createRecord(newPin);
    _pinRecord = record;
    _settings = _settings.copyWith(pinIsSet: true, pinFallbackEnabled: true);
    _addLog(
      kind: SecurityLogKind.pinChanged,
      titleEn: viaRecovery ? 'PIN Reset via Device Lock' : 'App PIN Updated',
      titleHi: viaRecovery
          ? 'डिवाइस लॉक द्वारा पिन रीसेट किया गया'
          : 'ऐप पिन अपडेट किया गया',
      detailEn: 'New 4-digit security passcode hashed & saved',
      detailHi: 'नया 4-अंकीय सुरक्षा पासकोड हैश कर सहेजा गया',
    );
    notifyListeners();
    await _pinStore.write(record);
    await _persist();
  }

  void clearActivityLogs() {
    FeedbackService.selection();
    _settings = _settings.copyWith(logs: []);
    _persist();
    notifyListeners();
  }

  @override
  void dispose() {
    if (_isSingleton) {
      return;
    }
    _lockoutTimer?.cancel();
    _autoLockTimer?.cancel();
    super.dispose();
  }
}
