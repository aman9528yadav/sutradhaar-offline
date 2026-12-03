import 'package:flutter/material.dart';
import 'models/calc_models.dart';
import 'screens/home_shell.dart';
import 'state/pocket_calc_controller.dart';
import 'theme/pocket_theme.dart';

class PocketCalcScreen extends StatefulWidget {
  final CalcTab initialTab;

  const PocketCalcScreen({
    super.key,
    this.initialTab = CalcTab.discount,
  });

  @override
  State<PocketCalcScreen> createState() => _PocketCalcScreenState();
}

class _PocketCalcScreenState extends State<PocketCalcScreen> {
  late final PocketCalcController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PocketCalcController(initialTab: widget.initialTab);
    _controller.loadPreferences();
  }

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
        final tokens = PocketThemeTokens.resolve(
          _controller.palette,
          _controller.isDarkMode,
        );
        return Theme(
          data: tokens.toThemeData(),
          child: HomeShell(controller: _controller),
        );
      },
    );
  }
}
