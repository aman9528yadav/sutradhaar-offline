import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageKeys {
  static const String state = 'mandi_vyapar_suite_hi_v1';
  static const String cache = 'mandi_vyapar_cache_hi_v1';
  static const String favs = 'mandi_vyapar_favs_hi_v1';
  static const String alerts = 'mandi_vyapar_alerts_hi_v1';
  static const String weigh = 'mandi_vyapar_weigh_hi_v1';
  static const String galla = 'mandi_vyapar_galla_hi_v1';
  static const String buyers = 'mandi_vyapar_buyers_hi_v1';
}

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  Map<String, dynamic>? readMap(String key) {
    try {
      final raw = _prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  List<dynamic>? readList(String key) {
    try {
      final raw = _prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String key, dynamic value) async {
    try {
      await _prefs.setString(key, jsonEncode(value));
    } catch (_) {}
  }
}
