import 'dart:async';
import 'package:flutter/widgets.dart';
import 'units_data_and_state.dart';
import 'converter_home_screen.dart';

class ConverterToolPage extends StatefulWidget {
  final String? initialInput;
  const ConverterToolPage({super.key, this.initialInput});

  @override
  State<ConverterToolPage> createState() => _ConverterToolPageState();
}

class _ConverterToolPageState extends State<ConverterToolPage> {
  late final ConverterController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConverterController();
    unawaited(_controller.init().then((_) {
      if (widget.initialInput != null && widget.initialInput!.isNotEmpty) {
        _controller.setFromInput(widget.initialInput!);
      }
    }));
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
