import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_calendar_panchang/dashboard/sutradhaar_part1.dart';
import 'package:flutter_calendar_panchang/security/app_lock_guard.dart';
import 'package:flutter_calendar_panchang/security/localization/app_strings.dart';
import 'package:flutter_calendar_panchang/security/models/security_models.dart';
import 'package:flutter_calendar_panchang/security/screens/lock_screen_view.dart';
import 'package:flutter_calendar_panchang/security/screens/security_dashboard_view.dart';
import 'package:flutter_calendar_panchang/security/services/local_biometric_service.dart';
import 'package:flutter_calendar_panchang/security/services/pin_crypto_store.dart';
import 'package:flutter_calendar_panchang/security/services/screen_privacy_service.dart';
import 'package:flutter_calendar_panchang/security/state/security_controller.dart';
import 'package:flutter_calendar_panchang/security/theme/sutradhaar_theme.dart';
import 'package:flutter_calendar_panchang/security/widgets/app_lock_root.dart';
import 'package:flutter_calendar_panchang/security/widgets/security_sheets.dart';
import 'package:flutter_calendar_panchang/settings/screens/sutradhaar_settings_shell.dart';
import 'package:flutter_calendar_panchang/settings/state/settings_controller.dart';

class _FakeBiometricAuthService implements BiometricAuthService {
  bool available;
  bool deviceCredentialAvailable;
  BiometricAuthResult nextResult;
  BiometricAuthResult nextDeviceCredentialResult;
  Duration delay;
  int callCount = 0;
  int deviceCredentialCallCount = 0;

  _FakeBiometricAuthService({
    this.available = true,
    this.deviceCredentialAvailable = true,
    this.nextResult = const BiometricAuthResult(outcome: BiometricOutcome.success),
    this.nextDeviceCredentialResult =
        const BiometricAuthResult(outcome: BiometricOutcome.success),
    this.delay = Duration.zero,
  });

  @override
  Future<bool> isBiometricAvailable() async => available;

  @override
  Future<bool> isDeviceCredentialAvailable() async => deviceCredentialAvailable;

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async =>
      available ? const [BiometricType.fingerprint] : const [];

