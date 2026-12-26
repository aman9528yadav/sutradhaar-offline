import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../calendar/calendar_theme.dart';

/// Single source of truth for app-wide theme (darkMode + themeId).
/// All modules listen to this controller so toggling theme in one place
/// updates the entire app consistently.
class ThemeController extends ChangeNotifier {
  static final ThemeController instance = ThemeController._internal();
  ThemeController._internal();

  static const String _prefsKey = 'sutradhaar_theme_v1';

  bool _darkMode = false;
  String _themeId = 'emerald';

  bool get darkMode => _darkMode;
  String get themeId => _themeId;

  AppThemeConfig get activeTheme => getAppTheme(_themeId);

  /// Effective theme key: darkKey when darkMode, else lightKey.
  String get activeThemeKey =>
      _darkMode ? activeTheme.darkKey : activeTheme.lightKey;

  bool get isDark => _darkMode;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        if (decoded['darkMode'] is bool) {
          _darkMode = decoded['darkMode'] as bool;
        }
        if (decoded['themeId'] != null &&
            kAppThemes.containsKey(decoded['themeId'])) {
          _themeId = decoded['themeId'].toString();
        }
      } else {
        // Migration fallback: read legacy theme key used by Settings page.
        final legacyRaw = prefs.getString('sutradhaar_settings_v1');
        if (legacyRaw != null && legacyRaw.isNotEmpty) {
          try {
            final legacy = jsonDecode(legacyRaw) as Map<String, dynamic>;
            final mode = legacy['colorMode']?.toString();
            if (mode == 'dark') {
              _darkMode = true;
            }
          } catch (_) {}
        }
      }
    } catch (_) {
      // Keep defaults on any read error.
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_darkMode == value) return;
    _darkMode = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setThemeId(String value) async {
    if (!kAppThemes.containsKey(value)) return;
    if (_themeId == value) return;
    _themeId = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'darkMode': _darkMode,
          'themeId': _themeId,
        }),
      );
    } catch (_) {}
  }
}
