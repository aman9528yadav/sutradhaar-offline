import 'dart:ui';
import 'package:flutter/material.dart';

import '../localization/app_strings.dart' as sec_l10n;
import '../screens/lock_screen_view.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';
import 'sutradhaar_emblem.dart';

class AppLockRoot extends StatelessWidget {
  final SecurityController sec;
  final Widget child;
  final bool isBackgrounded;
  final GlobalKey<NavigatorState>? overlayNavigatorKey;

  const AppLockRoot({
    super.key,
    required this.sec,
    required this.child,
    this.isBackgrounded = false,
    this.overlayNavigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sec,
      builder: (context, _) {
        final showLock = sec.isLocked;
        final showPrivacyCurtain = isBackgrounded &&
            sec.settings.blurRecentApps &&
            !sec.isAuthenticatingBiometric;
        final strings = sec_l10n.AppStrings(sec.settings.language);

        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              excluding: showLock || showPrivacyCurtain,
              child: Visibility(
                visible: !showLock,
                maintainState: true,
                maintainAnimation: false,
                maintainSize: false,
                child: child,
              ),
            ),
            if (showLock)
              Positioned.fill(
                child: ScaffoldMessenger(
                  child: HeroControllerScope.none(
                    child: Navigator(
                      key: overlayNavigatorKey,
                      pages: [
                        MaterialPage<void>(
                          key: ValueKey<String>(
                            'app_lock_${sec.settings.language}',
                          ),
                          child: Theme(
                            data: SutradhaarTheme.build(),
                            child: Scaffold(
                              backgroundColor:
                                  SutradhaarTokens.obsidianGold.bgPrimary,
                              body: LockScreenView(
                                controller: sec,
                                strings: strings,
                                autoPromptBiometrics: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onDidRemovePage: (_) {},
                    ),
                  ),
                ),
              ),
            if (showPrivacyCurtain)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: ColoredBox(
                    color: SutradhaarTokens.obsidianGold.bgPrimary
                        .withValues(alpha: 0.78),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SutradhaarMandalaEmblem(size: 64),
                          const SizedBox(height: 12),
                          Text(
                            strings.privacyShieldLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  SutradhaarTokens.obsidianGold.textSecondary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
