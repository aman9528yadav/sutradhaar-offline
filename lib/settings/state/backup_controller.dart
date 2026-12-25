import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../services/backup_bundle.dart';
import '../services/backup_catalog.dart';
import '../services/telegram_client.dart';

class BackupController extends ChangeNotifier {
  static const String _botTokenKey = 'sutradhaar_telegram_bot_token_v1';
  static const String _channelIdKey = 'sutradhaar_telegram_channel_id_v1';
  static const String _autoBackupKey = 'sutradhaar_auto_backup_enabled_v1';
  static const String _includeFilesKey = 'sutradhaar_backup_include_files_v1';
  static const String _lastAutoBackupKey = 'sutradhaar_last_auto_backup_ms_v1';
  static const String _savedPasswordKey = 'sutradhaar_backup_saved_password_v1';
  static const String _customPwdEnabledKey = 'sutradhaar_backup_custom_pwd_v1';

  /// Optional callback fired after a successful restore so live controllers
  /// (like CalendarController) reload immediately without an app restart.
  static VoidCallback? onDataRestored;

  /// Automatic account-bound encryption key for passwordless backups.
  static String defaultAccountPassword(String uid) => 'sutradhaar_auto_v1_$uid';

  // TODO(security): Testing defaults only. Move to Firebase Cloud Functions before production launch.
  static const String _testingDefaultBotToken =
      '9196606708:AAFncdchSmEcPIbaTv0MPLRJnHlwZq3KdQ8';
  static const String _testingDefaultChannelId = '-1004349171231';
  static const String _sheetWebhookUrl =
      'https://script.google.com/macros/s/AKfycbxSk9QJBKLhaZolmW8F821gh8TYpX0C85wPTF2uPlTeb7vhDI-rAhamD8VUUnrhHRFg/exec';

  static Future<void> logEventToSheet({
    required String event,
    String fileName = '',
    int size = 0,
    String deviceId = '',
    bool hasCustomPassword = false,
    int messageId = 0,
  }) async {
    try {
      // Wait briefly on login so Firestore populates the real tier & validity.
      if (event == 'login') {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      final user = FirebaseAuth.instance.currentUser;
      final remote = SutradhaarRemoteControl.instance;

      String resolvedDevice = deviceId;
      if (resolvedDevice.isEmpty) {
        try {
          final info = DeviceInfoPlugin();
          if (Platform.isAndroid) {
            final a = await info.androidInfo;
            resolvedDevice = '${a.brand}_${a.model}'.replaceAll(' ', '_');
          } else {
            resolvedDevice = Platform.operatingSystem;
          }
        } catch (_) {
          resolvedDevice = Platform.operatingSystem;
        }
      }

      String appVersion = '';
      try {
        final pkg = await PackageInfo.fromPlatform();
        appVersion = '${pkg.version}+${pkg.buildNumber}';
      } catch (_) {}

      final sizeLabel =
          size > 0 ? '${(size / 1024).toStringAsFixed(1)} KB' : '';

      final now = DateTime.now();
      final h = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final min = now.minute.toString().padLeft(2, '0');
      final ampm = now.hour >= 12 ? 'PM' : 'AM';
      final localDate = '${now.day}/${now.month}/${now.year} $h:$min $ampm';

      await http.post(
        Uri.parse(_sheetWebhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'date': localDate,
          'event': event,
          'userId': user?.uid ?? '',
          'email': user?.email ?? '',
          'name': user?.displayName ?? '',
          'tier': remote.userTier,
          'validity': remote.validUntilFormattedLabel,
          'appVersion': appVersion,
          'fileName': fileName,
          'size': sizeLabel,
          'deviceId': resolvedDevice,
          'hasCustomPassword': hasCustomPassword,
          'messageId': messageId,
        }),
      );
    } catch (_) {}
  }

  Future<void> _logBackupToSheet(BackupCatalogEntry entry) => logEventToSheet(
        event: 'backup',
        fileName: entry.fileName,
        size: entry.size,
        deviceId: entry.deviceId,
        hasCustomPassword: entry.hasCustomPassword,
        messageId: entry.messageId,
      );

  final TelegramClient _telegram;
  final FlutterSecureStorage _secureStorage;

