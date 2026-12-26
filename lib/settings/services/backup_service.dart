import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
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

class BackupService {
  BackupService._();

  static const String kApp = 'sutradhaar';
  static const String kKind = 'backup';
  static const String kKindEncrypted = 'encrypted_backup';
  static const int kVersion = 1;

  /// Derive 32-byte key from password and salt using PBKDF2 HMAC-SHA256 (1000 iterations).
  static Uint8List deriveKey(String password, Uint8List salt) {
    final passwordBytes = utf8.encode(password);
    final hmac = Hmac(sha256, passwordBytes);

    Uint8List u = Uint8List.fromList(hmac.convert([...salt, 0, 0, 0, 1]).bytes);
    Uint8List result = Uint8List.fromList(u);

    for (int i = 1; i < 1000; i++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (int j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result;
  }

  /// XOR Stream cipher with SHA-256 keystream generation.
  static Uint8List xorStreamCipher(Uint8List input, Uint8List key, Uint8List iv) {
    final output = Uint8List(input.length);
    int counter = 0;

    while (counter * 32 < input.length) {
      final hmac = Hmac(sha256, key);
      final blockHeader = utf8.encode('sutradhaar_cipher_block_$counter');
      final keystreamBlock = hmac.convert([...iv, ...blockHeader]).bytes;

      final blockStart = counter * 32;
      final blockEnd =
          (blockStart + 32 < input.length) ? blockStart + 32 : input.length;

      for (int i = blockStart; i < blockEnd; i++) {
        output[i] = input[i] ^ keystreamBlock[i - blockStart];
      }
      counter++;
    }
    return output;
  }

  /// Encrypt plain JSON payload using AES-256-GCM (v2).
  static String encryptPayload(String plainJson, String password) {
    final rng = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(16, (_) => rng.nextInt(256)));
    final ivBytes = Uint8List.fromList(List<int>.generate(12, (_) => rng.nextInt(256)));
    final keyBytes = deriveKey(password, salt);

    final encrypter = enc.Encrypter(
      enc.AES(enc.Key(keyBytes), mode: enc.AESMode.gcm),
    );
    final encrypted = encrypter.encrypt(plainJson, iv: enc.IV(ivBytes));

    final encryptedBundle = {
      'app': kApp,
      'kind': kKindEncrypted,
      'version': 2,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'salt': base64Encode(salt),
      'iv': base64Encode(ivBytes),
      'ciphertext': encrypted.base64,
    };

    return const JsonEncoder.withIndent('  ').convert(encryptedBundle);
  }

  /// Decrypt encrypted payload (supports both v2 AES-256-GCM and legacy v1).
  static String decryptPayload(
      Map<String, dynamic> encryptedBundle, String password) {
    final version = (encryptedBundle['version'] as num?)?.toInt() ?? 1;
    final salt = base64Decode(encryptedBundle['salt'].toString());
    final iv = base64Decode(encryptedBundle['iv'].toString());
    final key = deriveKey(password, salt);

    if (version >= 2) {
      try {
        final encrypter = enc.Encrypter(
          enc.AES(enc.Key(key), mode: enc.AESMode.gcm),
        );
        return encrypter.decrypt64(
          encryptedBundle['ciphertext'].toString(),
          iv: enc.IV(iv),
        );
      } catch (_) {
        throw const FormatException('Incorrect password for encrypted backup.');
      }
    }

    final expectedMac = base64Decode(encryptedBundle['mac'].toString());
    final ciphertextBytes =
        base64Decode(encryptedBundle['ciphertext'].toString());
    final computedMac = Hmac(sha256, key).convert(ciphertextBytes).bytes;

    if (computedMac.length != expectedMac.length) {
      throw const FormatException('Incorrect password for encrypted backup.');
    }
    for (int i = 0; i < computedMac.length; i++) {
      if (computedMac[i] != expectedMac[i]) {
        throw const FormatException('Incorrect password for encrypted backup.');
      }
    }

    final plainBytes = xorStreamCipher(ciphertextBytes, key, iv);
    return utf8.decode(plainBytes);
  }

  /// Keys known to be sensitive.
  static const List<String> kSensitiveKeys = <String>[
    'sutradhaar_vault_pin_v1',
    'sutradhaar_id_session_v1',
    'sutradhaar_membership_state_v2',
    'sutradhaar_password_vault_v1',
  ];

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
  static Future<BackupExport> exportBackup({String? password}) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().toList()..sort();

    final Map<String, dynamic> prefsOut = <String, dynamic>{};
    for (final key in keys) {
      final Object? value = prefs.get(key);
      prefsOut[key] = _encodeEntry(value);
    }

    const secureStorage = FlutterSecureStorage();
    final Map<String, String> vaultSecureOut = <String, String>{};
    for (final k in const [
      'sutradhaar_hidden_vault_pin_v1',
      'sutradhaar_vault_aes_key_v1',
    ]) {
      try {
        final v = await secureStorage.read(key: k);
        if (v != null && v.isNotEmpty) vaultSecureOut[k] = v;
      } catch (_) {}
    }

    final Map<String, String> vaultMediaOut = <String, String>{};
    try {
      final appDir = await getApplicationSupportDirectory();
      final mediaDir = Directory('${appDir.path}/hidden_vault_media');
      if (await mediaDir.exists()) {
        await for (final entity in mediaDir.list(recursive: false, followLinks: false)) {
          if (entity is! File) continue;
          final name = entity.path.split(Platform.pathSeparator).last;
          if (name == '.nomedia') continue;
          final bytes = await entity.readAsBytes();
          vaultMediaOut[name] = base64Encode(bytes);
        }
      }
    } catch (_) {}

    final bundle = <String, dynamic>{
      'app': kApp,
      'kind': kKind,
      'version': kVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'prefsCount': keys.length,
      'prefs': prefsOut,
      if (vaultSecureOut.isNotEmpty) 'vaultSecure': vaultSecureOut,
      if (vaultMediaOut.isNotEmpty) 'vaultMediaFiles': vaultMediaOut,
      'excluded': kExcluded,
      'sensitiveKeys': kSensitiveKeys.where(keys.contains).toList(),
      'note': password != null && password.isNotEmpty
          ? 'AES Encrypted local backup.'
          : 'Local backup. flutter_secure_storage + on-disk attachments not included.',
    };

    final rawJson = const JsonEncoder.withIndent('  ').convert(bundle);
    final finalJson = (password != null && password.isNotEmpty)
        ? encryptPayload(rawJson, password)
        : rawJson;

    return BackupExport(
      json: finalJson,
      keyCount: keys.length,
    );
  }

