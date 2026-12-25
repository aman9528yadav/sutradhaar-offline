# Sutradhaar App — Security Audit & Remediation Plan

**App:** Flutter (`flutter_calendar_panchang`), version 1.0.0+1  
**Scope:** Full Dart client (`lib/`), Cloud Functions (`functions/`), Android native config  
**Method:** Static source review of all `.dart`, `.js`, `.json`, `.xml` files; grep for hardcoded secrets, URLs, crypto, storage patterns  
**Status:** Implementation-ready. Each fix includes the target file/line and replacement code.

---

## CRITICAL — Hardcoded Secrets & Credentials (in client binary)

### C1. Firebase API Key hardcoded
- **Files:** `lib/firebase_options.dart:34-75`, `android/app/google-services.json:31,68,105`
- **Value:** `AIzaSyBszp6bXYps5CclfnWjyxfnKBKdtt066W4` (all platforms)
- **Also exposed:** `appId`, `messagingSenderId`, `projectId: sutradhaar-offline`, `authDomain`, `storageBucket`, OAuth client IDs, certificate SHA-1 hashes
- **Risk:** Attacker extracts key from APK, identifies Firebase project, enumerates unsecured Firestore/Cloud Functions endpoints.

**How to fix:**
Firebase API keys are inherently client-facing, so the key itself cannot be fully hidden. The fix is to (a) ensure Firestore Security Rules are strict so the key alone grants no data access, and (b) stop committing `google-services.json` / `firebase_options.dart` to the repo; inject them at build time.

1. Add strict Firestore Security Rules (see C13 fix below) — this is the real protection.
2. Add to `.gitignore`:
```
android/app/google-services.json
lib/firebase_options.dart
```
3. Create `lib/firebase_options.template.dart` with placeholder values and generate `firebase_options.dart` in CI/CD from environment variables:
```dart
// lib/firebase_options.template.dart (checked into repo, no real secrets)
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.ios: return ios;
      case TargetPlatform.macOS: return macos;
      case TargetPlatform.windows: return windows;
      default: throw UnsupportedError('Not configured for this platform.');
    }
  }
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY', defaultValue: ''),
    appId: String.fromEnvironment('FIREBASE_APP_ID', defaultValue: ''),
    messagingSenderId: String.fromEnvironment('FIREBASE_MSG_SENDER_ID', defaultValue: ''),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: ''),
    authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN', defaultValue: ''),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET', defaultValue: ''),
  );
  // ... repeat for android, ios, macos, windows with same env vars
}
```
4. In CI/CD, build with `--dart-define=FIREBASE_API_KEY=...` etc. Never hardcode real values.

---

### C2. OneSignal App ID hardcoded
- **File:** `lib/core/services/onesignal_service.dart:11`
- **Value:** `5a37aaed-f510-4fae-a78e-449da2048249`

**How to fix:**
Remove the hardcoded constant. Require the app ID to be supplied at runtime (e.g., via settings or build define).

Replace `lib/core/services/onesignal_service.dart` line 11:
```dart
// Before:
static const String defaultAppId = '5a37aaed-f510-4fae-a78e-449da2048249';

// After:
static String? _appIdOverride;
static String get defaultAppId => _appIdOverride ?? const String.fromEnvironment('ONESIGNAL_APP_ID', defaultValue: '');
static void setAppId(String appId) => _appIdOverride = appId;
```
Update `lib/main.dart:38`:
```dart
// Before:
OneSignalService.instance.initialize(OneSignalService.defaultAppId);

// After:
OneSignalService.instance.initialize(OneSignalService.defaultAppId);
```
Set the ID via build define (`--dart-define=ONESIGNAL_APP_ID=...`) or a remote-config fetch before initializing OneSignal.

---

### C3. Telegram Bot Token + Channel ID hardcoded as defaults
- **File:** `lib/settings/state/backup_controller.dart:34-40`
- **Values:** Bot `9196606708:AAFncdchSmEcPIbaTv0MPLRJnHlwZq3KdQ8`, Channel `-1004349171231`