  BackupController({
    TelegramClient? telegram,
    FlutterSecureStorage? secureStorage,
  })  : _telegram = telegram ?? const TelegramClient(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  String _botToken = '';
  String _channelId = '';
  bool _autoBackupEnabled = false;
  bool _includeFiles = true;
  bool _customPasswordEnabled = false;
  bool _busy = false;
  String? _statusMessage;
  bool _statusIsError = false;
  List<BackupCatalogEntry> _catalog = const <BackupCatalogEntry>[];

  String get botToken => _botToken;
  String get channelId => _channelId;
  bool get autoBackupEnabled => _autoBackupEnabled;
  bool get includeFiles => _includeFiles;
  bool get customPasswordEnabled => _customPasswordEnabled;
  bool get busy => _busy;
  String? get statusMessage => _statusMessage;
  bool get statusIsError => _statusIsError;
  List<BackupCatalogEntry> get catalog => List.unmodifiable(_catalog);

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> load() async {
    try {
      _botToken = await _secureStorage.read(key: _botTokenKey) ?? '';
    } catch (_) {}
    if (_botToken.isEmpty) _botToken = _testingDefaultBotToken;
    try {
      final prefs = await SharedPreferences.getInstance();
      _channelId = prefs.getString(_channelIdKey) ?? '';
      _autoBackupEnabled = prefs.getBool(_autoBackupKey) ?? false;
      _includeFiles = prefs.getBool(_includeFilesKey) ?? true;
      _customPasswordEnabled = prefs.getBool(_customPwdEnabledKey) ?? false;
    } catch (_) {}
    if (_channelId.isEmpty) _channelId = _testingDefaultChannelId;
    await refreshCatalog();
  }

  Future<void> setIncludeFiles(bool value) async {
    _includeFiles = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_includeFilesKey, value);
    notifyListeners();
  }

