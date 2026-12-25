import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

enum ApkDownloadStage {
  idle,
  downloading,
  verifyingSha256,
  permissionRequired,
  readyToInstall,
  installing,
  error,
}

abstract interface class ApkPlatformInstaller {
  Future<bool> canRequestPackageInstalls();
  Future<void> openUnknownSourcesSettings();
  Future<void> installApk(String filePath);
}

class MethodChannelApkPlatformInstaller implements ApkPlatformInstaller {
  const MethodChannelApkPlatformInstaller();

  static const MethodChannel _channel = MethodChannel('sutradhaar/app_updater');

  @override
  Future<bool> canRequestPackageInstalls() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    final ok =
        await _channel.invokeMethod<bool>('canRequestPackageInstalls');
    return ok ?? false;
  }

  @override
  Future<void> openUnknownSourcesSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _channel.invokeMethod<bool>('openUnknownSourcesSettings');
  }

  @override
  Future<void> installApk(String filePath) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw PlatformException(
        code: 'UNSUPPORTED_PLATFORM',
        message: 'APK installation is only supported on Android.',
      );
    }
    await _channel.invokeMethod<bool>('installApk', {'path': filePath});
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

Future<String> computeFileSha256Hex(String filePath) async {
  final sink = _DigestSink();
  final input = sha256.startChunkedConversion(sink);
  final raf = await File(filePath).open();
  try {
    final buffer = Uint8List(256 * 1024);
    while (true) {
      final bytesRead = await raf.readInto(buffer);
      if (bytesRead <= 0) break;
      input.add(
        bytesRead == buffer.length ? buffer : buffer.sublist(0, bytesRead),
      );
    }
    input.close();
  } finally {
    await raf.close();
  }
  return sink.value?.toString() ?? '';
}

Future<String> _computeSha256InIsolate(String filePath) {
  return Isolate.run(() => computeFileSha256Hex(filePath));
}

class ApkUpdateDownloader extends ChangeNotifier {
  ApkUpdateDownloader({
    http.Client Function()? clientFactory,
    Future<Directory> Function()? tempDirProvider,
    ApkPlatformInstaller? installer,
  })  : _clientFactory = clientFactory ?? http.Client.new,
        _tempDirProvider = tempDirProvider ?? getTemporaryDirectory,
        _installer = installer ?? const MethodChannelApkPlatformInstaller();

  static final ApkUpdateDownloader instance = ApkUpdateDownloader();

  final http.Client Function() _clientFactory;
  final Future<Directory> Function() _tempDirProvider;
  final ApkPlatformInstaller _installer;

  ApkDownloadStage _stage = ApkDownloadStage.idle;
  int _downloadedBytes = 0;
  int _totalBytes = 0;
  double _speedBytesPerSec = 0;
  Duration? _estimatedRemaining;
  String? _errorMessage;
  String? _downloadedFilePath;
  int? _activeTargetBuildCode;
  bool _cancelled = false;
  http.Client? _activeClient;
  StreamSubscription<List<int>>? _activeStreamSub;
  Completer<void>? _activeDownloadCompleter;

  ApkDownloadStage get stage => _stage;
  int get downloadedBytes => _downloadedBytes;
  int get totalBytes => _totalBytes;
  double get speedBytesPerSec => _speedBytesPerSec;
  Duration? get estimatedRemaining => _estimatedRemaining;
  String? get errorMessage => _errorMessage;
  String? get downloadedFilePath => _downloadedFilePath;
  int? get activeTargetBuildCode => _activeTargetBuildCode;

  bool get isBusy =>
      _stage == ApkDownloadStage.downloading ||
      _stage == ApkDownloadStage.verifyingSha256 ||
      _stage == ApkDownloadStage.installing;

  bool get isIndeterminate =>
      _stage == ApkDownloadStage.verifyingSha256 ||
      (_stage == ApkDownloadStage.downloading && _totalBytes <= 0);

  double get progress {
    if (_totalBytes <= 0) return 0;
    return (_downloadedBytes / _totalBytes).clamp(0.0, 1.0);
  }

  int get percentInt => (progress * 100).round().clamp(0, 100);

  String get downloadedMbLabel => _formatMb(_downloadedBytes);
  String get totalMbLabel =>
      _totalBytes > 0 ? _formatMb(_totalBytes) : 'Unknown size';

  String get speedLabel {
    if (_speedBytesPerSec <= 0) return '-- MB/s';
    final mbps = _speedBytesPerSec / (1024 * 1024);
    if (mbps >= 0.1) {
      return '${mbps.toStringAsFixed(1)} MB/s';
    }
    final kbps = _speedBytesPerSec / 1024;
    return '${kbps.toStringAsFixed(0)} KB/s';
  }

  String get etaLabel {
    final rem = _estimatedRemaining;
    if (rem == null) return 'Calculating...';
    final secs = rem.inSeconds;
    if (secs <= 1) return '1s left';
    if (secs < 60) return '${secs}s left';
    final mins = secs ~/ 60;
    final remSecs = secs % 60;
    return '${mins}m ${remSecs}s left';
  }

