import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_calendar_panchang/core/remote/apk_update_downloader.dart';
import 'package:flutter_calendar_panchang/core/remote/sutradhaar_maintenance_gate.dart';
import 'package:flutter_calendar_panchang/core/remote/sutradhaar_remote_control.dart';
import 'package:flutter_calendar_panchang/dashboard/state/sutradhaar_controller.dart';
import 'package:flutter_calendar_panchang/settings/models/settings_models.dart';
import 'package:flutter_calendar_panchang/settings/screens/sutradhaar_settings_shell.dart';
import 'package:flutter_calendar_panchang/settings/state/settings_controller.dart';
import 'package:flutter_calendar_panchang/settings/widgets/app_update_screen.dart';

class _FakeApkPlatformInstaller implements ApkPlatformInstaller {
  bool canInstall = true;
  bool openedSettings = false;
  final List<String> installedPaths = <String>[];

  @override
  Future<bool> canRequestPackageInstalls() async => canInstall;

  @override
  Future<void> openUnknownSourcesSettings() async {
    openedSettings = true;
  }

  @override
  Future<void> installApk(String filePath) async {
    installedPaths.add(filePath);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SutradhaarRemoteControl parses GitHub APK update & custom Whats New', () {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyUpdatePayloadForTest(
        {
          'android': {
            'latestVersionCode': 1,
            'latestVersionName': '1.0.5',
            'minSupportedVersionCode': 1,
            'blockedCodes': <int>[],
            'updateMode': 'optional',
            'directApkUrl': '',
          },
        },
        currentBuildCode: 1,
      );
    });

    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 8,
          'latestVersionName': '1.2.0',
          'minSupportedVersionCode': 5,
          'blockedCodes': [3],
          'rolloutPercent': 100,
          'rolloutPaused': false,
          'updateMode': 'optional',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v1.2.0/app-release.apk',
          'apkSizeMb': 46.5,
          'sha256': 'abc123def456',
          'whatsNew': {
            'headlineEn': 'Faster Panchang & Offline Backup',
            'headlineHi': 'तेज़ पंचांग और ऑफलाइन बैकअप',
            'calloutEn': 'Recommended update for all Android users.',
            'items': [
              {'tag': 'new', 'en': 'One-tap GitHub APK updater', 'hi': ''},
              {'tag': 'security', 'en': 'SHA-256 package check', 'hi': ''},
            ],
          },
        },
      },
      currentBuildCode: 6,
      currentVersionName: '1.1.0',
    );

    expect(remote.isUpdateAvailable, isTrue);
    expect(remote.isOptionalUpdateAvailable, isTrue);
    expect(remote.isForceUpdateRequired, isFalse);
    expect(remote.hasValidDirectApkUrl, isTrue);
    expect(remote.apkSizeMb, 46.5);
    expect(remote.apkSha256, 'abc123def456');
    expect(remote.whatsNew.headlineEn, 'Faster Panchang & Offline Backup');
    expect(remote.whatsNew.items.length, 2);
    expect(
      remote.whatsNew.items.first.tag,
      RemoteReleaseHighlightTag.newFeature,
    );

    // Switching updateMode to forceUpdate locks build 6
    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 8,
          'latestVersionName': '1.2.0',
          'minSupportedVersionCode': 5,
          'blockedCodes': [3],
          'rolloutPercent': 100,
          'rolloutPaused': false,
          'updateMode': 'forceUpdate',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v1.2.0/app-release.apk',
        },
      },
      currentBuildCode: 6,
    );

    expect(remote.isForceUpdateRequired, isTrue);
    expect(remote.isOptionalUpdateAvailable, isFalse);
    expect(remote.hasActiveRootGateBlock, isTrue);
  });

  test('ApkUpdateDownloader streams GitHub APK, verifies SHA-256, and handles mismatch',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sutradhaar_apk_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final payloadBytes = utf8.encode('PK\x03\x04FAKE_ANDROID_APK_BINARY_DATA_12345');
    final expectedSha = sha256.convert(payloadBytes).toString();
    final installer = _FakeApkPlatformInstaller();

    final mockClient = MockClient.streaming((request, bodyStream) async {
      return http.StreamedResponse(
        Stream<List<int>>.fromIterable([
          payloadBytes.sublist(0, 12),
          payloadBytes.sublist(12),
        ]),
        200,
        contentLength: payloadBytes.length,
        headers: {'content-type': 'application/vnd.android.package-archive'},
      );
    });

    final downloader = ApkUpdateDownloader(
      clientFactory: () => mockClient,
      tempDirProvider: () async => tempDir,
      installer: installer,
    );

    await downloader.startDownloadAndInstall(
      url: 'https://github.com/sutradhaar/app/releases/download/v1.2.0/app.apk',
      versionName: '1.2.0',
      versionCode: 8,
      expectedSha256: expectedSha,
    );

    expect(
      downloader.stage,
      ApkDownloadStage.readyToInstall,
      reason: 'err=${downloader.errorMessage}',
    );
    expect(downloader.percentInt, 100);
    expect(downloader.downloadedBytes, payloadBytes.length);
    expect(installer.installedPaths.length, 1);
    expect(File(installer.installedPaths.single).existsSync(), isTrue);

    // Verify mismatch deletes downloaded APK & surfaces security error
    final badDownloader = ApkUpdateDownloader(
      clientFactory: () => mockClient,
      tempDirProvider: () async => tempDir,
      installer: installer,
    );
    await badDownloader.startDownloadAndInstall(
      url: 'https://github.com/sutradhaar/app/releases/download/v1.2.1/bad.apk',
      versionName: '1.2.1',
      versionCode: 9,
      expectedSha256: '0000000000000000000000000000000000000000000000000000000000000000',
    );
    expect(badDownloader.stage, ApkDownloadStage.error);
    expect(badDownloader.errorMessage, contains('checksum'));
    expect(badDownloader.downloadedFilePath, isNull);
  });

  test('ApkUpdateDownloader handles missing install permission and resumes on grant',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sutradhaar_perm_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final payloadBytes = utf8.encode('FAKE_APK_PAYLOAD_FOR_PERMISSION_TEST');
    final expectedSha = sha256.convert(payloadBytes).toString();
    final installer = _FakeApkPlatformInstaller()..canInstall = false;

    final downloader = ApkUpdateDownloader(
      clientFactory: () => MockClient.streaming((req, _) async {
        return http.StreamedResponse(
          Stream<List<int>>.value(payloadBytes),
          200,
          contentLength: payloadBytes.length,
        );
      }),
      tempDirProvider: () async => tempDir,
      installer: installer,
    );

    await downloader.startDownloadAndInstall(
      url: 'https://github.com/sutradhaar/app/releases/download/v1.3.0/app.apk',
      versionName: '1.3.0',
      versionCode: 10,
      expectedSha256: expectedSha,
    );

    expect(
      downloader.stage,
      ApkDownloadStage.permissionRequired,
      reason: 'err=${downloader.errorMessage}',
    );
    expect(installer.installedPaths, isEmpty);

    await downloader.openInstallPermissionSettings();
    expect(installer.openedSettings, isTrue);

    installer.canInstall = true;
    await downloader.onAppResumed();
    expect(downloader.stage, ApkDownloadStage.readyToInstall);
    expect(installer.installedPaths.length, 1);
  });

  testWidgets(
      'OptionalUpdateBanner routes to Settings App Update page on Download tap',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    final bentoCtrl = SutradhaarController();
    final settingsCtrl = SettingsController();
    addTearDown(() {
      bentoCtrl.dispose();
      settingsCtrl.dispose();
      remote.applyUpdatePayloadForTest(
        {'android': {'latestVersionCode': 1, 'minSupportedVersionCode': 1, 'blockedCodes': <int>[]}},
        currentBuildCode: 1,
      );
    });

    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 9,
          'latestVersionName': '1.3.0',
          'minSupportedVersionCode': 1,
          'blockedCodes': <int>[],
          'rolloutPercent': 100,
          'updateMode': 'optional',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v1.3.0/sutradhaar.apk',
          'apkSizeMb': 42.0,
          'whatsNew': {
            'headlineEn': 'New Panchang Widgets',
            'items': [
              {'tag': 'new', 'en': 'Added direct GitHub updater', 'hi': ''},
            ],
          },
        },
      },
      currentBuildCode: 5,
      currentVersionName: '1.0.5',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: bentoCtrl,
          builder: (context, _) {
            if (bentoCtrl.navIndex == 4) {
              return SutradhaarSettingsShell(
                controller: settingsCtrl,
                sutradhaarController: bentoCtrl,
                initialCategory: bentoCtrl.targetSettingsCategory,
              );
            }
            return Scaffold(
              body: OptionalUpdateBanner(
                isDark: false,
                onTapDownload: bentoCtrl.openAppUpdateSettings,
                remote: remote,
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Update v1.3.0 Available'), findsOneWidget);
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();

    expect(bentoCtrl.navIndex, 4);
    expect(bentoCtrl.targetSettingsCategory, SettingsCategoryId.appUpdate);
    expect(find.text('New Panchang Widgets'), findsOneWidget);
    expect(find.text('Added direct GitHub updater'), findsOneWidget);
    expect(find.text('Update Now'), findsOneWidget);
  });

  testWidgets(
      'Force Update locks user inside AppUpdateForceScreen and blocks system back',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyUpdatePayloadForTest(
        {'android': {'latestVersionCode': 1, 'minSupportedVersionCode': 1, 'blockedCodes': <int>[]}},
        currentBuildCode: 1,
      );
    });

    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 12,
          'latestVersionName': '2.0.0',
          'minSupportedVersionCode': 10,
          'blockedCodes': <int>[],
          'rolloutPercent': 100,
          'updateMode': 'forceUpdate',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v2.0.0/sutradhaar.apk',
          'apkSizeMb': 48.2,
          'whatsNew': {
            'headlineEn': 'Critical Security Upgrade',
            'calloutEn': 'You must update to continue.',
            'items': [
              {'tag': 'security', 'en': 'Upgraded vault cryptography', 'hi': ''},
            ],
          },
        },
      },
      currentBuildCode: 5,
      currentVersionName: '1.0.5',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: RemoteMaintenanceRootGate(
          isDark: false,
          child: Scaffold(body: Text('Main Dashboard Content')),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppUpdateForceScreen), findsOneWidget);
    expect(find.text('Required App Update'), findsOneWidget);
    expect(find.text('LOCKED'), findsOneWidget);
    expect(find.text('Critical Security Upgrade'), findsOneWidget);
    expect(find.text('Update Now'), findsOneWidget);
    expect(find.text('Main Dashboard Content'), findsNothing);

    // Attempt system back navigation -> MUST remain locked on Force Update page
    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.byType(AppUpdateForceScreen), findsOneWidget);
    expect(find.text('Required App Update'), findsOneWidget);
    expect(find.text('Main Dashboard Content'), findsNothing);
  });

  testWidgets('Recalled build shows rollback notice and Export Local Backup CTA',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyUpdatePayloadForTest(
        {'android': {'latestVersionCode': 1, 'minSupportedVersionCode': 1, 'blockedCodes': <int>[]}},
        currentBuildCode: 1,
      );
    });

    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 6,
          'latestVersionName': '1.1.0',
          'minSupportedVersionCode': 5,
          'blockedCodes': [7],
          'rolloutPercent': 100,
          'updateMode': 'forceUpdate',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v1.1.0/sutradhaar.apk',
          'rollbackReason': 'Build 7 had a Khata sync regression.',
        },
      },
      currentBuildCode: 7,
      currentVersionName: '1.1.1-buggy',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: RemoteMaintenanceRootGate(
          isDark: true,
          child: Scaffold(body: Text('Main Dashboard Content')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('BUILD RECALLED'), findsOneWidget);
    expect(find.text('Build 7 had a Khata sync regression.'), findsOneWidget);
    expect(find.text('Export Local Backup First'), findsOneWidget);
    expect(find.text('Download Safe Build APK'), findsOneWidget);
  });

  testWidgets(
      'AppUpdateForceScreen shows live download percentage telemetry without overflow on 360dp @ 1.3x',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final installer = _FakeApkPlatformInstaller();
    final remote = SutradhaarRemoteControl.instance;
    final downloader = ApkUpdateDownloader(installer: installer);

    addTearDown(() async {
      await downloader.cancel();
      remote.applyUpdatePayloadForTest(
        {'android': {'latestVersionCode': 1, 'minSupportedVersionCode': 1, 'blockedCodes': <int>[]}},
        currentBuildCode: 1,
      );
    });

    remote.applyUpdatePayloadForTest(
      {
        'android': {
          'latestVersionCode': 15,
          'latestVersionName': '2.1.0',
          'minSupportedVersionCode': 10,
          'blockedCodes': <int>[],
          'rolloutPercent': 100,
          'updateMode': 'forceUpdate',
          'directApkUrl':
              'https://github.com/sutradhaar/app/releases/download/v2.1.0/sutradhaar.apk',
          'apkSizeMb': 45.0,
          'sha256': '1234567890abcdef1234567890abcdef',
          'whatsNew': {
            'headlineEn': 'Deep Progress Test',
            'headlineHi': 'डीप प्रोग्रेस टेस्ट',
            'items': [
              {'tag': 'new', 'en': 'Streaming telemetry', 'hi': 'लाइव प्रगति'},
            ],
          },
        },
      },
      currentBuildCode: 5,
      currentVersionName: '1.0.5',
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          home: AppUpdateForceScreen(
            isDark: false,
            remote: remote,
            downloader: downloader,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Update Now'), findsOneWidget);

    downloader.setStateForTest(
      stage: ApkDownloadStage.downloading,
      downloadedBytes: 22500000,
      totalBytes: 45000000,
      speedBytesPerSec: 4500000,
      estimatedRemaining: const Duration(seconds: 5),
    );
    await tester.pump();

    expect(find.text('Downloading from GitHub…'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Cancel Download'), findsOneWidget);

    await tester.ensureVisible(find.text('Cancel Download'));
    await tester.pump();
    await tester.tap(find.text('Cancel Download'));
    await tester.pump();
    expect(find.text('Update Now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