  Future<bool> setCustomPasswordEnabled(
    bool enabled, {
    String password = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (enabled && password.length < 4) {
      _setStatus('Password must be at least 4 characters.', isError: true);
      return false;
    }
    _customPasswordEnabled = enabled;
    await prefs.setBool(_customPwdEnabledKey, enabled);
    if (enabled) {
      await _secureStorage.write(key: _savedPasswordKey, value: password);
      _setStatus('Password protection enabled (More Secure).');
    } else {
      await _secureStorage.delete(key: _savedPasswordKey);
      _setStatus('Default passwordless backup mode enabled.');
    }
    notifyListeners();
    return true;
  }

  /// Always backs up on sign-out (uses saved custom password if enabled,
  /// otherwise the automatic account-bound key).
  Future<bool> autoBackupOnSignOut() async {
    await load();
    if (currentUserId.isEmpty) return false;
    final pwd = _customPasswordEnabled
        ? (await _secureStorage.read(key: _savedPasswordKey) ?? '')
        : defaultAccountPassword(currentUserId);
    if (pwd.length < 4) return false;
    final ok = await backupNow(
      botToken: _botToken,
      channelId: _channelId,
      password: pwd,
    );
    if (ok) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastAutoBackupKey, DateTime.now().millisecondsSinceEpoch);
    }
    return ok;
  }

  /// Silently restores the latest passwordless backup on fresh login.
  /// If the backup uses a custom password, fails safely with zero data loss.
  Future<bool> trySilentAutoRestore() async {
    await load();
    if (currentUserId.isEmpty || _catalog.isEmpty) return false;
    try {
      final bytes = await _telegram.downloadFile(
        botToken: _botToken,
        fileId: _catalog.first.fileId,
      );
      return await _restoreBytes(
        bytes,
        defaultAccountPassword(currentUserId),
        merge: false,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> setAutoBackup(bool enabled, {required String password}) async {
    if (enabled && password.length < 4) {
      _setStatus('Enter your encryption password (min 4 chars) to enable auto backup.', isError: true);
      return false;
    }
    _autoBackupEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoBackupKey, enabled);
    if (enabled) {
      await _secureStorage.write(key: _savedPasswordKey, value: password);
      _setStatus('Auto backup enabled (every 24h & before sign-out).');
    } else {
      await _secureStorage.delete(key: _savedPasswordKey);
      _setStatus('Auto backup disabled.');
    }
    notifyListeners();
    return true;
  }

  /// Runs a silent backup when auto-backup is ON and either `force` is true
  /// (e.g. before sign-out) or at least 24 hours passed since the last backup.
  Future<bool> runAutoBackupIfDue({bool force = false}) async {
    await load();
    if (!_autoBackupEnabled || currentUserId.isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastAutoBackupKey) ?? 0;
    final due = DateTime.now().millisecondsSinceEpoch - lastMs >=
        const Duration(hours: 24).inMilliseconds;
    if (!force && !due) return false;
    final savedPassword = await _secureStorage.read(key: _savedPasswordKey) ?? '';
    if (savedPassword.length < 4) return false;
    final ok = await backupNow(
      botToken: _botToken,
      channelId: _channelId,
      password: savedPassword,
    );
    if (ok) {
      await prefs.setInt(_lastAutoBackupKey, DateTime.now().millisecondsSinceEpoch);
    }
    return ok;
  }

  static const int kMaxCloudBackups = 4;

  Future<void> refreshCatalog() async {
    if (currentUserId.isEmpty) {
      _catalog = const <BackupCatalogEntry>[];
      _setStatus('Sign in to load backups for your account.', isError: true);
      return;
    }
    try {
      final loaded = await BackupCatalog.loadForUser(currentUserId);
      _catalog = loaded.length > kMaxCloudBackups
          ? loaded.take(kMaxCloudBackups).toList()
          : loaded;
      if (_catalog.isEmpty) {
        _setStatus('No backups found for this account yet.');
      } else {
        _statusMessage = null;
        _statusIsError = false;
      }
    } catch (e) {
      _setStatus('Failed to load backups: $e', isError: true);
    }
    notifyListeners();
  }

  Future<void> saveConfig({
    required String botToken,
    required String channelId,
  }) async {
    _botToken = botToken.trim();
    _channelId = channelId.trim();
    await _secureStorage.write(key: _botTokenKey, value: _botToken);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_channelIdKey, _channelId);
    notifyListeners();
  }

  Future<String> _getDeviceId() async {
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        return '${a.brand}_${a.model}'.replaceAll(' ', '_');
      }
    } catch (_) {}
    return Platform.operatingSystem;
  }

  void _setStatus(String message, {bool isError = false}) {
    _statusMessage = message;
    _statusIsError = isError;
    notifyListeners();
  }

  Future<bool> backupNow({
    required String botToken,
    required String channelId,
    required String password,
  }) async {
    if (currentUserId.isEmpty) {
      _setStatus('Sign in first to tie this backup to your account.', isError: true);
      return false;
    }
    if (botToken.trim().isEmpty || channelId.trim().isEmpty) {
      _setStatus('Enter both Bot Token and Private Channel Chat ID.', isError: true);
      return false;
    }
    if (password.length < 4) {
      _setStatus('Backup password must be at least 4 characters.', isError: true);
      return false;
    }

    _busy = true;
    _setStatus('Encrypting full app data...');
    try {
      await saveConfig(botToken: botToken, channelId: channelId);
      final deviceId = await _getDeviceId();
      final archive = await BackupBundle.createEncryptedArchive(
        userId: currentUserId,
        deviceId: deviceId,
        password: password,
        includeFiles: _includeFiles,
      );

      final ts = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
      final shortUid = currentUserId.length > 8
          ? currentUserId.substring(0, 8)
          : currentUserId;
      final fileName = 'sutradhaar_${shortUid}_$ts.sbak';
      final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
      final caption =
          'uid:$currentUserId | name:$userName | v${BackupBundle.kVersion} | $ts | $deviceId';

      _setStatus('Uploading encrypted backup...');
      final uploaded = await _telegram.sendDocument(
        botToken: _botToken,
        chatId: _channelId,
        bytes: archive,
        fileName: fileName,
        caption: caption,
      );

      final entry = BackupCatalogEntry(
        fileId: uploaded.fileId,
        messageId: uploaded.messageId,
        date: DateTime.now().toUtc().toIso8601String(),
        fileName: uploaded.fileName,
        size: uploaded.size,
        channelId: _channelId,
        userId: currentUserId,
        deviceId: deviceId,
        hasCustomPassword: password != defaultAccountPassword(currentUserId),
      );
      await BackupCatalog.addEntry(entry);
      unawaited(_logBackupToSheet(entry));
      _catalog = await BackupCatalog.loadForUser(currentUserId);
      _setStatus('Backup saved to Cloud.');
      return true;
    } catch (e) {
      _setStatus(e.toString(), isError: true);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> restoreFromTelegram({
    required BackupCatalogEntry entry,
    required String password,
    bool merge = false,
  }) async {
    if (_botToken.isEmpty) {
      _setStatus('Enter your Bot Token first.', isError: true);
      return false;
    }
    final effectivePwd = password.isNotEmpty
        ? password
        : defaultAccountPassword(currentUserId);
    _busy = true;
    _setStatus('Downloading backup from Cloud...');
    try {
      final bytes = await _telegram.downloadFile(
        botToken: _botToken,
        fileId: entry.fileId,
      );
      return await _restoreBytes(bytes, effectivePwd, merge: merge);
    } catch (e) {
      _setStatus(e.toString(), isError: true);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> restoreFromBytes({
    required Uint8List bytes,
    required String password,
    bool merge = false,
  }) async {
    final effectivePwd = password.isNotEmpty
        ? password
        : defaultAccountPassword(currentUserId);
    _busy = true;
    try {
      return await _restoreBytes(bytes, effectivePwd, merge: merge);
    } catch (e) {
      _setStatus(e.toString(), isError: true);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> _restoreBytes(
    Uint8List bytes,
    String password, {
    bool merge = false,
  }) async {
    _setStatus('Decrypting & validating backup...');
    final bundle = BackupBundle.parseAndValidateArchive(
      archiveBytes: bytes,
      password: password,
      currentUserId: currentUserId,
    );
    _setStatus('Restoring app data (with rollback protection)...');
    final deviceId = await _getDeviceId();
    await BackupBundle.restoreWithRollback(
      bundle: bundle,
      currentUserId: currentUserId,
      deviceId: deviceId,
      merge: merge,
    );
    _setStatus('Restored successfully.');
    onDataRestored?.call();
    return true;
  }
}
