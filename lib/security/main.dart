import 'dart:ui';
import 'package:flutter/material.dart';
import 'localization/app_strings.dart';
import 'screens/lock_screen_view.dart';
import 'screens/security_dashboard_view.dart';
import 'state/security_controller.dart';
import 'theme/sutradhaar_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SecurityController();
  await controller.initialize();
  runApp(SutradhaarSecurityApp(controller: controller));
}

class SutradhaarSecurityApp extends StatefulWidget {
  final SecurityController controller;

  const SutradhaarSecurityApp({
    super.key,
    required this.controller,
  });

  @override
  State<SutradhaarSecurityApp> createState() => _SutradhaarSecurityAppState();
}

class _SutradhaarSecurityAppState extends State<SutradhaarSecurityApp>
    with WidgetsBindingObserver {
  bool _backgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = widget.controller;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (c.settings.blurRecentApps) {
        setState(() => _backgrounded = true);
      }
      if (c.settings.appLockEnabled && c.settings.autoLockSeconds == 0) {
        c.lockAppNow();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_backgrounded) {
        setState(() => _backgrounded = false);
      }
      c.resetUserActivityTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sutradhaar Security',
      debugShowCheckedModeBanner: false,
      theme: SutradhaarTheme.build(),
      home: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, child) {
          final c = widget.controller;
          final strings = AppStrings(c.settings.language);
          final showLockScreen = c.isLocked || c.sectionChallenge != null;

          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => c.resetUserActivityTimer(),
            child: Scaffold(
              body: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (childWidget, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: slide,
                          child: childWidget,
                        ),
                      );
                    },
                    child: showLockScreen
                        ? LockScreenView(
                            key: const ValueKey('lock_screen'),
                            controller: c,
                            strings: strings,
                            autoPromptBiometrics: true,
                          )
                        : SecurityDashboardView(
                            key: const ValueKey('dashboard_screen'),
                            controller: c,
                            strings: strings,
                          ),
                  ),
                  if (_backgrounded && c.settings.blurRecentApps)
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          color: SutradhaarTheme.of(context)
                              .bgPrimary
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
