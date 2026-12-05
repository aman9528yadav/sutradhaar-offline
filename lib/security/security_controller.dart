import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'security_models.dart';

/// App-lock controller. Persists to shared_preferences (local, offline).
/// PIN is 4 digits stored locally (NOT encrypted at rest beyond OS sandbox);
/// no fake default, no `1234`, no demo OTP. Biometric is not wired to
/// `local_auth` here; PIN is the real unlock path.
class SecurityController extends ChangeNotifier {
  /// Shared app-wide instance.
  static final SecurityController instance = SecurityController();
  static const String storageKey = 'sutradhaar_security_v1';

  SecuritySettingsState _settings = const SecuritySettingsState();
  bool _isLocked = false;

  void unlock() {
    _isLocked = false;
    notifyListeners();
  }

  SecuritySettingsState get settings => _settings;
  bool get isLocked => _isLocked;
  bool get appLockEnabled => _settings.appLockEnabled;
  bool get pinIsSet => _settings.pinIsSet;

  Future<void> loadFromStorage() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(storageKey);
      if (raw != null && raw.isNotEmpty) {
        final dynamic d = jsonDecode(raw);
        if (d is Map<String, dynamic>) {
          _settings = SecuritySettingsState.fromJson(d);
        }
      }
    } catch (_) {
      // keep defaults
    }
    _isLocked = _settings.appLockEnabled && _settings.pinIsSet;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(_settings.toJson()));
    } catch (_) {}
  }

  /// Master app lock. Enabling requires a 4-digit PIN set first.
  Future<bool> setMasterLock(bool enabled) async {
    if (enabled && !_settings.pinIsSet) return false;
    _settings = _settings.copyWith(appLockEnabled: enabled);
    if (!enabled) _isLocked = false;
    notifyListeners();
    await _persist();
    return true;
  }

  /// Set / change 4-digit PIN (saved locally). Returns false if not 4 digits.
  Future<bool> setPin(String pin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) return false;
    _settings = _settings.copyWith(pinCode: pin, pinFallbackEnabled: true);
    notifyListeners();
    await _persist();
    return true;
  }

  /// Clear PIN + disable lock.
  Future<void> clearPin() async {
    _settings =
        _settings.copyWith(pinCode: '', appLockEnabled: false, pinFallbackEnabled: false);
    _isLocked = false;
    notifyListeners();
    await _persist();
  }

  bool verifyPin(String pin) => _settings.pinIsSet && pin == _settings.pinCode;

  /// Unlock with PIN. Returns true on success.
  bool unlockWithPin(String pin) {
    if (!verifyPin(pin)) return false;
    _isLocked = false;
    notifyListeners();
    return true;
  }

  void lock() {
    if (!_settings.appLockEnabled || !_settings.pinIsSet) return;
    _isLocked = true;
    notifyListeners();
  }

  /// Biometric flag (UI only; NOT wired to local_auth / no real biometric).
  Future<void> setTouchId(bool v) async {
    _settings = _settings.copyWith(touchIdEnabled: v);
    notifyListeners();
    await _persist();
  }

  Future<void> setFaceId(bool v) async {
    _settings = _settings.copyWith(faceIdEnabled: v);
    notifyListeners();
    await _persist();
  }

  Future<void> setAutoLockSeconds(int v) async {
    _settings = _settings.copyWith(autoLockSeconds: v);
    notifyListeners();
    await _persist();
  }

  bool isGuarded(GuardedSectionId id) => _settings.isGuarded(id);

  /// Per-tool lock toggle. Returns false if master lock off / PIN not set.
  Future<bool> toggleSectionGuard(GuardedSectionId id, bool enabled) async {
    if (enabled && (!_settings.appLockEnabled || !_settings.pinIsSet)) {
      return false;
    }
    final Map<String, bool> next = Map<String, bool>.from(_settings.guardedSections);
    next[id.name] = enabled;
    _settings = _settings.copyWith(guardedSections: next);
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> setStealth(bool v) async {
    _settings = _settings.copyWith(stealthMode: v);
    notifyListeners();
    await _persist();
  }

  Future<void> setIntruderSelfie(bool v) async {
    _settings = _settings.copyWith(intruderSelfie: v);
    notifyListeners();
    await _persist();
  }
}
