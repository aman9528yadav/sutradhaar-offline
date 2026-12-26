import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show FlutterQuillLocalizations;
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'calendar/screens/calendar_screen.dart';
import 'calendar_core.dart';
import 'core/events/sutradhaar_global_sync_engine.dart';
import 'core/remote/apk_update_downloader.dart';
import 'core/remote/sutradhaar_maintenance_gate.dart';
import 'core/remote/sutradhaar_remote_control.dart';
import 'core/services/onesignal_service.dart';
import 'core/theme/theme_controller.dart';
import 'dashboard_screen.dart';
import 'notifications/app_notification_hub.dart';
import 'settings/state/backup_controller.dart';
import 'security/state/security_controller.dart';
import 'security/widgets/app_lock_root.dart';
import 'splash_3d/features/splash/screens/sutradhaar_splash_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase App
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }

  OneSignalService.instance.initialize(OneSignalService.defaultAppId);
  unawaited(OneSignalService.instance.requestPermission());

  // Initialize Hive for lightning-fast local database storage
  await Hive.initFlutter();
  try {
    await Hive.openBox('apna_khata_box');
  } catch (_) {}
  try {
    await Hive.openBox('notes_box');
  } catch (_) {}
  try {
    await Hive.openBox('warranty_vault_box');
  } catch (_) {}
  try {
    await Hive.openBox('settings_box');
  } catch (_) {}
  await SecurityController.instance.initialize();
  await ThemeController.instance.load();
  final remote = SutradhaarRemoteControl.instance;
  remote.onBackOnlineNotify = (title, body) async {
    await AppNotificationHub.instance.showNow(
      id: 991001,
      title: title,
      body: body,
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Sutradhaar Updates',
    );
  };
  remote.onSchedulePreWarning = (fireAt, title, body) async {
    await AppNotificationHub.instance.scheduleExact(
      id: 991002,
      title: title,
      body: body,
      scheduledTime: fireAt,
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Sutradhaar Updates',
    );
  };
  remote.onCancelPreWarning = () async {
    await AppNotificationHub.instance.cancel(991002);
  };
  remote.onNewRemoteNotification = (id, title, message, channel) async {
    await AppNotificationHub.instance.showNow(
      id: id.hashCode.abs() % 900000 + 10000,
      title: title,
      body: message,
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Sutradhaar Updates',
    );
  };
  await remote.initialize();
  SutradhaarGlobalSyncEngine.instance.initialize();
  unawaited(BackupController().runAutoBackupIfDue());

  runApp(const MobileCalendarApp());
}

class MobileCalendarApp extends StatefulWidget {
  const MobileCalendarApp({super.key});

  @override
  State<MobileCalendarApp> createState() => _MobileCalendarAppState();
}

class _MobileCalendarAppState extends State<MobileCalendarApp>
    with WidgetsBindingObserver {
  late final CalendarController _controller;
  late final SecurityController _sec;
  bool _controllerInitFailed = false;
  final GlobalKey<NavigatorState> _lockOverlayNavKey =
      GlobalKey<NavigatorState>(debugLabel: 'lock_overlay_nav');
  final GlobalKey<NavigatorState> _gateOverlayNavKey =
      GlobalKey<NavigatorState>(debugLabel: 'remote_gate_overlay_nav');
  bool _isBackgrounded = false;
  DateTime? _lastResumeRefreshAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    try {
      _controller = CalendarController();
    } catch (_) {
      _controllerInitFailed = true;
      _controller = CalendarController();
    }
    BackupController.onDataRestored = () => _controller.reloadFromStorage();
    _sec = SecurityController.instance;
    AppNotificationHub.instance.requestStartupPermissionsIfNeeded();
    ThemeController.instance.addListener(_onThemeChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      if (_sec.settings.blurRecentApps && !_sec.isAuthenticatingBiometric) {
        setState(() => _isBackgrounded = true);
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_sec.settings.blurRecentApps && !_sec.isAuthenticatingBiometric) {
        setState(() => _isBackgrounded = true);
      }
      _sec.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      if (_isBackgrounded) {
        setState(() => _isBackgrounded = false);
      }
      _sec.onAppResumed();
      _controller.rescheduleUpcomingEvents();
      unawaited(ApkUpdateDownloader.instance.onAppResumed());
      final now = DateTime.now();
      if (_lastResumeRefreshAt == null ||
          now.difference(_lastResumeRefreshAt!) > const Duration(seconds: 3)) {
        _lastResumeRefreshAt = now;
        unawaited(SutradhaarRemoteControl.instance.refreshFromServer());
      }
    }
  }

  @override
  Future<bool> didPopRoute() async {
    if (_sec.isLocked) {
      final lockNav = _lockOverlayNavKey.currentState;
      if (lockNav != null && lockNav.canPop()) {
        await lockNav.maybePop();
      }
      return true;
    }
    if (SutradhaarRemoteControl.instance.hasActiveRootGateBlock) {
      final gateNav = _gateOverlayNavKey.currentState;
      if (gateNav != null && gateNav.canPop()) {
        await gateNav.maybePop();
      }
      return true;
    }
    return super.didPopRoute();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ThemeController.instance.removeListener(_onThemeChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _sec.resetUserActivityTimer(),
      child: ListenableBuilder(
        listenable: ThemeController.instance,
        builder: (context, _) {
          final themeController = ThemeController.instance;
          final theme = themeController.activeTheme;
          final dark = themeController.isDark;
          return MaterialApp(
            title: 'Sutradhaar',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              FlutterQuillLocalizations.delegate,
            ],
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
              scaffoldBackgroundColor:
                  dark ? theme.shellDarkBg : theme.shellLightBg,
              useMaterial3: false,
            ),
            builder: (context, child) => AppLockRoot(
              sec: _sec,
              isBackgrounded: _isBackgrounded,
              overlayNavigatorKey: _lockOverlayNavKey,
              child: RemoteMaintenanceRootGate(
                isDark: dark,
                overlayNavigatorKey: _gateOverlayNavKey,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            home: _controllerInitFailed
                ? const Scaffold(
                    body: Center(
                      child: Text(
                        'Sutradhaar failed to load calendar data. '
                        'Please restart the app.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : (Hive.box('settings_box')
                            .get('skip_splash_screen', defaultValue: false) ==
                        true)
                    ? Builder(
                        builder: (_) {
                          FlutterNativeSplash.remove();
                          return DashboardScreen(
                            controller: _controller,
                            calendarBuilder: (c) => CalendarScreen(controller: c),
                          );
                        },
                      )
                    : SutradhaarSplashScreen(
                        isDark: dark,
                        nextBuilder: (_) => DashboardScreen(
                          controller: _controller,
                          calendarBuilder: (c) => CalendarScreen(controller: c),
                        ),
                      ),
          );
        },
      ),
    );
  }
}
