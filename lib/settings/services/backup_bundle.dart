import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backup_service.dart';

class BackupBundle {
  BackupBundle._();

  static const String kKind = 'telegram_backup';
  static const int kVersion = 4;
  static const List<String> kHiveBoxes = <String>[
    'apna_khata_box',
    'notes_box',
    'warranty_vault_box',
    'settings_box',
  ];

  /// Keys never included in backup so restoring won't break the Telegram link
  /// or copy another device's active auth session.
  static const Set<String> kExcludedSecureKeys = <String>{
    'sutradhaar_telegram_bot_token_v1',
    'sutradhaar_backup_saved_password_v1',
  };

  static const _secureStorage = FlutterSecureStorage();

  /// Build an unencrypted full-app snapshot map (prefs + Hive boxes + secure storage + optional on-disk files).
  static Future<Map<String, dynamic>> buildRawBundle({
    required String userId,
    required String deviceId,
    bool includeFiles = true,
  }) async {
    final prefsExport = await BackupService.exportBackup();
    final prefsDecoded = jsonDecode(prefsExport.json) as Map<String, dynamic>;

    final Map<String, dynamic> boxesOut = <String, dynamic>{};
    for (final boxName in kHiveBoxes) {
      final box = Hive.isBoxOpen(boxName)
          ? Hive.box(boxName)
          : await Hive.openBox(boxName);
      final Map<String, dynamic> entries = <String, dynamic>{};
      for (final key in box.keys) {
        entries[key.toString()] = _encodeHiveValue(box.get(key));
      }
      boxesOut[boxName] = entries;
    }

    // Include Hidden Vault & Password Vault keys in encrypted backups; keep auth/session tokens excluded.
    const allowedVaultKeys = <String>{
      'sutradhaar_hidden_vault_pin_v1',
      'sutradhaar_vault_aes_key_v1',
      'sutradhaar_password_vault_v1',
    };
    final Map<String, String> secureOut = <String, String>{};
    try {
      for (final k in allowedVaultKeys) {
        final v = await _secureStorage.read(key: k);
        if (v != null && v.isNotEmpty) {
          secureOut[k] = v;
        }
      }
    } catch (_) {}

    final Map<String, String> filesOut = <String, String>{};
    if (includeFiles) {
      int totalBytes = 0;
      totalBytes = await _collectDirectoryFiles(
        'docs',
        await getApplicationDocumentsDirectory(),
        filesOut,
        totalBytes,
      );
      await _collectDirectoryFiles(
        'support',
        await getApplicationSupportDirectory(),
        filesOut,
        totalBytes,
      );
    }

    return <String, dynamic>{
      'app': BackupService.kApp,
      'kind': kKind,
      'version': kVersion,
      'userId': userId,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'deviceId': deviceId,
      'prefs': prefsDecoded['prefs'] ?? <String, dynamic>{},
      'boxes': boxesOut,
      'secureStorage': secureOut,
      'files': filesOut,
    };
  }

  static const int kMaxSingleFileBytes = 25 * 1024 * 1024; // 25 MB per file
  static const int kMaxTotalFilesBytes = 250 * 1024 * 1024; // 250 MB cap (uploaded in 15 MB chunks)

