import 'dart:io';

void main() async {
  final sourceFile = File('lib/apna_khata/apna_khata_screen.dart');
  final lines = await sourceFile.readAsLines();

  final modelsLines = <String>[];
  final utilsLines = <String>[];
  final stateLines = <String>[];
  final widgetsLines = <String>[];
  final modalsLines = <String>[];
  final mainLines = <String>[];

  String state = 'main_top';

  for (var i = 0; i < lines.length; i++) {
    final lineNum = i + 1;
    final line = lines[i] + '\n';

    if (lineNum == 29) {
      state = 'models';
    } else if (lineNum == 469) {
      state = 'utils';
    } else if (lineNum == 752) {
      state = 'widgets';
    } else if (lineNum == 920) {
      state = 'state';
    } else if (lineNum == 1594) {
      state = 'widgets';
    } else if (lineNum == 2004) {
      state = 'modals';
    } else if (lineNum == 4140) {
      state = 'main_bottom';
    }

    if (state == 'models') {
      modelsLines.add(line);
    } else if (state == 'utils') {
      utilsLines.add(line);
    } else if (state == 'widgets') {
      widgetsLines.add(line);
    } else if (state == 'state') {
      stateLines.add(line);
    } else if (state == 'modals') {
      modalsLines.add(line);
    } else if (state == 'main_top') {
      if (lineNum >= 20 && lineNum <= 23) {
        utilsLines.add(line);
        continue;
      }
      mainLines.add(line);
    } else if (state == 'main_bottom') {
      mainLines.add(line);
    }
  }

  Directory('lib/apna_khata/models').createSync(recursive: true);
  Directory('lib/apna_khata/utils').createSync(recursive: true);
  Directory('lib/apna_khata/state').createSync(recursive: true);
  Directory('lib/apna_khata/widgets').createSync(recursive: true);

  File('lib/apna_khata/models/apna_khata_models.dart').writeAsStringSync([
    "import 'package:flutter/material.dart';\n",
    "import '../utils/apna_khata_utils.dart';\n",
    ...modelsLines
  ].join(''));

  File('lib/apna_khata/utils/apna_khata_utils.dart').writeAsStringSync([
    "import 'package:flutter/material.dart';\n",
    "import 'package:flutter/services.dart';\n",
    "import '../models/apna_khata_models.dart';\n",
    ...utilsLines
  ].join(''));

  File('lib/apna_khata/state/apna_khata_controller.dart').writeAsStringSync([
    "import 'dart:async';\n",
    "import 'dart:convert';\n",
    "import 'package:flutter/material.dart';\n",
    "import 'package:shared_preferences/shared_preferences.dart';\n",
    "import '../models/apna_khata_models.dart';\n",
    "import '../utils/apna_khata_utils.dart';\n",
    ...stateLines
  ].join(''));

  File('lib/apna_khata/widgets/apna_khata_widgets.dart').writeAsStringSync([
    "import 'package:flutter/material.dart';\n",
    "import 'package:lucide_icons_flutter/lucide_icons.dart';\n",
    "import '../models/apna_khata_models.dart';\n",
    "import '../utils/apna_khata_utils.dart';\n",
    ...widgetsLines
  ].join(''));

  File('lib/apna_khata/widgets/apna_khata_modals.dart').writeAsStringSync([
    "import 'dart:async';\n",
    "import 'package:flutter/material.dart';\n",
    "import 'package:flutter/services.dart';\n",
    "import '../models/apna_khata_models.dart';\n",
    "import '../utils/apna_khata_utils.dart';\n",
    "import '../state/apna_khata_controller.dart';\n",
    "import 'apna_khata_widgets.dart';\n",
    ...modalsLines
  ].join(''));

  final mainFileStr = StringBuffer();
  for (var i = 0; i < mainLines.length; i++) {
    if (i == 14) {
      mainFileStr.writeln("import 'models/apna_khata_models.dart';");
      mainFileStr.writeln("import 'utils/apna_khata_utils.dart';");
      mainFileStr.writeln("import 'state/apna_khata_controller.dart';");
      mainFileStr.writeln("import 'widgets/apna_khata_widgets.dart';");
      mainFileStr.writeln("import 'widgets/apna_khata_modals.dart';");
    }
    mainFileStr.write(mainLines[i]);
  }
  File('lib/apna_khata/apna_khata_screen.dart').writeAsStringSync(mainFileStr.toString());
}
