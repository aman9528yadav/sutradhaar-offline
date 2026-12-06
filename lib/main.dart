import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'calendar/screens/calendar_screen.dart';
import 'calendar_core.dart';
import 'dashboard_screen.dart';
import 'notifications/app_notification_hub.dart';
import 'security/state/security_controller.dart';
import 'security/widgets/app_lock_root.dart';
import 'splash_3d/features/splash/screens/sutradhaar_splash_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Hive for lightning-fast local database storage
  await Hive.initFlutter();
  await Hive.openBox('apna_khata_box');
  await Hive.openBox('notes_box');
  await Hive.openBox('warranty_vault_box');
  await SecurityController.instance.initialize();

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = CalendarController();
    _sec = SecurityController.instance;
    AppNotificationHub.instance.requestStartupPermissionsIfNeeded();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _sec.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      _sec.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _sec.resetUserActivityTimer(),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final theme = _controller.activeTheme;
          final dark = _controller.darkMode;
          return MaterialApp(
            title: 'Calendar & Panchang',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
              scaffoldBackgroundColor:
                  dark ? theme.shellDarkBg : theme.shellLightBg,
              useMaterial3: false,
            ),
            home: AppLockRoot(
              sec: _sec,
              child: SutradhaarSplashScreen(
                isDark: dark,
                nextBuilder: (_) => DashboardScreen(
                  controller: _controller,
                  calendarBuilder: (c) => CalendarScreen(controller: c),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
