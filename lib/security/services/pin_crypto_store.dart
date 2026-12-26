import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinHashRecord {
  final String hash;
  final String salt;

  const PinHashRecord({required this.hash, required this.salt});
}

class PinSecurityService {
  const PinSecurityService._();

  static const int _iterations = 100000;
  static const int _legacyIterations = 10000;
  static const String _v2Prefix = 'v2:';

  static String generateSalt([int byteLength = 16]) {
    final rng = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return '$_v2Prefix${base64UrlEncode(bytes)}';
  }

  static String hashPin(String pin, String salt) {
    final iterations = salt.startsWith(_v2Prefix) ? _iterations : _legacyIterations;
    final hmacKey = utf8.encode(salt);
    final pinBytes = utf8.encode(pin);
    final hmac = Hmac(sha256, hmacKey);

    List<int> digest = hmac.convert([...pinBytes, 0, 0, 0, 1]).bytes;
    for (int i = 1; i < iterations; i++) {
      digest = hmac.convert(digest).bytes;
    }

    return digest.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static PinHashRecord createRecord(String pin) {
    final salt = generateSalt();
    final hash = hashPin(pin, salt);
    return PinHashRecord(hash: hash, salt: salt);
  }

  static bool verifyPin(
    String candidate, {
    required String salt,
    required String hash,
  }) {
    if (candidate.isEmpty || salt.isEmpty || hash.isEmpty) return false;
    final computed = hashPin(candidate, salt);
    return _constantTimeEquals(computed, hash);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

abstract class SecurePinStore {
  Future<PinHashRecord?> read();
  Future<void> write(PinHashRecord record);
  Future<void> clear();
}

class FlutterSecurePinStore implements SecurePinStore {
  static const String _pinHashKey = 'sutradhaar_security_pin_hash_v1';
  static const String _pinSaltKey = 'sutradhaar_security_pin_salt_v1';

  final FlutterSecureStorage _storage;
  PinHashRecord? _fallbackCache;

  FlutterSecurePinStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<PinHashRecord?> read() async {
    try {
      final hash = await _storage.read(key: _pinHashKey);
      final salt = await _storage.read(key: _pinSaltKey);
      if (hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty) {
        final record = PinHashRecord(hash: hash, salt: salt);
        _fallbackCache = record;
        return record;
      }
      return _fallbackCache;
    } on MissingPluginException {
      return _fallbackCache;
    } catch (_) {
      return _fallbackCache;
    }
  }

  @override
  Future<void> write(PinHashRecord record) async {
    _fallbackCache = record;
    try {
      await _storage.write(key: _pinHashKey, value: record.hash);
      await _storage.write(key: _pinSaltKey, value: record.salt);
    } on MissingPluginException {
      // Headless unit/widget test environment without platform channel mock.
    } catch (_) {
      // Keep in-memory copy if secure keystore write is unavailable.
    }
  }

  @override
  Future<void> clear() async {
    _fallbackCache = null;
    try {
      await _storage.delete(key: _pinHashKey);
      await _storage.delete(key: _pinSaltKey);
    } on MissingPluginException {
      // Ignore in test environments without secure storage channel.
    } catch (_) {}
  }
}

class InMemorySecurePinStore implements SecurePinStore {
  PinHashRecord? _record;

  InMemorySecurePinStore([this._record]);

  @override
  Future<PinHashRecord?> read() async => _record;

  @override
  Future<void> write(PinHashRecord record) async {
    _record = record;
  }

  @override
  Future<void> clear() async {
    _record = null;
  }
}