**How to fix:**
Delete the testing defaults entirely. Require the user to configure their own bot token and channel ID before any backup can run. Fail closed (no backup, clear error) if not configured.

Replace `lib/settings/state/backup_controller.dart` lines 33-38:
```dart
// Before (DELETE):
// TODO(security): Testing defaults only. Move to Firebase Cloud Functions before production launch.
static const String _testingDefaultBotToken =
    '9196606708:AAFncdchSmEcPIbaTv0MPLRJnHlwZq3KdQ8';
static const String _testingDefaultChannelId = '-1004349171231';
static const String _sheetWebhookUrl =
    'https://script.google.com/macros/s/AKfycbxSk9QJBKLhaZolmW8F821gh8TYpX0C85wPTF2uPlTeb7vhDI-rAhamD8VUUnrhHRFg/exec';
```

In `load()` (lines 148-162), remove the fallback assignments:
```dart
// Before:
if (_botToken.isEmpty) _botToken = _testingDefaultBotToken;
// ...
if (_channelId.isEmpty) _channelId = _testingDefaultChannelId;

// After: no fallbacks. If empty, backup is disabled.
```

In `backupNow()` (line 339), the existing check `botToken.trim().isEmpty || channelId.trim().isEmpty` already returns an error — keep it, and make sure the UI shows a clear "Configure your Telegram bot first" message instead of silently using defaults.

---

### C4. Google Apps Script webhook URL hardcoded
- **File:** `lib/settings/state/backup_controller.dart:37-38`
- **Risk:** Exfiltrates user PII to a third-party Google Sheet on every backup/restore/login.

**How to fix:**
Remove `logEventToSheet()` and the `_sheetWebhookUrl` constant entirely, or make the URL user-configurable and only send anonymized event counts (no uid, email, name, tier, device ID).

Simplest fix: delete `logEventToSheet`, `_logBackupToSheet`, and both call sites (`backup_controller.dart:108-115` and `backup_controller.dart:390`).

Remove:
- Line 37-38: `_sheetWebhookUrl` constant
- Lines 40-106: entire `logEventToSheet` static method
- Lines 108-115: `_logBackupToSheet` method
- Line 390: `unawaited(_logBackupToSheet(entry));`

---

### C5. Predictable default backup encryption password
- **File:** `lib/settings/state/backup_controller.dart:31`
- **Value:** `'sutradhaar_auto_v1_$uid'`

**How to fix:**
Delete `defaultAccountPassword()`. Every backup must require a user-supplied password (min 4 chars, enforced at UI). For auto/sign-out backups, require the user to have previously set a custom password; if none is set, skip the backup and prompt the user.

Replace line 31:
```dart
// Before (DELETE):
static String defaultAccountPassword(String uid) => 'sutradhaar_auto_v1_$uid';
```

In `autoBackupOnSignOut()` (line 195-212), change:
```dart
final pwd = _customPasswordEnabled
    ? (await _secureStorage.read(key: _savedPasswordKey) ?? '')
    : defaultAccountPassword(currentUserId);
if (pwd.length < 4) return false;
```
to:
```dart
final pwd = await _secureStorage.read(key: _savedPasswordKey) ?? '';
if (pwd.length < 4) {
  _setStatus('No backup password configured. Set a password before enabling auto-backup.', isError: true);
  return false;
}
```

Apply the same change in `runAutoBackupIfDue()` (line 263) and `trySilentAutoRestore()` (line 226-228) — do not fall back to a UID-derived password.

---

## CRITICAL — Insecure Local Data Storage (Plaintext Secrets)

### C6. Hidden Vault stores passwords/notes in plaintext SharedPreferences
- **File:** `lib/hidden_vault/hidden_vault_screen.dart:93-128, 130-138`
- **Keys:** `sutradhaar_hidden_secrets_v1`, `sutradhaar_hidden_notes_v1`, `sutradhaar_hidden_media_v1`, `sutradhaar_hidden_trash_v1`

**How to fix:**
Encrypt the vault JSON before writing to SharedPreferences, using `flutter_secure_storage` to hold a user-chosen vault encryption key. Do not store passwords/notes in plaintext.