  static String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  void resetError() {
    if (_stage == ApkDownloadStage.error) {
      _stage = ApkDownloadStage.idle;
      _errorMessage = null;
      notifyListeners();
    }
  }

  @visibleForTesting
  void setStateForTest({
    required ApkDownloadStage stage,
    int downloadedBytes = 0,
    int totalBytes = 0,
    double speedBytesPerSec = 0,
    Duration? estimatedRemaining,
    String? errorMessage,
    String? downloadedFilePath,
  }) {
    _stage = stage;
    _downloadedBytes = downloadedBytes;
    _totalBytes = totalBytes;
    _speedBytesPerSec = speedBytesPerSec;
    _estimatedRemaining = estimatedRemaining;
    _errorMessage = errorMessage;
    _downloadedFilePath = downloadedFilePath;
    notifyListeners();
  }

  Future<void> cancel() async {
    _cancelled = true;
    final pending = _activeDownloadCompleter;
    _activeDownloadCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
    final sub = _activeStreamSub;
    _activeStreamSub = null;
    final client = _activeClient;
    _activeClient = null;
    try {
      client?.close();
    } catch (_) {}
    if (sub != null) {
      unawaited(sub.cancel().catchError((_) {}));
    }
    _stage = ApkDownloadStage.idle;
    _downloadedBytes = 0;
    _speedBytesPerSec = 0;
    _estimatedRemaining = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> startDownloadAndInstall({
    required String url,
    required String versionName,
    required int versionCode,
    String expectedSha256 = '',
    double expectedSizeMb = 0,
  }) async {
    if (isBusy) return;

    const allowedHosts = <String>{
      'github.com',
      'releases.githubusercontent.com',
      'objects.githubusercontent.com',
      'play.google.com',
    };
    final trimmedUrl = url.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        !allowedHosts.contains(uri.host.toLowerCase())) {
      _stage = ApkDownloadStage.error;
      _errorMessage =
          'Untrusted or invalid APK link. Must be HTTPS on GitHub Releases or Google Play.';
      notifyListeners();
      return;
    }

    _cancelled = false;
    _errorMessage = null;
    _activeTargetBuildCode = versionCode;
    _downloadedBytes = 0;
    _totalBytes =
        expectedSizeMb > 0 ? (expectedSizeMb * 1024 * 1024).round() : 0;
    _speedBytesPerSec = 0;
    _estimatedRemaining = null;

    File? partFile;
    File? targetFile;
    IOSink? sink;
    http.Client? client;

    try {
      final tempDir = await _tempDirProvider();
      final updatesDir = Directory(
        '${tempDir.path}${Platform.pathSeparator}apk_updates',
      );
      if (!await updatesDir.exists()) {
        await updatesDir.create(recursive: true);
      }

      final safeVersion = versionName.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
      targetFile = File(
        '${updatesDir.path}${Platform.pathSeparator}sutradhaar_v${safeVersion}_$versionCode.apk',
      );
      partFile = File('${targetFile.path}.part');

      // Reuse already-verified APK if exact checksum matches
      if (await targetFile.exists() &&
          expectedSha256.trim().isNotEmpty &&
          await targetFile.length() > 0) {
        _stage = ApkDownloadStage.verifyingSha256;
        notifyListeners();
        final existingPath = targetFile.path;
        final existingHash = await _computeSha256InIsolate(existingPath);
        if (existingHash.toLowerCase() ==
            expectedSha256.trim().toLowerCase()) {
          _downloadedFilePath = targetFile.path;
          final len = await targetFile.length();
          _downloadedBytes = len;
          _totalBytes = len;
          await _proceedToInstall(targetFile.path);
          return;
        } else {
          await targetFile.delete();
        }
      }

      if (await partFile.exists()) {
        await partFile.delete();
      }

      _stage = ApkDownloadStage.downloading;
      notifyListeners();

      client = _clientFactory();
      _activeClient = client;

      final request = http.Request('GET', uri)
        ..followRedirects = true
        ..maxRedirects = 8
        ..headers['Accept'] = 'application/vnd.android.package-archive,*/*'
        ..headers['User-Agent'] = 'Sutradhaar-Android-Updater/1.0';

      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'GitHub download returned HTTP ${response.statusCode}',
          uri: uri,
        );
      }

      final contentType =
          response.headers['content-type']?.toLowerCase() ?? '';
      if (contentType.contains('text/html')) {
        throw const FormatException(
          'Link returned a webpage instead of an APK binary. Use the direct .apk release asset link.',
        );
      }

      final headerLen = response.contentLength ?? 0;
      if (headerLen > 0) {
        _totalBytes = headerLen;
      }

      sink = partFile.openWrite();
      var lastSampleTime = DateTime.now();
      var bytesSinceSample = 0;
      var lastNotifyAt = DateTime.now();

