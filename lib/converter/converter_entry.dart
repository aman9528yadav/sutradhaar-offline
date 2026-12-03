import 'dart:async';
import 'package:flutter/widgets.dart';
import 'units_data_and_state.dart';
import 'converter_home_screen.dart';

class ConverterToolPage extends StatefulWidget {
  const ConverterToolPage({super.key});

  @override
  State<ConverterToolPage> createState() => _ConverterToolPageState();
}

class _ConverterToolPageState extends State<ConverterToolPage> {
  late final ConverterController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConverterController();
    unawaited(_controller.init());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConverterHomeScreen(controller: _controller);
  }
}