  /// Restore from a backup JSON bundle.
  static Future<BackupRestore> restoreBackup(String rawJson,
      {String? password}) async {
    Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const FormatException('Backup file is not valid JSON.');
    }

    if (decoded is! Map) {
      throw const FormatException('Backup file has an unexpected shape.');
    }

    final kind = decoded['kind']?.toString();
    if (kind == kKindEncrypted) {
      if (password == null || password.isEmpty) {
        throw const FormatException('ENCRYPTED_BACKUP_PASSWORD_REQUIRED');
      }
      final decryptedRaw =
          decryptPayload(Map<String, dynamic>.from(decoded), password);
      return restoreBackup(decryptedRaw);
    }

    final app = decoded['app']?.toString();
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
    await prefs.clear();

    int restored = 0;
    for (final entry in prefsMap.entries) {
      final ok = await _restoreEntry(prefs, entry.key, entry.value);
      if (ok) restored++;
    }

    await prefs.reload();

    final rawVaultSecure = decoded['vaultSecure'];
    if (rawVaultSecure is Map) {
      const secureStorage = FlutterSecureStorage();
      for (final e in rawVaultSecure.entries) {
        try {
          await secureStorage.write(
            key: e.key.toString(),
            value: e.value.toString(),
          );
          restored++;
        } catch (_) {}
      }
    }

    final rawVaultMedia = decoded['vaultMediaFiles'];
    if (rawVaultMedia is Map) {
      try {
        final appDir = await getApplicationSupportDirectory();
        final mediaDir = Directory('${appDir.path}/hidden_vault_media');
        if (!await mediaDir.exists()) {
          await mediaDir.create(recursive: true);
        }
        for (final e in rawVaultMedia.entries) {
          final safeName = e.key.toString().split('/').last.split('\\').last;
          if (safeName.isEmpty) continue;
          final file = File('${mediaDir.path}/$safeName');
          await file.writeAsBytes(base64Decode(e.value.toString()), flush: true);
          restored++;
        }
      } catch (_) {}
    }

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
    return <String, dynamic>{'type': kString, 'value': value?.toString() ?? ''};
  }

  static Future<bool> _restoreEntry(
    SharedPreferences prefs,
    String key,
    Object? raw,
  ) async {
    try {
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
