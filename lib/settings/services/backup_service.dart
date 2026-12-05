import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Result of a backup export.
class BackupExport {
  final String json;
  final int keyCount;

  const BackupExport({required this.json, required this.keyCount});
}

/// Result of a restore operation.
class BackupRestore {
  final int keysRestored;

  const BackupRestore({required this.keysRestored});
}

/// Full local backup & restore.
///
/// Sutradhaar stores app data in a single [SharedPreferences] store. This
/// service snapshots **every** key (with its type) plus app metadata into one
/// portable JSON bundle, and can restore it later. Module in-memory state is
/// reloaded by the caller (and on app restart).
///
/// Honest scope (NOT captured here):
///  - `flutter_secure_storage` (Password Vault `sutradhaar_password_vault_v1`):
///    secure storage cannot enumerate keys cross-platform. Back up the vault
///    separately if needed.
///  - Image/file attachments saved on disk (not in SharedPreferences).
///  - Cloud sync (app is offline-first; this writes a local file).
///
/// NOTE: SharedPreferences may hold sensitive values (e.g. notes vault PIN
/// `sutradhaar_vault_pin_v1`, session `sutradhaar_id_session_v1`). The emitted
/// JSON is NOT encrypted; treat the backup file as sensitive.
class BackupService {
  BackupService._();

  static const String kApp = 'sutradhaar';
  static const String kKind = 'backup';
  static const int kVersion = 1;

  /// Keys known to be sensitive (informational; still included for completeness).
  static const List<String> kSensitiveKeys = <String>[
    'sutradhaar_vault_pin_v1',
    'sutradhaar_id_session_v1',
    'sutradhaar_membership_state_v2',
    'sutradhaar_password_vault_v1', // only if a legacy prefs copy exists
  ];

  /// What this backup does NOT include (transparency list).
  static const List<String> kExcluded = <String>[
    'flutter_secure_storage (Password Vault secure data) — cannot enumerate keys',
    'image/file attachments stored on disk',
    'cloud sync / server data (app is offline-first)',
    'Android/iOS keystore, scheduled OS notifications',
  ];

  static const String kString = 'string';
  static const String kBool = 'bool';
  static const String kInt = 'int';
  static const String kDouble = 'double';
  static const String kStringList = 'stringList';

  /// Build a full backup JSON bundle from SharedPreferences.
  static Future<BackupExport> exportBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().toList()..sort();

    final Map<String, dynamic> prefsOut = <String, dynamic>{};
    for (final key in keys) {
      final Object? value = prefs.get(key);
      prefsOut[key] = _encodeEntry(value);
    }

    final bundle = <String, dynamic>{
      'app': kApp,
      'kind': kKind,
      'version': kVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'prefsCount': keys.length,
      'prefs': prefsOut,
      'excluded': kExcluded,
      'sensitiveKeys': kSensitiveKeys.where(keys.contains).toList(),
      'note':
          'Local backup. NOT encrypted. flutter_secure_storage + on-disk attachments not included.',
    };

    return BackupExport(
      json: const JsonEncoder.withIndent('  ').convert(bundle),
      keyCount: keys.length,
    );
  }

  /// Restore from a backup JSON bundle.
  ///
  /// Replaces the entire SharedPreferences store with the backed-up values,
  /// then reloads. Throws [FormatException] on invalid/foreign input.
  static Future<BackupRestore> restoreBackup(String rawJson) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const FormatException('Backup file is not valid JSON.');
    }

    if (decoded is! Map) {
      throw const FormatException('Backup file has an unexpected shape.');
    }

    final kind = decoded['kind']?.toString();
    final app = decoded['app']?.toString();
    // Accept our own full backups; also tolerate a bare settings blob.
    final bool isFullBackup = kind == kKind || decoded.containsKey('prefs');
    if (!isFullBackup) {
      throw const FormatException(
          'Not a Sutradhaar backup (missing "kind"/"prefs").');
    }
    if (app != null && app != kApp) {
      throw FormatException('Backup is for a different app: "$app".');
    }

    final rawPrefs = decoded['prefs'];
    final Map<String, dynamic> prefsMap;
    if (rawPrefs is Map) {
      prefsMap = rawPrefs.map((k, v) => MapEntry(k.toString(), v));
    } else {
      // Tolerate a flat key->value map (no type tags) for resilience.
      prefsMap = decoded.map((k, v) => MapEntry(k.toString(), v))
        ..remove('app')
        ..remove('kind')
        ..remove('version')
        ..remove('createdAt')
        ..remove('prefsCount')
        ..remove('excluded')
        ..remove('sensitiveKeys')
        ..remove('note');
    }

    final prefs = await SharedPreferences.getInstance();

    // Backup current store can't be automatically taken here; caller should
    // export first. We clear then repopulate atomically-as-possible.
    await prefs.clear();

    int restored = 0;
    for (final entry in prefsMap.entries) {
      final ok = await _restoreEntry(prefs, entry.key, entry.value);
      if (ok) restored++;
    }

    await prefs.reload();
    return BackupRestore(keysRestored: restored);
  }

  static Map<String, dynamic> _encodeEntry(Object? value) {
    if (value is bool) {
      return <String, dynamic>{'type': kBool, 'value': value};
    }
    if (value is int) {
      return <String, dynamic>{'type': kInt, 'value': value};
    }
    if (value is double) {
      return <String, dynamic>{'type': kDouble, 'value': value};
    }
    if (value is List) {
      final list = value.map((e) => e.toString()).toList();
      return <String, dynamic>{'type': kStringList, 'value': list};
    }
    // String or unknown -> store as string.
    return <String, dynamic>{'type': kString, 'value': value?.toString() ?? ''};
  }

  static Future<bool> _restoreEntry(
    SharedPreferences prefs,
    String key,
    Object? raw,
  ) async {
    try {
      // Typed form: {'type': ..., 'value': ...}
      if (raw is Map && raw.containsKey('type')) {
        final type = raw['type']?.toString() ?? kString;
        final value = raw['value'];
        switch (type) {
          case kBool:
            await prefs.setBool(key, value == true || value?.toString() == 'true');
            return true;
          case kInt:
            final i = value is int
                ? value
                : int.tryParse(value?.toString() ?? '') ?? 0;
            await prefs.setInt(key, i);
            return true;
          case kDouble:
            final d = value is num
                ? value.toDouble()
                : double.tryParse(value?.toString() ?? '') ?? 0.0;
            await prefs.setDouble(key, d);
            return true;
          case kStringList:
            final list = (value is List ? value : const <dynamic>[])
                .map((e) => e.toString())
                .toList();
            await prefs.setStringList(key, list);
            return true;
          case kString:
          default:
            await prefs.setString(key, value?.toString() ?? '');
            return true;
        }
      }

      // Untyped form: infer from runtime type.
      if (raw is bool) {
        await prefs.setBool(key, raw);
        return true;
      }
      if (raw is int) {
        await prefs.setInt(key, raw);
        return true;
      }
      if (raw is double) {
        await prefs.setDouble(key, raw);
        return true;
      }
      if (raw is List) {
        await prefs.setStringList(key, raw.map((e) => e.toString()).toList());
        return true;
      }
      await prefs.setString(key, raw?.toString() ?? '');
      return true;
    } catch (_) {
      return false;
    }
  }
}