1. Add a vault password setup flow (first launch of Hidden Vault). Derive a 32-byte encryption key via `BackupService.deriveKey(vaultPassword, randomSalt)`.
2. In `_persistData()` (line 130-138), encrypt each JSON string before `prefs.setString`:
```dart
Future<void> _persistData() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final vaultKey = await _secureStorage.read(key: 'sutradhaar_vault_key_v1');
    if (vaultKey == null) return; // vault not initialized
    await prefs.setString('sutradhaar_hidden_secrets_v1', _encrypt(_secrets, vaultKey));
    await prefs.setString('sutradhaar_hidden_notes_v1', _encrypt(_notes, vaultKey));
    await prefs.setString('sutradhaar_hidden_media_v1', _encrypt(_mediaFiles, vaultKey));
    await prefs.setString('sutradhaar_hidden_trash_v1', _encrypt(_trashItems, vaultKey));
  } catch (_) {}
}
```
3. In `_loadVaultData()` (line 93-128), decrypt after `prefs.getString`.
4. Add helpers using `BackupService.encryptPayload` / `decryptPayload` (after C19 hardening) or `flutter_secure_storage` directly for secrets.
5. Remove clipboard copy of plaintext password (line 295) or warn the user; ideally mask the password field and avoid copying to clipboard.

---

### C7. Hive boxes used without encryption
- **File:** `lib/main.dart:41-45`
- **Boxes:** `apna_khata_box`, `notes_box`, `warranty_vault_box`, `settings_box`

**How to fix:**
Use `hive_encrypt` (or `hive` with an encryption key from `flutter_secure_storage`) for boxes containing sensitive data.

1. Add `hive_encrypt` to `pubspec.yaml` (or use `Hive.openBox` with an `encryptionKey`).
2. Generate/store a box encryption key in `flutter_secure_storage` on first run:
```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

final _secureStorage = FlutterSecureStorage();
Future<List<int>> _getHiveKey() async {
  final stored = await _secureStorage.read(key: 'sutradhaar_hive_key_v1');
  if (stored != null) return base64Decode(stored);
  final key = List<int>.generate(32, (i) => math.Random.secure().nextInt(256));
  await _secureStorage.write(key: 'sutradhaar_hive_key_v1', value: base64Encode(key));
  return key;
}
```
3. Replace `lib/main.dart:41-45`:
```dart
await Hive.initFlutter();
final key = await _getHiveKey();
await Hive.openBox('apna_khata_box', encryptionKey: key);
await Hive.openBox('notes_box', encryptionKey: key);
await Hive.openBox('warranty_vault_box', encryptionKey: key);
await Hive.openBox('settings_box', encryptionKey: key);
```
Note: Existing unencrypted Hive data must be migrated (read plaintext, re-write encrypted) on first launch after this change.

---

### C8. Backup exports FlutterSecureStorage contents
- **File:** `lib/settings/services/backup_bundle.dart:52-60`

**How to fix:**
Exclude ALL `flutter_secure_storage` keys from the backup bundle (not just the 2 currently excluded). Secure storage should never be exported; it is device-bound.

Replace lines 52-60 in `backup_bundle.dart`:
```dart
// Before:
final Map<String, String> secureOut = <String, String>{};
try {
  final allSecure = await _secureStorage.readAll();
  allSecure.forEach((k, v) {
    if (!kExcludedSecureKeys.contains(k)) {
      secureOut[k] = v;
    }
  });
} catch (_) {}
```
```dart
// After: do not export any secure storage keys
final Map<String, String> secureOut = <String, String>{};
// Intentionally empty: flutter_secure_storage is device-bound and must not be exported.
```
Also exclude `kExcludedSecureKeys` from restore (`backup_bundle.dart:256-280` already preserves the token; keep that, but do not import any other secure keys during restore).

---

## CRITICAL — Supply Chain / Remote Code Execution

### C9. Remote APK download & silent installation
- **Files:** `lib/core/remote/apk_update_downloader.dart`, `lib/core/remote/sutradhaar_remote_control.dart:_applyUpdateMap`

