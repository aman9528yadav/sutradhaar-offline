import 'package:flutter/material.dart';
import 'models/timer_models.dart';
import 'screens/home_screen.dart';
import 'state/app_controller.dart';
import 'theme/sutradhaar_tokens.dart';

class TimerStopwatchScreen extends StatefulWidget {
  final AppMode initialMode;

  const TimerStopwatchScreen({
    super.key,
    this.initialMode = AppMode.timer,
  });

  @override
  State<TimerStopwatchScreen> createState() => _TimerStopwatchScreenState();
}

class _TimerStopwatchScreenState extends State<TimerStopwatchScreen> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(mode: widget.initialMode);
    _controller.init(initialMode: widget.initialMode);
    _controller.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _controller.darkMode;
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor:
            isDark ? SutradhaarTokens.slate950 : SutradhaarTokens.slate50,
        colorScheme: ColorScheme.fromSeed(
          seedColor: SutradhaarTokens.emeraldPrimary,
          brightness: isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      child: HomeScreen(controller: _controller),
    );
  }
}
