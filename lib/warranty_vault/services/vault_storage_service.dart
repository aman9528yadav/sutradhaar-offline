import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/warranty_models.dart';

class VaultStorageService {
  const VaultStorageService();

  Future<List<WarrantyItem>> loadWarranties() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(kStorageKey);
      if (saved != null && saved.isNotEmpty) {
        final dynamic decoded = jsonDecode(saved);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(WarrantyItem.fromJson)
              .toList();
        }
      }
    } catch (_) {}
    return buildInitialWarranties();
  }

  Future<void> saveWarranties(List<WarrantyItem> items) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String encoded =
          jsonEncode(items.map((WarrantyItem e) => e.toJson()).toList());
      await prefs.setString(kStorageKey, encoded);
    } catch (_) {}
  }

  Future<VaultPrefs> loadPrefs() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(kPrefsStorageKey);
      if (saved != null && saved.isNotEmpty) {
        final dynamic decoded = jsonDecode(saved);
        if (decoded is Map<String, dynamic>) {
          return VaultPrefs.fromJson(decoded);
        }
      }
    } catch (_) {}
    return const VaultPrefs(darkMode: false, reminderCadenceDays: 30);
  }

  Future<void> savePrefs(VaultPrefs prefsModel) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(kPrefsStorageKey, jsonEncode(prefsModel.toJson()));
    } catch (_) {}
  }
}
