import 'package:flutter/material.dart';

import '../localization/app_strings.dart' as sec_l10n;
import '../models/security_models.dart' as sec_models;
import '../screens/lock_screen_view.dart' as new_lock;
import '../security_controller.dart';
import '../state/security_controller.dart' as new_sec;

class AppLockRoot extends StatefulWidget {
  final SecurityController sec;
  final Widget child;
  const AppLockRoot({super.key, required this.sec, required this.child});

  @override
  State<AppLockRoot> createState() => _AppLockRootState();
}

class _AppLockRootState extends State<AppLockRoot> {
  late final new_sec.SecurityController _uiCtrl = new_sec.SecurityController()
    ..initialize()
    ..addListener(_onUiCtrlChanged);

  void _onUiCtrlChanged() {
    if (!_uiCtrl.isLocked && widget.sec.isLocked) {
      widget.sec.unlock();
    }
  }

  @override
  void dispose() {
    _uiCtrl.removeListener(_onUiCtrlChanged);
    _uiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sec,
      builder: (context, _) {
        if (widget.sec.isLocked) {
          return Scaffold(
            backgroundColor: const Color(0xFF0A0D14),
            body: ListenableBuilder(
              listenable: _uiCtrl,
              builder: (ctx, _) => new_lock.LockScreenView(
                controller: _uiCtrl,
                strings: const sec_l10n.AppStrings(sec_models.AppLanguage.en),
              ),
            ),
          );
        }
        return widget.child;
      },
    );
  }
}
