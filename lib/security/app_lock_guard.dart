import 'package:flutter/material.dart';

import 'localization/app_strings.dart' as sec_l10n;
import 'models/security_models.dart' as sec_models;
import 'screens/lock_screen_view.dart' as new_lock;
import 'security_controller.dart';
import 'security_models.dart';
import 'state/security_controller.dart' as new_sec;

/// Wraps a tool. If app lock is on AND this tool is individually guarded,
/// shows [LockScreenView] until a correct PIN unlocks this session.
class AppLockGuard extends StatefulWidget {
  final SecurityController controller;
  final GuardedSectionId section;
  final Widget child;
  final String title;

  const AppLockGuard({
    super.key,
    required this.controller,
    required this.section,
    required this.child,
    this.title = 'Tool Locked',
  });

  @override
  State<AppLockGuard> createState() => _AppLockGuardState();
}

class _AppLockGuardState extends State<AppLockGuard> {
  bool _unlocked = false;
  late final new_sec.SecurityController _uiCtrl = new_sec.SecurityController()
    ..initialize()
    ..addListener(_onUiCtrlChanged);

  void _onUiCtrlChanged() {
    if (!_uiCtrl.isLocked && !_unlocked && mounted) {
      setState(() => _unlocked = true);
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
      listenable: widget.controller,
      builder: (context, _) {
        final bool guarded = widget.controller.isGuarded(widget.section);
        if (!guarded) {
          _unlocked = false; // reset when lock turned off
          return widget.child;
        }
        if (_unlocked) return widget.child;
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
      },
    );
  }
}