  @override
  Future<BiometricAuthResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    callCount++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return nextResult;
  }

  @override
  Future<BiometricAuthResult> authenticateWithDeviceCredential({
    required String localizedReason,
  }) async {
    deviceCredentialCallCount++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return nextDeviceCredentialResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('sutradhaar/security_privacy'),
      (_) async => null,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('sutradhaar/security_privacy'),
      null,
    );
  });

  testWidgets(
    'Entering Privacy & Security and exiting Settings does not dispose SecurityController.instance and tools still open',
    (WidgetTester tester) async {
      await SecurityController.instance.initialize();
      final settingsCtrl = SettingsController();
      var showSettings = true;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              if (showSettings) {
                return SutradhaarSettingsShell(
                  controller: settingsCtrl,
                  onBack: () => setState(() => showSettings = false),
                );
              }
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AppLockGuard(
                            controller: SecurityController.instance,
                            section: GuardedSectionId.calculator,
                            title: 'Calculator locked',
                            child: const Scaffold(
                              body: Center(child: Text('Calculator Tool Open')),
                            ),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open Calculator'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final privacyFinder = find.text('Privacy & Security');
      await tester.scrollUntilVisible(privacyFinder, 200);
      await tester.tap(privacyFinder);
      await tester.pumpAndSettle();

      expect(find.text('Master App Lock'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Open Calculator'), findsOneWidget);

      await tester.tap(find.text('Open Calculator'));
      await tester.pumpAndSettle();

      expect(find.text('Calculator Tool Open'), findsOneWidget);
      expect(tester.takeException(), isNull);

      settingsCtrl.dispose();
    },
  );

  testWidgets(
    'Tool lock blocks guarded tool until correct PIN is entered and Cancel pops cleanly',
    (WidgetTester tester) async {
      final sec = SecurityController();
      sec.updatePinCode('2580');
      sec.toggleSectionGuard(GuardedSectionId.vault, true);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AppLockGuard(
                          controller: sec,
                          section: GuardedSectionId.vault,
                          title: 'Vault locked',
                          child: const Scaffold(
                            body: Center(child: Text('Vault Unlocked Content')),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Vault'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Vault'));
      await tester.pumpAndSettle();
      expect(find.text('Vault Unlocked Content'), findsNothing);
      expect(find.text('SECTION GUARD'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Open Vault'), findsOneWidget);
      expect(sec.sectionChallenge, isNull);

      await tester.tap(find.text('Open Vault'));
      await tester.pumpAndSettle();

      for (final d in ['1', '1', '1', '1']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Vault Unlocked Content'), findsNothing);
      expect(sec.failedAttempts, 1);

      for (final d in ['2', '5', '8', '0']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Vault Unlocked Content'), findsOneWidget);
      expect(sec.sessionUnlockedSections.contains(GuardedSectionId.vault), isTrue);

      sec.lockAppNow();
      await tester.pumpAndSettle();
      expect(sec.sessionUnlockedSections, isEmpty);

      sec.dispose();
    },
  );

  testWidgets(
    'When autoLockSeconds is 0 (Immediately), exiting a tool re-locks it immediately and persists locally',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final sec = SecurityController(pinStore: pinStore);
      await sec.updatePinCode('4321');
      sec.setAutoLockSeconds(0);
      sec.toggleSectionGuard(GuardedSectionId.calculator, true);

      // Give async SharedPreferences write a moment to flush, then verify reload
      await tester.pump();
      final prefs = await SharedPreferences.getInstance();
      final savedPrefsJson = prefs.getString('sutradhaar_security_v1') ?? '';
      expect(savedPrefsJson.contains('4321'), isFalse);

      final reloaded = SecurityController(pinStore: pinStore);
      await reloaded.initialize();
      expect(reloaded.settings.autoLockSeconds, 0);
      expect(reloaded.settings.pinIsSet, isTrue);
      expect(reloaded.verifyPin('4321'), isTrue);
      expect(reloaded.verifyPin('9999'), isFalse);
      expect(reloaded.isSectionLocked(GuardedSectionId.calculator), isTrue);
      reloaded.dispose();

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AppLockGuard(
                          controller: sec,
                          section: GuardedSectionId.calculator,
                          title: 'Calculator locked',
                          child: Scaffold(
                            appBar: AppBar(title: const Text('Calculator Tool')),
                            body: const Center(child: Text('Calculator Unlocked')),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Calculator'),
                ),
              ),
            ),
          ),
        ),
      );

      // Enter tool -> asks PIN
      await tester.tap(find.text('Open Calculator'));
      await tester.pumpAndSettle();
      expect(find.text('Calculator Unlocked'), findsNothing);
      expect(find.text('SECTION GUARD'), findsOneWidget);

      // Unlock with PIN
      for (final d in ['4', '3', '2', '1']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Calculator Unlocked'), findsOneWidget);

      // Exit tool back to dashboard
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Open Calculator'), findsOneWidget);
      expect(sec.sessionUnlockedSections.contains(GuardedSectionId.calculator), isFalse);

      // Re-enter tool -> MUST ask PIN again immediately
      await tester.tap(find.text('Open Calculator'));
      await tester.pumpAndSettle();
      expect(find.text('Calculator Unlocked'), findsNothing);
      expect(find.text('SECTION GUARD'), findsOneWidget);

      sec.dispose();
    },
  );

  test('SutradhaarController and timeline dates sync with current system date', () {
    final now = DateTime.now();
    final expectedIso =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(SutradhaarTimelineBuilder.todayIso, expectedIso);

    final ctrl = SutradhaarController();
    const monthsUpper = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    const monthsShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    expect(
      ctrl.heroFormattedDate,
      'GOOD DAY • ${now.day} ${monthsUpper[now.month - 1]} ${now.year}',
    );
    expect(ctrl.todayShortDate, '${now.day} ${monthsShort[now.month - 1]}');
    expect(
      ctrl.liveFormattedDate,
      endsWith('${now.day} ${monthsShort[now.month - 1]} ${now.year}'),
    );
    ctrl.dispose();
  });

  test(
    'Legacy plaintext PIN in SharedPreferences migrates to salted SHA-256 hash in SecurePinStore and is stripped from prefs',
    () async {
      SharedPreferences.setMockInitialValues({
        'sutradhaar_security_v1': jsonEncode({
          'language': 'en',
          'appLockEnabled': true,
          'touchIdEnabled': false,
          'faceIdEnabled': false,
          'pinFallbackEnabled': true,
          'pinCode': '7890',
          'autoLockSeconds': 60,
        }),
      });

      final pinStore = InMemorySecurePinStore();
      final sec = SecurityController(pinStore: pinStore);
      await sec.initialize();

      expect(sec.settings.pinIsSet, isTrue);
      expect(sec.isLocked, isTrue);
      expect(sec.verifyPin('7890'), isTrue);
      expect(sec.verifyPin('1234'), isFalse);

      final storedRecord = await pinStore.read();
      expect(storedRecord, isNotNull);
      expect(storedRecord!.hash, isNot('7890'));
      expect(storedRecord.hash.length, 64);
      expect(storedRecord.salt.isNotEmpty, isTrue);

      final prefs = await SharedPreferences.getInstance();
      final updatedRaw = prefs.getString('sutradhaar_security_v1') ?? '';
      expect(updatedRaw.contains('pinCode'), isFalse);
      expect(updatedRaw.contains('7890'), isFalse);

      sec.dispose();
    },
  );

  testWidgets(
    'Biometric scanner keeps verifying animation while real biometric check runs and unlocks only on success',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final fakeBio = _FakeBiometricAuthService(
        available: true,
        nextResult: const BiometricAuthResult(
          outcome: BiometricOutcome.failed,
          errorKey: 'biometric_failed',
        ),
        delay: const Duration(milliseconds: 200),
      );
      final sec = SecurityController(
        pinStore: pinStore,
        biometricService: fakeBio,
      );
      await sec.updatePinCode('2468');
      sec.setAuthMethod(touchId: true, pinFallback: true);
      sec.lockAppNow();

      await tester.pumpWidget(
        MaterialApp(
          theme: SutradhaarTheme.build(),
          home: ListenableBuilder(
            listenable: sec,
            builder: (context, _) {
              if (!sec.isLocked) {
                return const Scaffold(body: Center(child: Text('App Unlocked')));
              }
              return Scaffold(
                body: LockScreenView(
                  controller: sec,
                  strings: const AppStrings(AppLanguage.en),
                ),
              );
            },
          ),
        ),
      );

      // Tap fingerprint scanner -> verifying animation starts immediately
      await tester.tap(find.text('Tap fingerprint sensor to authenticate'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Verifying fingerprint...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for lead-in (300ms) + biometric check (200ms) to finish with failure
      await tester.pump(const Duration(milliseconds: 500));
      expect(fakeBio.callCount, 1);
      expect(sec.isLocked, isTrue);
      expect(find.text('App Unlocked'), findsNothing);
      expect(
        find.text('Biometric did not match. Try again or use your PIN.'),
        findsOneWidget,
      );

      // Now simulate OS biometric success -> verifying animation runs, then unlocks
      fakeBio.nextResult =
          const BiometricAuthResult(outcome: BiometricOutcome.success);
      await tester.tap(find.text('Tap fingerprint sensor to authenticate'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Verifying fingerprint...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(fakeBio.callCount, 2);
      expect(sec.isLocked, isFalse);
      expect(find.text('App Unlocked'), findsOneWidget);

      sec.dispose();
    },
  );

  testWidgets(
    'SecurityDashboardView refuses enabling biometrics when device has none enrolled',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final fakeBio = _FakeBiometricAuthService(available: false);
      final sec = SecurityController(
        pinStore: pinStore,
        biometricService: fakeBio,
      );
      await sec.updatePinCode('1357');

      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: sec,
            builder: (context, _) => SecurityDashboardView(
              controller: sec,
              strings: const AppStrings(AppLanguage.en),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Touch ID'));
      await tester.pumpAndSettle();

      expect(sec.settings.touchIdEnabled, isFalse);
      expect(
        find.text(
          'No biometrics enrolled on this device. Please use PIN or enroll in Settings.',
        ),
        findsOneWidget,
      );

      sec.dispose();
    },
  );

  testWidgets(
    'LockScreenView with autoPromptBiometrics triggers biometric auth once automatically without looping on cancel',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final fakeBio = _FakeBiometricAuthService(
        available: true,
        nextResult: const BiometricAuthResult(
          outcome: BiometricOutcome.cancelled,
          errorKey: 'biometric_cancelled',
        ),
      );
      final sec = SecurityController(
        pinStore: pinStore,
        biometricService: fakeBio,
        screenPrivacyService: NoOpScreenPrivacyService(),
      );
      await sec.updatePinCode('2468');
      sec.setAuthMethod(touchId: true, pinFallback: true);
      sec.lockAppNow();

      await tester.pumpWidget(
        MaterialApp(
          theme: SutradhaarTheme.build(),
          home: ListenableBuilder(
            listenable: sec,
            builder: (context, _) => Scaffold(
              body: LockScreenView(
                controller: sec,
                strings: const AppStrings(AppLanguage.en),
                autoPromptBiometrics: true,
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(fakeBio.callCount, 1);
      expect(sec.isLocked, isTrue);
      expect(
        find.text('Verification cancelled. Tap sensor to retry or switch to PIN.'),
        findsOneWidget,
      );

      sec.dispose();
    },
  );

  testWidgets(
    'SecurityDashboardView toggles Stealth FLAG_SECURE and clears Security Activity Log',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final privacySvc = NoOpScreenPrivacyService();
      final sec = SecurityController(
        pinStore: pinStore,
        biometricService: _FakeBiometricAuthService(available: true),
        screenPrivacyService: privacySvc,
      );
      await sec.initialize();
      await sec.updatePinCode('1357');

      expect(privacySvc.lastEnabled, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: SutradhaarTheme.build(),
          home: ListenableBuilder(
            listenable: sec,
            builder: (context, _) => SecurityDashboardView(
              controller: sec,
              strings: const AppStrings(AppLanguage.en),
            ),
          ),
        ),
      );

      final blurTile = find.text('Blur Screen in Recent Apps');
      await tester.scrollUntilVisible(blurTile, 250);
      await tester.ensureVisible(blurTile);
      await tester.pumpAndSettle();
      await tester.tap(blurTile);
      await tester.pumpAndSettle();

      expect(sec.settings.blurRecentApps, isFalse);
      expect(privacySvc.lastEnabled, isFalse);

      final clearBtn = find.text('Clear');
      await tester.scrollUntilVisible(clearBtn, 250);
      await tester.ensureVisible(clearBtn);
      await tester.pumpAndSettle();
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      expect(sec.settings.logs, isEmpty);
      expect(find.text('No security activity recorded yet.'), findsOneWidget);

      sec.dispose();
    },
  );

  testWidgets(
    'AppLockRoot shows privacy curtain only while backgrounded with blurRecentApps enabled',
    (WidgetTester tester) async {
      final sec = SecurityController(
        pinStore: InMemorySecurePinStore(),
        biometricService: _FakeBiometricAuthService(available: true),
        screenPrivacyService: NoOpScreenPrivacyService(),
      );

      Widget buildApp(bool isBackgrounded) => MaterialApp(
            theme: SutradhaarTheme.build(),
            home: AppLockRoot(
              sec: sec,
              isBackgrounded: isBackgrounded,
              child: const Scaffold(body: Center(child: Text('Home Content'))),
            ),
          );

      await tester.pumpWidget(buildApp(false));
      expect(find.text('Home Content'), findsOneWidget);
      expect(find.text('Sutradhaar Privacy Shield Active'), findsNothing);

      await tester.pumpWidget(buildApp(true));
      expect(find.text('Sutradhaar Privacy Shield Active'), findsOneWidget);

      sec.updateStealthSettings(blurRecentApps: false);
      await tester.pump();
      expect(find.text('Sutradhaar Privacy Shield Active'), findsNothing);

      sec.dispose();
    },
  );

  testWidgets(
    'PIN recovery sheet verifies device screen lock and saves new 4-digit PIN without hardcoded OTP',
    (WidgetTester tester) async {
      final pinStore = InMemorySecurePinStore();
      final fakeBio = _FakeBiometricAuthService(
        available: true,
        deviceCredentialAvailable: true,
        nextDeviceCredentialResult:
            const BiometricAuthResult(outcome: BiometricOutcome.success),
      );
      final sec = SecurityController(
        pinStore: pinStore,
        biometricService: fakeBio,
        screenPrivacyService: NoOpScreenPrivacyService(),
      );
      expect(await sec.isDeviceCredentialAvailable(), isTrue);
      await sec.updatePinCode('1234');

      await tester.pumpWidget(
        MaterialApp(
          theme: SutradhaarTheme.build(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showRecoverPinSheet(
                    context: context,
                    strings: const AppStrings(AppLanguage.en),
                    onVerifyDeviceCredential:
                        sec.verifyDeviceCredentialForPinReset,
                    onPinRecovered: (newPin) =>
                        sec.updatePinCode(newPin, viaRecovery: true),
                  ),
                  child: const Text('Open Recover'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Recover'));
      await tester.pumpAndSettle();

      expect(find.text('8492'), findsNothing);
      await tester.tap(find.text('Verify with Device Lock'));
      await tester.pumpAndSettle();
      expect(fakeBio.deviceCredentialCallCount, 1);

      expect(find.text('Create New 4-Digit PIN'), findsOneWidget);
      for (final d in ['9', '8', '7', '6']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Confirm New 4-Digit PIN'), findsOneWidget);

      for (final d in ['9', '8', '7', '6']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(sec.verifyPin('9876'), isTrue);
      expect(sec.verifyPin('1234'), isFalse);

      sec.dispose();
    },
  );
}
