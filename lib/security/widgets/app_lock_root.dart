import 'package:flutter/material.dart';

import '../localization/app_strings.dart' as sec_l10n;
import '../screens/lock_screen_view.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';

class AppLockRoot extends StatelessWidget {
  final SecurityController sec;
  final Widget child;
  const AppLockRoot({super.key, required this.sec, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sec,
      builder: (context, _) {
        if (sec.isLocked) {
          return Theme(
            data: SutradhaarTheme.build(),
            child: Scaffold(
              backgroundColor: SutradhaarTokens.obsidianGold.bgPrimary,
              body: LockScreenView(
                controller: sec,
                strings: sec_l10n.AppStrings(sec.settings.language),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
