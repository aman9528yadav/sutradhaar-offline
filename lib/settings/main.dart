import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/sutradhaar_settings_shell.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final controller = SettingsController();
  await controller.loadFromStorage();

  runApp(SutradhaarApp(controller: controller));
}

class SutradhaarApp extends StatelessWidget {
  final SettingsController controller;

  const SutradhaarApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final t = controller.tokens;
        final SystemUiOverlayStyle overlayStyle = t.isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: t.canvasBackground,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: t.canvasBackground,
              );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: MaterialApp(
            title: 'Sutradhaar Settings',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: t.isDark ? Brightness.dark : Brightness.light,
              scaffoldBackgroundColor: t.canvasBackground,
              colorScheme: t.isDark
                  ? ColorScheme.dark(
                      primary: t.accent,
                      onPrimary: t.onAccent,
                      surface: t.cardBackground,
                      onSurface: t.textPrimary,
                      error: t.danger,
                    )
                  : ColorScheme.light(
                      primary: t.accent,
                      onPrimary: t.onAccent,
                      surface: t.cardBackground,
                      onSurface: t.textPrimary,
                      error: t.danger,
                    ),
            ),
            home: SutradhaarSettingsShell(controller: controller),
          ),
        );
      },
    );
  }
}
