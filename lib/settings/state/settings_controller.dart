import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_models.dart';
import '../services/backup_service.dart';
import '../services/feedback_service.dart';
import '../theme/sutradhaar_theme.dart';
import '../../core/theme/theme_controller.dart';

class ToastMessage {
  final String text;
  final bool isError;

  const ToastMessage({required this.text, this.isError = false});
}

class SettingsController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_settings_v1';

  SutradhaarSettingsState _state = SutradhaarSettingsState(
    colorMode: ThemeController.instance.isDark
        ? AppColorMode.dark
        : AppColorMode.light,
  );
  ToastMessage? _toast;
  Timer? _toastTimer;

  SutradhaarSettingsState get state => _state;
  SutradhaarThemeTokens get tokens => SutradhaarThemeTokens.fromState(_state);
  ToastMessage? get toast => _toast;

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _state = SutradhaarSettingsState.fromJson(decoded);
        notifyListeners();
      }
    } catch (_) {
      // Fallback to default state if storage is unavailable or corrupted.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_state.toJson()));
    } catch (_) {
      // Non-blocking persistence failure handling.
    }
  }

  void showToast(
    String text, {
    bool isError = false,
    FeedbackKind feedback = FeedbackKind.selection,
  }) {
    _toastTimer?.cancel();
    _toast = ToastMessage(text: text, isError: isError);
    notifyListeners();

    FeedbackService.trigger(
      kind: isError ? FeedbackKind.error : feedback,
      hapticsEnabled: _state.hapticFeedback,
      soundEnabled: _state.soundEffects,
    );

    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    if (_toast != null) {
      _toast = null;
      notifyListeners();
    }
  }

  void updateState(
    SutradhaarSettingsState nextState, {
    String? toastText,
    FeedbackKind feedback = FeedbackKind.selection,
  }) {
    _state = nextState;
    notifyListeners();
    _persist();

    if (toastText != null) {
      showToast(toastText, feedback: feedback);
    } else {
      FeedbackService.trigger(
        kind: feedback,
        hapticsEnabled: _state.hapticFeedback,
        soundEnabled: _state.soundEffects,
      );
    }
  }

  void toggleColorMode() {
    final nextMode = _state.colorMode == AppColorMode.light
        ? AppColorMode.dark
        : AppColorMode.light;
    updateState(
      _state.copyWith(colorMode: nextMode),
      toastText: nextMode == AppColorMode.dark
          ? 'Dark Mode enabled'
          : 'Light Mode enabled',
      feedback: FeedbackKind.light,
    );
    unawaited(
      ThemeController.instance.setDarkMode(nextMode == AppColorMode.dark),
    );
  }

  /// Full local backup of ALL app data (SharedPreferences) -> saved JSON file.
  /// Opens the system file manager so the user picks where to save it.
  /// NOT encrypted; flutter_secure_storage + on-disk attachments not included.
  Future<void> backupNow({String? password}) async {
    try {
      final BackupExport export =
          await BackupService.exportBackup(password: password);
      final String stamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final String filename = (password != null && password.isNotEmpty)
          ? 'sutradhaar_encrypted_backup_$stamp.json'
          : 'sutradhaar_backup_$stamp.json';

      final Uri? savedPath = await FilePicker.saveFile(
        dialogTitle: 'Save Sutradhaar Backup',
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: <String>['json'],
        bytes: utf8.encode(export.json),
      );

      if (savedPath == null) return;

      showToast(
        (password != null && password.isNotEmpty)
            ? 'Encrypted backup saved (${export.keyCount} items).'
            : 'Backup saved (${export.keyCount} items).',
        feedback: FeedbackKind.success,
      );
    } catch (e) {
      showToast('Backup failed: $e', isError: true);
    }
  }

  Future<String?> pickBackupFileContent() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['json'],
      );
      if (files.isEmpty) return null;

      final PlatformFile picked = files.single;
      if (picked.path != null) {
        return await File(picked.path!).readAsString();
      }
      return utf8.decode(await picked.readAsBytes());
    } catch (e) {
      showToast('Could not read backup file', isError: true);
    }
    return null;
  }

  Future<bool> processRestore(String rawJson, {String? password}) async {
    try {
      try {
        final BackupExport snapshot = await BackupService.exportBackup();
        final Directory dir = await getTemporaryDirectory();
        final File snap = File(
          '${dir.path}/sutradhaar_pre_restore_${DateTime.now().millisecondsSinceEpoch}.json',
        );
        await snap.writeAsString(snapshot.json);
      } catch (_) {}

      final BackupRestore restored =
          await BackupService.restoreBackup(rawJson, password: password);

      await loadFromStorage();
      notifyListeners();

      showToast(
        'Restored ${restored.keysRestored} items. Restart app to reload all modules.',
        feedback: FeedbackKind.success,
      );
      return true;
    } on FormatException catch (e) {
      if (e.message == 'ENCRYPTED_BACKUP_PASSWORD_REQUIRED') {
        rethrow;
      }
      showToast(e.message, isError: true);
      return false;
    } catch (e) {
      showToast('Restore failed: $e', isError: true);
      return false;
    }
  }

  double _docsStorageBytes = 0;
  double _cacheStorageBytes = 0;
  double _appDataStorageBytes = 0;
  bool _isLoadingStorage = false;

  double get docsStorageBytes => _docsStorageBytes;
  double get cacheStorageBytes => _cacheStorageBytes;
  double get appDataStorageBytes => _appDataStorageBytes;
  double get totalStorageBytes =>
      _docsStorageBytes + _cacheStorageBytes + _appDataStorageBytes;
  bool get isLoadingStorage => _isLoadingStorage;

  String formatBytes(double bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '${bytes.toStringAsFixed(0)} B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> calculateRealStorage() async {
    _isLoadingStorage = true;
    notifyListeners();
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final docSize = await _getDirSize(docDir);

      final cacheDir = await getTemporaryDirectory();
      final cacheSize = await _getDirSize(cacheDir);

      final supportDir = await getApplicationSupportDirectory();
      final supportSize = await _getDirSize(supportDir);

      _docsStorageBytes = docSize.toDouble();
      _cacheStorageBytes = cacheSize.toDouble();
      _appDataStorageBytes = supportSize.toDouble();

      if (_state.autoClearCache50MB && _cacheStorageBytes > 50 * 1024 * 1024) {
        await clearCache(silent: true);
        showToast('Auto-cleared temporary cache (exceeded 50 MB)',
            feedback: FeedbackKind.success);
      }
    } catch (_) {
    } finally {
      _isLoadingStorage = false;
      notifyListeners();
    }
  }

  static Future<int> _getDirSize(Directory dir) async {
    int total = 0;
    if (!await dir.exists()) return 0;
    try {
      await for (final FileSystemEntity entity
          in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
    } catch (_) {}
    return total;
  }

  Future<void> clearCache({bool silent = false}) async {
    try {
      final cacheDir = await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        await for (final entity in cacheDir.list(recursive: false)) {
          if (entity is File) {
            await entity.delete();
          } else if (entity is Directory) {
            await entity.delete(recursive: true);
          }
        }
      }
      _cacheStorageBytes = 0;
      notifyListeners();
      if (!silent) {
        showToast('Cache files cleared successfully',
            feedback: FeedbackKind.success);
      }
    } catch (e) {
      if (!silent) {
        showToast('Failed to clear cache: $e', isError: true);
      }
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}