      final completer = Completer<void>();
      _activeDownloadCompleter = completer;
      _activeStreamSub = response.stream.listen(
        (chunk) {
          if (_cancelled) {
            if (!completer.isCompleted) {
              completer.complete();
            }
            return;
          }
          sink!.add(chunk);
          _downloadedBytes += chunk.length;
          bytesSinceSample += chunk.length;

          final now = DateTime.now();
          final sampleElapsedMs = now.difference(lastSampleTime).inMilliseconds;
          if (sampleElapsedMs >= 350) {
            final instantSpeed = bytesSinceSample / (sampleElapsedMs / 1000.0);
            _speedBytesPerSec = _speedBytesPerSec <= 0
                ? instantSpeed
                : (_speedBytesPerSec * 0.65) + (instantSpeed * 0.35);
            if (_totalBytes > 0 && _speedBytesPerSec > 0) {
              final remaining = (_totalBytes - _downloadedBytes).clamp(0, _totalBytes);
              _estimatedRemaining = Duration(
                seconds: (remaining / _speedBytesPerSec).ceil(),
              );
            }
            lastSampleTime = now;
            bytesSinceSample = 0;
          }

          if (now.difference(lastNotifyAt).inMilliseconds >= 90) {
            lastNotifyAt = now;
            notifyListeners();
          }
        },
        onError: (Object err, StackTrace st) {
          if (!completer.isCompleted) {
            completer.completeError(err, st);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        cancelOnError: true,
      );

      await completer.future;
      _activeDownloadCompleter = null;
      await sink.flush();
      await sink.close();
      sink = null;
      _activeStreamSub = null;
      client.close();
      _activeClient = null;
      client = null;

      if (_cancelled) {
        if (await partFile.exists()) {
          await partFile.delete();
        }
        return;
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await partFile.rename(targetFile.path);
      _totalBytes = await targetFile.length();
      _downloadedBytes = _totalBytes;
      _estimatedRemaining = Duration.zero;
      notifyListeners();

      // Verify SHA-256 on background isolate before invoking Android installer
      _stage = ApkDownloadStage.verifyingSha256;
      notifyListeners();

      final targetPath = targetFile.path;
      final actualSha256 = await _computeSha256InIsolate(targetPath);
      if (expectedSha256.trim().isNotEmpty &&
          actualSha256.toLowerCase() != expectedSha256.trim().toLowerCase()) {
        await targetFile.delete();
        _downloadedFilePath = null;
        _stage = ApkDownloadStage.error;
        _errorMessage =
            'Security verification failed: downloaded APK checksum does not match Admin release SHA-256.';
        notifyListeners();
        return;
      }

      _downloadedFilePath = targetFile.path;
      await _proceedToInstall(targetFile.path);
    } catch (e) {
      try {
        await sink?.close();
      } catch (_) {}
      try {
        client?.close();
      } catch (_) {}
      _activeStreamSub = null;
      _activeClient = null;
      try {
        if (partFile != null && await partFile.exists()) {
          await partFile.delete();
        }
      } catch (_) {}

      if (_cancelled) return;
      _stage = ApkDownloadStage.error;
      _errorMessage = _friendlyError(e);
      notifyListeners();
    }
  }

  Future<void> _proceedToInstall(String filePath) async {
    final canInstall = await _installer.canRequestPackageInstalls();
    if (!canInstall) {
      _stage = ApkDownloadStage.permissionRequired;
      notifyListeners();
      return;
    }
    await installDownloadedApk();
  }

  Future<void> openInstallPermissionSettings() async {
    try {
      await _installer.openUnknownSourcesSettings();
    } catch (e) {
      _stage = ApkDownloadStage.error;
      _errorMessage = _friendlyError(e);
      notifyListeners();
    }
  }

  Future<void> installDownloadedApk() async {
    final path = _downloadedFilePath;
    if (path == null || path.isEmpty || !await File(path).exists()) {
      _stage = ApkDownloadStage.error;
      _errorMessage = 'Downloaded APK file was cleared. Please download again.';
      notifyListeners();
      return;
    }

    final canInstall = await _installer.canRequestPackageInstalls();
    if (!canInstall) {
      _stage = ApkDownloadStage.permissionRequired;
      notifyListeners();
      return;
    }

    try {
      _stage = ApkDownloadStage.installing;
      _errorMessage = null;
      notifyListeners();
      await _installer.installApk(path);
      _stage = ApkDownloadStage.readyToInstall;
      notifyListeners();
    } catch (e) {
      _stage = ApkDownloadStage.error;
      _errorMessage = _friendlyError(e);
      notifyListeners();
    }
  }

  Future<void> onAppResumed() async {
    final path = _downloadedFilePath;
    if (path == null || !await File(path).exists()) return;

    if (_stage == ApkDownloadStage.permissionRequired) {
      final granted = await _installer.canRequestPackageInstalls();
      if (granted) {
        await installDownloadedApk();
      }
    } else if (_stage == ApkDownloadStage.installing) {
      _stage = ApkDownloadStage.readyToInstall;
      notifyListeners();
    }
  }

  String _friendlyError(Object err) {
    if (err is SocketException) {
      return 'Network error while downloading from GitHub. Check your internet connection and retry.';
    }
    if (err is PlatformException) {
      return err.message ?? 'Unable to launch Android package installer.';
    }
    if (err is HttpException || err is FormatException) {
      return err.toString();
    }
    return 'Update download failed: $err';
  }
}
