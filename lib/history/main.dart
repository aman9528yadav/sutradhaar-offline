import 'package:flutter/material.dart';
import 'screens/history_screen.dart';
import 'state/history_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UtilityHistoryApp());
}

class UtilityHistoryApp extends StatefulWidget {
  const UtilityHistoryApp({super.key});

  @override
  State<UtilityHistoryApp> createState() => _UtilityHistoryAppState();
}

class _UtilityHistoryAppState extends State<UtilityHistoryApp> {
  final HistoryController _controller = HistoryController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final tokens = _controller.tokens;
        final isDark = _controller.isDark;

        return MaterialApp(
          title: 'Utility History Log',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: tokens.deviceBg,
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: Color(0xFF6366F1),
                    surface: Color(0xFF020617),
                  )
                : const ColorScheme.light(
                    primary: Color(0xFF4F46E5),
                    surface: Color(0xFFF8FAFC),
                  ),
          ),
          home: Scaffold(
            body: LayoutBuilder(
              builder: (context, constraints) {
                final isWideViewport = constraints.maxWidth >= 640;
                final reduceMotion =
                    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
                final animDuration = reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300);

                final deviceBody = AnimatedContainer(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  width: isWideViewport ? 412 : constraints.maxWidth,
                  height: isWideViewport
                      ? (constraints.maxHeight * 0.92).clamp(0.0, 820.0)
                      : constraints.maxHeight,
                  decoration: BoxDecoration(
                    color: tokens.deviceBg,
                    borderRadius: isWideViewport
                        ? BorderRadius.circular(42)
                        : BorderRadius.zero,
                    border: isWideViewport
                        ? Border.all(color: tokens.deviceBezel, width: 8)
                        : null,
                    boxShadow: isWideViewport
                        ? [
                            BoxShadow(
                              color: tokens.deviceShadow,
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: isWideViewport
                        ? BorderRadius.circular(34)
                        : BorderRadius.zero,
                    child: Column(
                      children: [
                        SafeArea(
                          bottom: false,
                          child: AnimatedContainer(
                            duration: animDuration,
                            color: tokens.deviceBg,
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '11:44',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.statusBarText,
                                  ),
                                ),
                                if (isWideViewport)
                                  Container(
                                    width: 80,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.90),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: tokens.statusBarText
                                            .withOpacity(0.80),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '5G',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: tokens.statusBarText,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 20,
                                      height: 10,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        border: Border.all(
                                          color: tokens.statusBarText,
                                          width: 1,
                                        ),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981),
                                          borderRadius:
                                              BorderRadius.circular(1),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: HistoryScreen(controller: _controller),
                        ),
                        SafeArea(
                          top: false,
                          child: AnimatedContainer(
                            duration: animDuration,
                            color: tokens.deviceBg,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: Container(
                                width: 112,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: tokens.homeIndicator,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

                return AnimatedContainer(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: tokens.outerBackdropGradient,
                    ),
                  ),
                  child: Center(child: deviceBody),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
