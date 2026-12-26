import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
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
    await _loadCheckpoint();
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
  static const int kChunkBytes = 15 * 1024 * 1024; // 15 MB per Telegram part
  static const String _backupCheckpointKey = 'sutradhaar_backup_checkpoint_v1';

  double? _transferProgress;
  String _transferLabel = '';
  bool _cancelRequested = false;
  Map<String, dynamic>? _backupCheckpoint;

  double? get transferProgress => _transferProgress;
  String get transferLabel => _transferLabel;
  bool get hasBackupCheckpoint => _backupCheckpoint != null;
  int get checkpointDoneParts =>
      (_backupCheckpoint?['completedPartIds'] as List?)?.length ?? 0;
  int get checkpointTotalParts =>
      (_backupCheckpoint?['totalParts'] as num?)?.toInt() ?? 0;

  void cancelTransfer() {
    _cancelRequested = true;
    _setStatus('Pausing at current checkpoint...');
  }

  Future<void> _loadCheckpoint() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_backupCheckpointKey);
      if (raw != null && raw.isNotEmpty) {
        _backupCheckpoint = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      }
    } catch (_) {}
  }

  Future<void> _saveCheckpoint(Map<String, dynamic>? cp) async {
    _backupCheckpoint = cp;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (cp == null) {
        await prefs.remove(_backupCheckpointKey);
      } else {
        await prefs.setString(_backupCheckpointKey, jsonEncode(cp));
      }
    } catch (_) {}
  }

  Future<T> _withRetry<T>(Future<T> Function() fn, {int maxAttempts = 3}) async {
    Object? lastErr;
    for (int i = 0; i < maxAttempts; i++) {
      if (_cancelRequested) throw Exception('Paused by user (checkpoint saved).');
      try {
        return await fn();
      } catch (e) {
        lastErr = e;
        if (i + 1 < maxAttempts) {
          await Future<void>.delayed(Duration(seconds: 1 + i));
        }
      }
    }
    throw lastErr ?? Exception('Transfer failed');
  }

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
    bool resumeFromCheckpoint = false,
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
    _cancelRequested = false;
    _transferProgress = 0.05;
    _transferLabel = 'Encrypting app data...';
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
      final rng = Random.secure();
      final sessionId = (resumeFromCheckpoint &&
              _backupCheckpoint?['sessionId'] is String)
          ? _backupCheckpoint!['sessionId'] as String
          : List<int>.generate(8, (_) => rng.nextInt(256))
              .map((b) => b.toRadixString(16).padLeft(2, '0'))
              .join();

      final totalBytes = archive.length;
      final totalParts = (totalBytes / kChunkBytes).ceil().clamp(1, 999);

      if (totalParts == 1) {
        final fileName = 'sutradhaar_${sessionId.substring(0, 8)}_$ts.sbak';
        final caption = 'sid:$sessionId | v${BackupBundle.kVersion} | $ts';
        _transferProgress = 0.35;
        _transferLabel =
            'Uploading (${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB)...';
        _setStatus('Uploading encrypted backup...');
        final uploaded = await _withRetry(() => _telegram.sendDocument(
              botToken: _botToken,
              chatId: _channelId,
              bytes: archive,
              fileName: fileName,
              caption: caption,
            ));
        _transferProgress = 1.0;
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
        await _saveCheckpoint(null);
        unawaited(_logBackupToSheet(entry));
        _catalog = await BackupCatalog.loadForUser(currentUserId);
        _setStatus('Backup saved to Cloud.');
        return true;
      }

      final completedPartIds = resumeFromCheckpoint &&
              _backupCheckpoint?['completedPartIds'] is List
          ? List<String>.from(_backupCheckpoint!['completedPartIds'] as List)
          : <String>[];
      int? firstMsgId = resumeFromCheckpoint
          ? (_backupCheckpoint?['firstMessageId'] as num?)?.toInt()
          : null;

      for (int i = completedPartIds.length; i < totalParts; i++) {
        if (_cancelRequested) {
          throw Exception('Paused at part ${i + 1}/$totalParts (checkpoint saved).');
        }
        final start = i * kChunkBytes;
        final end = (start + kChunkBytes > totalBytes)
            ? totalBytes
            : start + kChunkBytes;
        final chunk = Uint8List.sublistView(archive, start, end);
        final partName =
            'sutradhaar_${sessionId.substring(0, 8)}_p${i + 1}of${totalParts}_$ts.sbak';
        final partCaption =
            'sid:$sessionId | part ${i + 1}/$totalParts | v${BackupBundle.kVersion} | $ts';

        _transferProgress = i / totalParts;
        _transferLabel =
            'Uploading part ${i + 1} of $totalParts (${(end / (1024 * 1024)).toStringAsFixed(1)} / ${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB)';
        _setStatus(_transferLabel);

        final uploaded = await _withRetry(() => _telegram.sendDocument(
              botToken: _botToken,
              chatId: _channelId,
              bytes: chunk,
              fileName: partName,
              caption: partCaption,
            ));
        firstMsgId ??= uploaded.messageId;
        completedPartIds.add(uploaded.fileId);
        await _saveCheckpoint({
          'sessionId': sessionId,
          'totalParts': totalParts,
          'completedPartIds': completedPartIds,
          'firstMessageId': firstMsgId,
        });
      }

      _transferProgress = 1.0;
      final entry = BackupCatalogEntry(
        fileId: completedPartIds.first,
        messageId: firstMsgId ?? DateTime.now().millisecondsSinceEpoch,
        date: DateTime.now().toUtc().toIso8601String(),
        fileName: 'sutradhaar_${sessionId.substring(0, 8)}_$ts.sbak',
        size: totalBytes,
        channelId: _channelId,
        userId: currentUserId,
        deviceId: deviceId,
        hasCustomPassword: password != defaultAccountPassword(currentUserId),
        partFileIds: completedPartIds,
      );
      await BackupCatalog.addEntry(entry);
      await _saveCheckpoint(null);
      unawaited(_logBackupToSheet(entry));
      _catalog = await BackupCatalog.loadForUser(currentUserId);
      _setStatus('Multi-part backup ($totalParts parts) saved to Cloud.');
      return true;
    } catch (e) {
      _setStatus(e.toString(), isError: true);
      return false;
    } finally {
      _busy = false;
      _transferProgress = null;
      _transferLabel = '';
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
    _cancelRequested = false;
    _transferProgress = 0.05;
    _transferLabel = 'Downloading backup from Cloud...';
    _setStatus('Downloading backup from Cloud...');
    try {
      Uint8List bytes;
      if (entry.partFileIds.isEmpty) {
        bytes = await _withRetry(() => _telegram.downloadFile(
              botToken: _botToken,
              fileId: entry.fileId,
            ));
        _transferProgress = 0.85;
      } else {
        final builder = BytesBuilder(copy: false);
        final total = entry.partFileIds.length;
        for (int i = 0; i < total; i++) {
          _transferProgress = i / total;
          _transferLabel = 'Downloading part ${i + 1} of $total...';
          _setStatus(_transferLabel);
          final partBytes = await _withRetry(() => _telegram.downloadFile(
                botToken: _botToken,
                fileId: entry.partFileIds[i],
              ));
          builder.add(partBytes);
        }
        bytes = builder.toBytes();
        _transferProgress = 0.95;
      }
      _transferLabel = 'Decrypting & restoring data...';
      return await _restoreBytes(bytes, effectivePwd, merge: merge);
    } catch (e) {
      _setStatus(e.toString(), isError: true);
      return false;
    } finally {
      _busy = false;
      _transferProgress = null;
      _transferLabel = '';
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
