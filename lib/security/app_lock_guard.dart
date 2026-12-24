import 'package:flutter/material.dart';

import 'localization/app_strings.dart' as sec_l10n;
import 'models/security_models.dart';
import 'screens/lock_screen_view.dart';
import 'state/security_controller.dart';
import 'theme/sutradhaar_theme.dart';

/// Wraps a tool. If this tool is individually guarded in settings,
/// shows [LockScreenView] until verified in the current session.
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
  @override
  void initState() {
    super.initState();
    _prepareChallengeIfLocked();
  }

  @override
  void didUpdateWidget(covariant AppLockGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) {
      oldWidget.controller.clearSectionChallengeIfMatch(oldWidget.section);
      _prepareChallengeIfLocked();
    }
  }

  @override
  void dispose() {
    widget.controller.relockSectionOnExit(widget.section);
    super.dispose();
  }

  void _prepareChallengeIfLocked() {
    final bool guarded = widget.controller.isSectionLocked(widget.section);
    final bool unlockedInSession =
        widget.controller.sessionUnlockedSections.contains(widget.section);
    if (guarded && !unlockedInSession) {
      widget.controller.prepareSectionChallenge(widget.section);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final bool guarded = widget.controller.isSectionLocked(widget.section);
        final bool unlockedInSession =
            widget.controller.sessionUnlockedSections.contains(widget.section);

        if (!guarded || unlockedInSession) {
          return widget.child;
        }

        // Ensure section challenge stays aligned if another challenge cleared it
        // (e.g., while user stayed on this route).
        if (widget.controller.sectionChallenge != widget.section) {
          widget.controller.prepareSectionChallenge(widget.section);
        }

        return Theme(
          data: SutradhaarTheme.build(),
          child: Scaffold(
            backgroundColor: SutradhaarTokens.obsidianGold.bgPrimary,
            body: LockScreenView(
              controller: widget.controller,
              strings: sec_l10n.AppStrings(widget.controller.settings.language),
              autoPromptBiometrics: true,
              onCancelSectionChallenge: () {
                if (mounted) {
                  Navigator.of(context).maybePop();
                }
              },
            ),
          ),
        );
      },
    );
  }
}