  static Future<int> _collectDirectoryFiles(
    String rootTag,
    Directory dir,
    Map<String, String> out,
    int runningBytes,
  ) async {
    int total = runningBytes;
    try {
      if (!await dir.exists()) return total;
      final basePath = dir.path;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.path.split(Platform.pathSeparator).last.toLowerCase();
        // Skip Hive binary files (already exported cleanly as JSON) and temp/rollback files
        if (name.endsWith('.hive') ||
            name.endsWith('.lock') ||
            name.endsWith('.tmp') ||
            name.startsWith('rollback_')) {
          continue;
        }
        final fileLen = await entity.length();
        if (fileLen <= 0 || fileLen > kMaxSingleFileBytes) continue;
        if (total + fileLen > kMaxTotalFilesBytes) break;
        final rel = entity.path.substring(basePath.length).replaceAll('\\', '/');
        final bytes = await entity.readAsBytes();
        out['$rootTag:$rel'] = base64Encode(bytes);
        total += fileLen;
      }
    } catch (_) {}
    return total;
  }

  /// Encrypt and gzip-compress a full-app bundle ready for Telegram upload.
  static Future<Uint8List> createEncryptedArchive({
    required String userId,
    required String deviceId,
    required String password,
    bool includeFiles = true,
  }) async {
    final rawBundle = await buildRawBundle(
      userId: userId,
      deviceId: deviceId,
      includeFiles: includeFiles,
    );
    final plainJson = jsonEncode(rawBundle);
    final encryptedJson = BackupService.encryptPayload(plainJson, password);
    final compressed = gzip.encode(utf8.encode(encryptedJson));
    return Uint8List.fromList(compressed);
  }

  /// Decompress, decrypt, and validate a backup archive against the signed-in user.
  static Map<String, dynamic> parseAndValidateArchive({
    required Uint8List archiveBytes,
    required String password,
    required String currentUserId,
  }) {
    final Uint8List decompressedBytes;
    try {
      decompressedBytes = Uint8List.fromList(gzip.decode(archiveBytes));
    } catch (_) {
      throw const FormatException('Corrupt or unsupported backup archive.');
    }

    final Map<String, dynamic> encryptedMap;
    try {
      encryptedMap =
          jsonDecode(utf8.decode(decompressedBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const FormatException('Corrupt backup payload.');
    }

    if (encryptedMap['app'] != BackupService.kApp ||
        encryptedMap['kind'] != BackupService.kKindEncrypted) {
      throw const FormatException('File is not a valid Sutradhaar encrypted backup.');
    }

    final plainJson = BackupService.decryptPayload(encryptedMap, password);
    final bundle = jsonDecode(plainJson) as Map<String, dynamic>;

    if (bundle['app'] != BackupService.kApp || bundle['kind'] != kKind) {
      throw const FormatException('Invalid backup bundle header.');
    }

    final version = bundle['version'];
    if (version is! int || version > kVersion) {
      throw FormatException('Unsupported backup version: $version');
    }

    final bundleUserId = bundle['userId']?.toString() ?? '';
    if (bundleUserId.isNotEmpty &&
        currentUserId.isNotEmpty &&
        bundleUserId != currentUserId) {
      throw const FormatException(
        'This backup belongs to a different account. Sign in with the same account to restore.',
      );
    }

    if (bundle['prefs'] is! Map || bundle['boxes'] is! Map) {
      throw const FormatException('Backup bundle is missing required data sections.');
    }

    return bundle;
  }

  /// Restore prefs, Hive boxes, and secure storage with automatic rollback on failure.
  /// When [merge] is true, existing local data is kept and backup keys are added/updated.
  static Future<void> restoreWithRollback({
    required Map<String, dynamic> bundle,
    required String currentUserId,
    required String deviceId,
    bool merge = false,
  }) async {
    final snapshot = await buildRawBundle(
      userId: currentUserId,
      deviceId: deviceId,
      includeFiles: false,
    );

    try {
      await _applyBundle(bundle, merge: merge);
      if (!merge) {
        await _verifySample(bundle);
      }
    } catch (e) {
      // Attempt full rollback to pre-restore snapshot.
      try {
        await _applyBundle(snapshot, merge: false);
      } catch (_) {}
      rethrow;
    }
  }

  static Future<void> _applyBundle(
    Map<String, dynamic> bundle, {
    bool merge = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prefsMap = Map<String, dynamic>.from(bundle['prefs'] as Map);
    if (!merge) {
      await prefs.clear();
    }
    for (final entry in prefsMap.entries) {
      await _restorePrefEntry(prefs, entry.key, entry.value);
    }

    final boxesMap = Map<String, dynamic>.from(bundle['boxes'] as Map);
    for (final entry in boxesMap.entries) {
      final boxName = entry.key;
      final boxData = Map<String, dynamic>.from(entry.value as Map);
      final box = Hive.isBoxOpen(boxName)
          ? Hive.box(boxName)
          : await Hive.openBox(boxName);
      if (!merge) {
        await box.clear();
      }
      for (final kv in boxData.entries) {
        await box.put(kv.key, _decodeHiveValue(kv.value));
      }
    }

    final rawSecure = bundle['secureStorage'];
    if (rawSecure is Map) {
      final preservedToken =
          await _secureStorage.read(key: 'sutradhaar_telegram_bot_token_v1');
      if (!merge) {
        final existing = await _secureStorage.readAll();
        for (final key in existing.keys) {
          if (!kExcludedSecureKeys.contains(key)) {
            await _secureStorage.delete(key: key);
          }
        }
      }
      for (final kv in rawSecure.entries) {
        final k = kv.key.toString();
        if (!kExcludedSecureKeys.contains(k)) {
          await _secureStorage.write(key: k, value: kv.value.toString());
        }
      }
      if (preservedToken != null && preservedToken.isNotEmpty) {
        await _secureStorage.write(
          key: 'sutradhaar_telegram_bot_token_v1',
          value: preservedToken,
        );
      }
    }

    final rawFiles = bundle['files'];
    if (rawFiles is Map && rawFiles.isNotEmpty) {
      final docsDir = await getApplicationDocumentsDirectory();
      final supportDir = await getApplicationSupportDirectory();
      for (final kv in rawFiles.entries) {
        final key = kv.key.toString();
        final b64 = kv.value?.toString();
        if (b64 == null || b64.isEmpty) continue;
        final isSupport = key.startsWith('support:');
        final rel = key
            .replaceFirst('docs:', '')
            .replaceFirst('support:', '')
            .replaceAll('/', Platform.pathSeparator);
        final root = isSupport ? supportDir.path : docsDir.path;
        final target = File('$root$rel');
        await target.parent.create(recursive: true);
        await target.writeAsBytes(base64Decode(b64), flush: true);
      }
    }
  }

  static Future<void> _verifySample(Map<String, dynamic> bundle) async {
    final boxesMap = Map<String, dynamic>.from(bundle['boxes'] as Map);
    for (final boxName in boxesMap.keys) {
      final expected = Map<String, dynamic>.from(boxesMap[boxName] as Map);
      final box = Hive.isBoxOpen(boxName)
          ? Hive.box(boxName)
          : await Hive.openBox(boxName);
      if (box.length != expected.length) {
        throw StateError('Post-restore verification failed for $boxName.');
      }
    }
  }

  static dynamic _encodeHiveValue(dynamic value) {
    if (value == null || value is bool || value is num || value is String) {
      return value;
    }
    if (value is List) {
      return value.map(_encodeHiveValue).toList();
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _encodeHiveValue(v)));
    }
    return value.toString();
  }

  static dynamic _decodeHiveValue(dynamic value) {
    if (value == null || value is bool || value is num || value is String) {
      return value;
    }
    if (value is List) {
      return value.map(_decodeHiveValue).toList();
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _decodeHiveValue(v)));
    }
    return value;
  }

  static Future<void> _restorePrefEntry(
    SharedPreferences prefs,
    String key,
    dynamic entry,
  ) async {
    if (entry is! Map) return;
    final type = entry['type']?.toString();
    final value = entry['value'];
    switch (type) {
      case BackupService.kString:
        if (value is String) await prefs.setString(key, value);
      case BackupService.kBool:
        if (value is bool) await prefs.setBool(key, value);
      case BackupService.kInt:
        if (value is num) await prefs.setInt(key, value.toInt());
      case BackupService.kDouble:
        if (value is num) await prefs.setDouble(key, value.toDouble());
      case BackupService.kStringList:
        if (value is List) {
          await prefs.setStringList(
            key,
            value.map((e) => e.toString()).toList(),
          );
        }
    }
  }
}
