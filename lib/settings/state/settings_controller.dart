import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_models.dart';
import '../services/feedback_service.dart';
import '../theme/sutradhaar_theme.dart';

class ToastMessage {
  final String text;
  final bool isError;

  const ToastMessage({required this.text, this.isError = false});
}

class SettingsController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_settings_v1';

  SutradhaarSettingsState _state = const SutradhaarSettingsState();
  ToastMessage? _toast;
  Timer? _toastTimer;

  SutradhaarSettingsState get state => _state;
  SutradhaarThemeTokens get tokens => SutradhaarThemeTokens.fromState(_state);
  ToastMessage? get toast => _toast;

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _state = SutradhaarSettingsState.fromJson(decoded);
        notifyListeners();
      }
    } catch (_) {
      // Fallback to default state if storage is unavailable or corrupted.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_state.toJson()));
    } catch (_) {
      // Non-blocking persistence failure handling.
    }
  }

  void showToast(
    String text, {
    bool isError = false,
    FeedbackKind feedback = FeedbackKind.selection,
  }) {
    _toastTimer?.cancel();
    _toast = ToastMessage(text: text, isError: isError);
    notifyListeners();

    FeedbackService.trigger(
      kind: isError ? FeedbackKind.error : feedback,
      hapticsEnabled: _state.hapticFeedback,
      soundEnabled: _state.soundEffects,
    );

    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    if (_toast != null) {
      _toast = null;
      notifyListeners();
    }
  }

  void updateState(
    SutradhaarSettingsState nextState, {
    String? toastText,
    FeedbackKind feedback = FeedbackKind.selection,
  }) {
    _state = nextState;
    notifyListeners();
    _persist();

    if (toastText != null) {
      showToast(toastText, feedback: feedback);
    } else {
      FeedbackService.trigger(
        kind: feedback,
        hapticsEnabled: _state.hapticFeedback,
        soundEnabled: _state.soundEffects,
      );
    }
  }

  void toggleColorMode() {
    final nextMode = _state.colorMode == AppColorMode.light
        ? AppColorMode.dark
        : AppColorMode.light;
    updateState(
      _state.copyWith(colorMode: nextMode),
      toastText: nextMode == AppColorMode.dark
          ? 'Dark Mode enabled'
          : 'Light Mode enabled',
      feedback: FeedbackKind.light,
    );
  }

  void toggleFavorite() {
    final nextFav = !_state.isFavorite;
    updateState(
      _state.copyWith(isFavorite: nextFav),
      toastText: nextFav
          ? 'Pinned Settings to Hub Quick Access'
          : 'Removed from Hub Quick Access',
      feedback: FeedbackKind.light,
    );
  }

  void togglePhoneFrame() {
    updateState(
      _state.copyWith(usePhoneFrame: !_state.usePhoneFrame),
      feedback: FeedbackKind.selection,
    );
  }

  void revokeSession(String sessionId) {
    final target = _state.activeSessions.firstWhere(
      (s) => s.id == sessionId,
      orElse: () => const ActiveSession(
        id: '',
        deviceName: 'Device',
        location: '',
        lastActive: '',
        deviceType: 'phone',
      ),
    );
    final remaining =
        _state.activeSessions.where((s) => s.id != sessionId).toList();
    updateState(
      _state.copyWith(activeSessions: remaining),
      toastText: 'Signed out of ${target.deviceName}',
      feedback: FeedbackKind.medium,
    );
  }

  void clearAiCache() {
    updateState(
      _state.copyWith(aiCacheGb: 0.02),
      toastText: 'AI & image cache cleared (460 MB freed)',
      feedback: FeedbackKind.success,
    );
  }

  void resetAllSettings() {
    final preserveFrame = _state.usePhoneFrame;
    updateState(
      SutradhaarSettingsState(usePhoneFrame: preserveFrame),
      toastText: 'All Sutradhaar settings restored to defaults',
      feedback: FeedbackKind.heavy,
    );
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}