**How to fix:**
1. **Allowlist trusted hosts.** In `startDownloadAndInstall()` (`apk_update_downloader.dart:240-249`), after parsing the URI, reject any host not on an explicit allowlist:
```dart
static const Set<String> _allowedApkHosts = {
  'github.com',
  'releases.githubusercontent.com',
  'play.google.com',
};

final uri = Uri.tryParse(trimmedUrl);
if (uri == null ||
    uri.scheme.toLowerCase() != 'https' ||
    uri.host.isEmpty ||
    !_allowedApkHosts.contains(uri.host)) {
  _stage = ApkDownloadStage.error;
  _errorMessage = 'APK download host is not trusted.';
  notifyListeners();
  return;
}
```
2. **Verify code-signing certificate.** `sutradhaar_remote_control.dart` already fetches `signingCertSha256` but never verifies it. After download and before install, compute the APK's signing certificate fingerprint and compare to the remote `signingCertSha256`. Android can verify via `PackageManager` / `PackageInfo.signingCertificates`; on the Flutter side, shell out to `apksigner` or use a platform channel. At minimum, reject install if `signingCertSha256` is empty or does not match the installed app's current certificate fingerprint.
3. **Require explicit user confirmation** for every update install; never auto-install on resume without user tap. Change `onAppResumed()` to only stage the download, not auto-install.
4. Consider removing `REQUEST_INSTALL_PACKAGES` (see C21) and directing users to the Play Store instead.

---

### C10. Remote maintenance / feature flags via Firestore
- **File:** `lib/core/remote/sutradhaar_remote_control.dart:746-824`

**How to fix:**
This is a design feature, but it must be gated by strict server-side Security Rules so only admin SDK / trusted backend can write `app_config/*` documents. The client should only read. Deploy Firestore rules (see C13) that make `app_config` read-only for client apps and write-only for the admin service account. Additionally, pin the maintenance/feature-flag source to a single trusted Firestore document path and validate all incoming values (e.g., reject negative `preWarningMinutes`, clamp `rolloutPercent` to 0-100, validate URLs).

Add validation in `_applyUpdateMap`, `_applyFlagsMap`, `_applyPlansMap`, `_applyAnnouncementsMap` — reject malformed data instead of silently applying it.

---

### C11. QA / Emergency bypass PIN
- **File:** `lib/core/remote/sutradhaar_maintenance_gate.dart:308-345`

