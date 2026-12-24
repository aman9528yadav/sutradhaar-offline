import os

def run():
    source_file = 'lib/apna_khata/apna_khata_screen.dart'
    with open(source_file, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    models_lines = []
    utils_lines = []
    state_lines = []
    widgets_lines = []
    modals_lines = []
    main_lines = []

    state = 'main_top'

    for i, line in enumerate(lines):
        line_num = i + 1

        if line_num == 29:
            state = 'models'
        elif line_num == 469:
            state = 'utils'
        elif line_num == 752:
            state = 'widgets'
        elif line_num == 920:
            state = 'state'
        elif line_num == 1594:
            state = 'widgets'
        elif line_num == 2004:
            state = 'modals'
        elif line_num == 4140:
            state = 'main_bottom'

        if state == 'models':
            models_lines.append(line)
        elif state == 'utils':
            utils_lines.append(line)
        elif state == 'widgets':
            widgets_lines.append(line)
        elif state == 'state':
            state_lines.append(line)
        elif state == 'modals':
            modals_lines.append(line)
        elif state == 'main_top':
            if line_num >= 20 and line_num <= 23:
                utils_lines.append(line)
                continue
            main_lines.append(line)
        elif state == 'main_bottom':
            main_lines.append(line)

    os.makedirs('lib/apna_khata/models', exist_ok=True)
    os.makedirs('lib/apna_khata/utils', exist_ok=True)
    os.makedirs('lib/apna_khata/state', exist_ok=True)
    os.makedirs('lib/apna_khata/widgets', exist_ok=True)

    with open('lib/apna_khata/models/apna_khata_models.dart', 'w', encoding='utf-8') as f:
        f.write("import 'package:flutter/material.dart';\n")
        f.write("import '../utils/apna_khata_utils.dart';\n") # Some models use formatters
        f.writelines(models_lines)

    with open('lib/apna_khata/utils/apna_khata_utils.dart', 'w', encoding='utf-8') as f:
        f.write("import 'package:flutter/material.dart';\n")
        f.write("import 'package:flutter/services.dart';\n")
        f.write("import '../models/apna_khata_models.dart';\n")
        f.writelines(utils_lines)

    with open('lib/apna_khata/state/apna_khata_controller.dart', 'w', encoding='utf-8') as f:
        f.write("import 'dart:async';\n")
        f.write("import 'dart:convert';\n")
        f.write("import 'package:flutter/material.dart';\n")
        f.write("import 'package:shared_preferences/shared_preferences.dart';\n")
        f.write("import '../models/apna_khata_models.dart';\n")
        f.write("import '../utils/apna_khata_utils.dart';\n")
        f.writelines(state_lines)

    with open('lib/apna_khata/widgets/apna_khata_widgets.dart', 'w', encoding='utf-8') as f:
        f.write("import 'package:flutter/material.dart';\n")
        f.write("import 'package:lucide_icons_flutter/lucide_icons.dart';\n")
        f.write("import '../models/apna_khata_models.dart';\n")
        f.write("import '../utils/apna_khata_utils.dart';\n")
        f.writelines(widgets_lines)

    with open('lib/apna_khata/widgets/apna_khata_modals.dart', 'w', encoding='utf-8') as f:
        f.write("import 'dart:async';\n")
        f.write("import 'package:flutter/material.dart';\n")
        f.write("import 'package:flutter/services.dart';\n")
        f.write("import '../models/apna_khata_models.dart';\n")
        f.write("import '../utils/apna_khata_utils.dart';\n")
        f.write("import '../state/apna_khata_controller.dart';\n")
        f.write("import 'apna_khata_widgets.dart';\n")
        f.writelines(modals_lines)

    with open('lib/apna_khata/apna_khata_screen.dart', 'w', encoding='utf-8') as f:
        for i, line in enumerate(main_lines):
            if i == 14: # after shared_preferences import, insert our imports
                f.write("import 'models/apna_khata_models.dart';\n")
                f.write("import 'utils/apna_khata_utils.dart';\n")
                f.write("import 'state/apna_khata_controller.dart';\n")
                f.write("import 'widgets/apna_khata_widgets.dart';\n")
                f.write("import 'widgets/apna_khata_modals.dart';\n")
            f.write(line)

run()