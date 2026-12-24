import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/warranty_models.dart';

class VaultStorageService {
  const VaultStorageService();

  Future<List<WarrantyItem>> loadWarranties() async {
    try {
      final box = Hive.box('warranty_vault_box');
      final String? saved = box.get(kStorageKey) as String?;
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
      final box = Hive.box('warranty_vault_box');
      final String encoded =
          jsonEncode(items.map((WarrantyItem e) => e.toJson()).toList());
      await box.put(kStorageKey, encoded);
    } catch (_) {}
  }

  Future<VaultPrefs> loadPrefs() async {
    try {
      final box = Hive.box('warranty_vault_box');
      final String? saved = box.get(kPrefsStorageKey) as String?;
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
      final box = Hive.box('warranty_vault_box');
      await box.put(kPrefsStorageKey, jsonEncode(prefsModel.toJson()));
    } catch (_) {}
  }
}