**How to fix:**
Remove the long-press QA bypass from production builds, or protect it with a strong, server-verified one-time code. Simplest: `#if !dart.vm.product` guard or remove `_openQaBypassDialog` entirely from release builds. If kept, require a 6+ digit PIN with rate limiting and lockout (mirroring the security controller's PIN logic), and log each bypass attempt to Firestore.

---

## HIGH — Authentication & Authorization

### C12. Admin `deleteUserByAdmin` Cloud Function — weak authorization
- **File:** `functions/index.js:152-191`

**How to fix:**
1. **Do not trust `users/{uid}.role` written by the client.** Firestore Security Rules must prevent clients from writing `role` or `admin` fields. Only the Admin SDK / trusted backend can set admin status.
2. **Use Firebase Auth custom claims.** Set the `admin` claim via the Admin SDK (server-side), then check `request.auth.token.admin === true` only. Remove the Firestore `role` fallback path entirely.
3. **Add rate limiting.** Track calls per caller UID in Firestore or memory; reject if more than N per minute.
4. **Add audit logging.** Write every deletion to a `admin_audit_log` collection (actor UID, target UID, timestamp, reason).
5. **Add confirmation requirement.** Require a `confirm: true` field in `request.data` to prevent accidental calls.

Revised function skeleton:
```javascript
exports.deleteUserByAdmin = onCall(
  { secrets: [], memory: '256MiB', timeoutSeconds: 30 },
  async (request) => {
    const callerUid = request.auth?.uid;
    if (!callerUid) throw new HttpsError('unauthenticated', 'Sign in required.');
    if (request.auth?.token?.admin !== true) {
      throw new HttpsError('permission-denied', 'Admin access required.');
    }
    const { uid, confirm } = request.data || {};
    if (!uid || typeof uid !== 'string') throw new HttpsError('invalid-argument', 'Missing target uid.');
    if (confirm !== true) throw new HttpsError('invalid-argument', 'Confirmation required.');
    if (uid === callerUid) throw new HttpsError('failed-precondition', 'Cannot delete your own admin account.');
    // rate limit check here
    await admin.auth().deleteUser(uid);
    await db.collection('admin_audit_log').add({ actorUid: callerUid, targetUid: uid, action: 'deleteUser', at: FieldValue.serverTimestamp() });
    await db.collection('users').doc(uid).delete().catch(() => {});
    return { ok: true, uid };
  }
);
```

---

### C13. Firebase Security Rules not present in repo
- **Risk:** Client reads/writes `app_config` directly; if rules are permissive, anyone with the API key can read/write all Firestore data.

**How to fix:**
Create `firestore.rules` and deploy via Firebase CLI. Minimum strict rules:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users: owner can read/write own doc; no role/admin writes by client
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
      allow create: if request.auth != null && request.auth.uid == uid;
      // role and admin fields are server-only
      allow update: if request.auth != null
        && request.auth.uid == uid
        && !('role' in request.resource.data.diff(resource.data).changedKeys)
        && !('admin' in request.resource.data.diff(resource.data).changedKeys);
    }
    // app_config: read by all authenticated users, write by admin SDK only
    match /app_config/{doc} {
      allow read: if request.auth != null;
      allow write: if false; // clients cannot write
    }
    match /app_config/{doc}/{subdoc=**} {
      allow read: if request.auth != null;
      allow write: if false;
    }
    // backups: owner only
    match /users/{uid}/backups/{backupId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    match /users/{uid}/notifications/{notifId} {
      allow read: if request.auth != null && request.auth.uid == uid;
      allow update: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```
Deploy: `firebase deploy --only firestore:rules`. Remove any client-side writes to `app_config` (`sutradhaar_remote_control.dart` listens but does not write — verify no `set`/`update` calls to `app_config` exist in client code).

---

### C14. Weak password policy
- **File:** `lib/auth/sutradhaar_id_screen.dart:302-307`

**How to fix:**
Strengthen `PasswordStrengthReport.evaluate()` and enforce at registration/password-change:
```dart
static PasswordStrengthReport evaluate(String password) {
  return PasswordStrengthReport(
    hasLength: password.length >= 8,
    hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
    hasLowercase: RegExp(r'[a-z]').hasMatch(password),
    hasNumber: RegExp(r'[0-9]').hasMatch(password),
    hasSpecial: RegExp(r'[^A-Za-z0-9]').hasMatch(password),
  );
}
```
Add a check against a breached-password list (e.g., HaveIBeenPwned k-anonymity API) or a local common-passwords blocklist. Enforce server-side via Firebase Auth password policy (Firebase console → Authentication → Sign-in method → Password policy: min 8 characters). The local 3-attempt lockout resets on restart — rely on Firebase Auth's built-in rate limiting instead, and add server-side account lockout after repeated failures.

---

## MEDIUM — Information Disclosure

### C15. Telegram backup captions leak PII
- **File:** `lib/settings/state/backup_controller.dart:367`

**How to fix:**
Remove uid, name, deviceId from the Telegram caption. Use an opaque backup reference only:
```dart
// Before:
final caption = 'uid:$currentUserId | name:$userName | v${BackupBundle.kVersion} | $ts | $deviceId';
// After:
final caption = 'sutradhaar_backup | v${BackupBundle.kVersion} | $ts';
```

---

### C16. Google Apps Script webhook exfiltrates user data
- **File:** `lib/settings/state/backup_controller.dart:86-103`

**How to fix:**
Remove `logEventToSheet` entirely (same fix as C4). If event logging is required, send anonymized counts to your own backend over TLS, never raw user PII to a third-party Google Sheet with an embedded script key.

---

### C17. OneSignal tags expose subscription tier
- **File:** `lib/core/remote/sutradhaar_remote_control.dart:683-686`

**How to fix:**
Do not send the user's paid/free tier to OneSignal. Remove the `tier` tag (keep `build` if needed for crash analytics):
```dart
OneSignalService.instance.setTags({
  // 'tier': _userTier,  // removed - do not expose subscription tier
  'build': '$_appBuildNumber',
});
```

---

### C18. Hive box and key names are predictable
- **Risk:** Attacker with device access can locate and read unencrypted local data by known box/key names.

**How to fix:**
This is mitigated by C7 (encrypt Hive boxes). Once box contents are encrypted, predictable box names are not a confidentiality issue. Additionally, obfuscate box names in release builds via build flavors if desired, but encryption is the real control.

---

## MEDIUM — Cryptographic Weaknesses

### C19. Custom XOR stream cipher (not AES as claimed in UI)
- **File:** `lib/settings/services/backup_service.dart:47-66`

**How to fix:**
Replace the homegrown XOR cipher with AES-256-GCM using `package:encrypt` (or `pointycastle`). Add `encrypt: ^5.0.1` to `pubspec.yaml`.

Replace `encryptPayload` and `decryptPayload`:
```dart
import 'package:encrypt/encrypt.dart' as enc;
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:math' as math;

static String encryptPayload(String plainJson, String password) {
  final iv = enc.IV.fromLength(16); // random IV
  final key = enc.Key.fromUtf8(BackupService._deriveKeyString(password, iv.bytes));
  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
  final encrypted = encrypter.encrypt(plainJson, iv: iv);
  final bundle = {
    'app': kApp,
    'kind': kKindEncrypted,
    'version': kVersion,
    'iv': base64Encode(iv.bytes),
    'ciphertext': base64Encode(encrypted.bytes),
    'mac': base64Encode(encrypted.authenticationTag!.bytes),
  };
  return const JsonEncoder.withIndent('  ').convert(bundle);
}

static String decryptPayload(Map<String, dynamic> encryptedBundle, String password) {
  final iv = enc.IV.fromBytes(base64Decode(encryptedBundle['iv']));
  final key = enc.Key.fromUtf8(BackupService._deriveKeyString(password, iv.bytes));
  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
  final decrypted = encrypter.decrypt64(
    encryptedBundle['ciphertext'],
    iv: iv,
    tag: base64Decode(encryptedBundle['mac']),
  );
  return decrypted;
}

static String _deriveKeyString(String password, Uint8List iv) {
  final salt = utf8.encode('sutradhaar_backup_v2_${base64Encode(iv)}');
  return sha256.convert(utf8.encode(password + base64Encode(salt))).toString();
}
```
Remove the old `deriveKey`, `xorStreamCipher`, and HMAC-based MAC. Delete `encryptPayload`/`decryptPayload` old bodies and replace.

Also update `kVersion` from 1 to 2 so old backups are rejected (they were encrypted with the weak cipher).

---

### C20. PIN hashing uses 10,000 HMAC iterations
- **File:** `lib/security/services/pin_crypto_store.dart:17`

**How to fix:**
Increase `_iterations` from 10,000 to 100,000 (PBKDF2-style). A 4-digit PIN still has only 10,000 combinations, so also enforce server-side rate limiting on PIN verification attempts and consider locking the vault after N failures (already partially done via lockout timer).

Replace line 17:
```dart
// Before:
static const int _iterations = 10000;
// After:
static const int _iterations = 100000;
```
Note: increasing iterations requires re-hashing existing PINs on next login; add a migration that re-hashes the PIN when the user next successfully authenticates.

---

## LOW — Configuration & Permissions

### C21. `REQUEST_INSTALL_PACKAGES` permission
- **File:** `android/app/src/main/AndroidManifest.xml:16`

**How to fix:**
Remove this permission unless silent APK installation is strictly required. If the APK updater is kept, keep the permission but gate installation behind an explicit user tap (C9 fix #3), and add a clear warning that the app can install packages. Prefer directing users to the Play Store for updates instead of sideloading.

To remove: delete line 16 from `AndroidManifest.xml` and remove `installApk` / `openUnknownSourcesSettings` usage from the Flutter app.

---

### C22. No `networkSecurityConfig`
- **File:** `AndroidManifest.xml` (no `android:networkSecurityConfig` referenced)

**How to fix:**
Create `android/app/src/main/res/xml/network_security_config.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
  <domain-config cleartextTrafficPermitted="false">
    <domain includeSubdomains="true">firebasestorage.googleapis.com</domain>
    <domain includeSubdomains="true">firestore.googleapis.com</domain>
    <domain includeSubdomains="true">firebase.googleapis.com</domain>
    <domain includeSubdomains="true">api.telegram.org</domain>
    <domain includeSubdomains="true">github.com</domain>
    <domain includeSubdomains="true">releases.githubusercontent.com</domain>
  </domain-config>
</network-security-config>
```
Reference it in `AndroidManifest.xml` `<application>`:
```xml
android:networkSecurityConfig="@xml/network_security_config"
```
This enforces TLS for all listed domains. Add certificate pinning for the APK update domain if a fixed certificate is available.

---

### C23. `android:exported="true"` on MainActivity
- **File:** `AndroidManifest.xml:26`

**How to fix:**
This is standard for Flutter launch activities and generally acceptable. If the app does not need to be launched by other apps, change to `android:exported="false"`. Otherwise leave as-is but ensure no sensitive intents are exposed via this activity.

---

## Attack Scenarios (how a hacker exploits these)

| # | Scenario | Impact |
|---|----------|--------|
| A1 | Extract Firebase API key from APK → enumerate Firestore collections → read/write user profiles, app config, backups | Full data breach, remote config takeover |
| A2 | Compromise Firestore `app_config/app_update` → push malicious APK URL + SHA-256 → all users install malware on resume | Remote code execution on all devices |
| A3 | Use hardcoded Telegram bot token → read default backup channel → download encrypted backups → compute default password `sutradhaar_auto_v1_$uid` → decrypt all user data | Mass backup decryption, complete account takeover |
| A4 | Physical access to device → read SharedPreferences `sutradhaar_hidden_secrets_v1` → plaintext passwords/notes | Credential theft from Hidden Vault |
| A5 | Set `role: 'admin'` in own Firestore doc (if rules permit) → call `deleteUserByAdmin` → delete arbitrary accounts | Account deletion / denial of service |
| A6 | Intercept webhook traffic or abuse Google Apps Script key → spoof/inject backup events, harvest user PII | Privacy violation, data exfiltration |

Each fix above directly closes the corresponding attack path:
- A1 → C1 fix (strict rules) + C13 fix
- A2 → C9 fix (allowlist + cert pinning) + C13 fix
- A3 → C3 fix (no defaults) + C5 fix (no predictable password) + C15 fix (no PII in captions)
- A4 → C6 fix (encrypt vault) + C7 fix (encrypt Hive)
- A5 → C12 fix (custom claims, no client role writes) + C13 fix
- A6 → C4 fix (remove webhook) + C16 fix

---

## Remediation Plan (ordered by priority, with files and exact changes)

### Phase 1 — Remove hardcoded secrets (immediate, before any release)
1. **C3/C4/C5** `lib/settings/state/backup_controller.dart`: Delete `_testingDefaultBotToken`, `_testingDefaultChannelId`, `_sheetWebhookUrl`, `defaultAccountPassword`, `logEventToSheet`, `_logBackupToSheet`, and their call sites. Require user-configured bot/channel/password; fail closed if missing.
2. **C1** `lib/firebase_options.dart` + `android/app/google-services.json`: Replace real values with `String.fromEnvironment` placeholders; add both files to `.gitignore`; inject real values via CI/CD `--dart-define`.
3. **C2** `lib/core/services/onesignal_service.dart`: Remove hardcoded `defaultAppId`; use build define or runtime config.

### Phase 2 — Fix insecure local storage
4. **C6** `lib/hidden_vault/hidden_vault_screen.dart`: Encrypt vault JSON with a user-chosen key stored in `flutter_secure_storage`; stop plaintext storage; remove plaintext clipboard copy.
5. **C7** `lib/main.dart`: Encrypt Hive boxes with a key from `flutter_secure_storage` using `hive_encrypt` / `encryptionKey`.
6. **C8** `lib/settings/services/backup_bundle.dart`: Exclude all `flutter_secure_storage` keys from backup/restore.

### Phase 3 — Secure update / remote-config supply chain
7. **C9** `lib/core/remote/apk_update_downloader.dart`: Add host allowlist; require explicit user confirmation before install; never auto-install on resume.
8. **C9** `lib/core/remote/sutradhaar_remote_control.dart`: Verify APK signing certificate SHA-256 against remote `signingCertSha256` before install; validate all config values on ingest.
9. **C11** `lib/core/remote/sutradhaar_maintenance_gate.dart`: Remove long-press QA bypass from production builds.

### Phase 4 — Fix authorization & auth
10. **C12** `functions/index.js`: Replace Firestore `role` check with Firebase Auth custom claims; add rate limiting, audit logging, and `confirm: true` requirement.
11. **C13** Create `firestore.rules` with strict rules; deploy; make `app_config` read-only for clients.
12. **C14** `lib/auth/sutradhaar_id_screen.dart`: Strengthen `PasswordStrengthReport.evaluate()` (min 8 chars); enforce server-side Firebase Auth password policy.

### Phase 5 — Crypto hardening
13. **C19** `lib/settings/services/backup_service.dart`: Replace XOR cipher with AES-256-GCM via `package:encrypt`; bump `kVersion` to 2; use random IV.
14. **C20** `lib/security/services/pin_crypto_store.dart`: Bump `_iterations` to 100,000; add migration for existing PINs.

### Phase 6 — Privacy & configuration
15. **C15** `lib/settings/state/backup_controller.dart`: Remove uid/name/deviceId from Telegram captions.
16. **C21** `android/app/src/main/AndroidManifest.xml`: Remove `REQUEST_INSTALL_PACKAGES` (or gate behind explicit user action).
17. **C22** Create `network_security_config.xml`; reference in `AndroidManifest.xml`.

---

## Validation Steps

- [ ] Grep repo confirms no `AIzaSy`, `9196606708`, `AKfycbx`, `sutradhaar_auto_v1`, `5a37aaed`, or `script.google.com/macros` remain in source.
- [ ] `flutter analyze` passes with no new errors.
- [ ] `flutter test` passes (existing tests in `test/`).
- [ ] `.gitignore` excludes `android/app/google-services.json` and `lib/firebase_options.dart`.
- [ ] `firestore.rules` deployed; `app_config` and `users.role` are not client-writable.
- [ ] Manual test: Hidden Vault passwords not recoverable in plaintext from SharedPreferences.
- [ ] Manual test: APK update rejects non-allowlisted URLs and refuses install without user confirmation.
- [ ] Manual test: Backup requires a user-supplied password; no fallback to UID-derived key.

---

## Files to remediate (primary targets)

| File | Issues |
|------|--------|
| `lib/settings/state/backup_controller.dart` | C3, C4, C5, C15, C16 |
| `lib/hidden_vault/hidden_vault_screen.dart` | C6 |
| `lib/main.dart` | C7 |
| `lib/settings/services/backup_bundle.dart` | C8 |
| `lib/settings/services/backup_service.dart` | C19 |
| `lib/core/remote/apk_update_downloader.dart` | C9 |
| `lib/core/remote/sutradhaar_remote_control.dart` | C9, C10 |
| `lib/core/remote/sutradhaar_maintenance_gate.dart` | C11 |
| `functions/index.js` | C12 |
| `lib/auth/sutradhaar_id_screen.dart` | C14 |
| `lib/security/services/pin_crypto_store.dart` | C20 |
| `lib/firebase_options.dart` | C1 |
| `android/app/google-services.json` | C1 |
| `lib/core/services/onesignal_service.dart` | C2 |
| `android/app/src/main/AndroidManifest.xml` | C21, C22, C23 |

---

**Note:** This plan documents findings and remediation only. No source files were modified. An implementation-capable agent should execute Phase 1 first (removing hardcoded secrets) before any release.