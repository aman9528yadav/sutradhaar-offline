import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../models/security_models.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/safe_lucide_icon.dart';
import '../widgets/security_sheets.dart';

class SecurityDashboardView extends StatelessWidget {
  final SecurityController controller;
  final AppStrings strings;
  final VoidCallback? onBack;

  const SecurityDashboardView({
    super.key,
    required this.controller,
    required this.strings,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    final str = strings;
    final isShieldActive = s.appLockEnabled;

    return Theme(
      data: SutradhaarTheme.build(),
      child: Builder(
        builder: (context) {
          final tokens = SutradhaarTheme.of(context);
          return Scaffold(
            backgroundColor: tokens.bgPrimary,
            appBar: onBack == null
                ? null
                : AppBar(
                    backgroundColor: tokens.bgPrimary,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    leading: IconButton(
                      onPressed: onBack,
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: tokens.textPrimary,
                      ),
                    ),
                    title: Text(
                      'Security & Privacy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
            body: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
          if (controller.intruderAlertCaptured) ...[
            _IntruderAlertBanner(
              strings: str,
              tokens: tokens,
              onDismiss: controller.dismissIntruderAlert,
            ),
            const SizedBox(height: 12),
          ],

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isShieldActive ? tokens.borderAccent : tokens.borderSubtle,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isShieldActive
                        ? tokens.successSurface
                        : tokens.warningSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: isShieldActive
                        ? AppIcons.shieldCheck(tokens.success, size: 22)
                        : AppIcons.shieldAlert(tokens.warning, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isShieldActive
                            ? str.protectionActive
                            : str.protectionPaused,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isShieldActive
                            ? str.protectionDescActive
                            : str.protectionDescPaused,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              if (!controller.hasAuthMethod) {
                                showCreatePinSheet(
                                  context: context,
                                  strings: str,
                                  onPinCreated: (newPin) {
                                    controller.updatePinCode(newPin);
                                    controller.lockAppNow();
                                  },
                                );
                              } else {
                                controller.lockAppNow();
                              }
                            },
                            icon: AppIcons.lock(tokens.accentGold, size: 14),
                            label: Text(
                              str.lockNow,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.accentGold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: tokens.borderAccent),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              if (!controller.hasAuthMethod) {
                                showCreatePinSheet(
                                  context: context,
                                  strings: str,
                                  onPinCreated: (newPin) {
                                    controller.updatePinCode(newPin);
                                    controller.lockAppNow(
                                      simulatedTimeout: true,
                                    );
                                  },
                                );
                              } else {
                                controller.lockAppNow(simulatedTimeout: true);
                              }
                            },
                            icon: AppIcons.timer(tokens.textSecondary, size: 14),
                            label: Text(
                              str.testTimeout,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: tokens.textSecondary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: tokens.borderSubtle),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          _SwitchCard(
            tokens: tokens,
            leading: AppIcons.lock(tokens.accentGold, size: 18),
            title: str.masterLockTitle,
            subtitle: str.masterLockSub,
            value: s.appLockEnabled,
            onChanged: (enabled) {
              if (enabled) {
                if (!s.pinIsSet) {
                  showCreatePinSheet(
                    context: context,
                    strings: str,
                    onPinCreated: (newPin) {
                      controller.updatePinCode(newPin);
                      controller.setMasterLock(true);
                    },
                  );
                } else {
                  controller.setMasterLock(true);
                }
              } else {
                if (s.pinIsSet) {
                  showVerifyPinSheet(
                    context: context,
                    strings: str,
                    verifyPin: controller.verifyPin,
                    onVerified: () {
                      controller.setMasterLock(false);
                    },
                  );
                } else {
                  controller.setMasterLock(false);
                }
              }
            },
          ),

          const SizedBox(height: 18),
          _SectionHeader(title: str.authMethodsHeader, tokens: tokens),
          const SizedBox(height: 8),

          Material(
            color: tokens.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: tokens.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.fingerprint(tokens.accentSaffron, size: 20),
                  title: str.touchIdLabel,
                  subtitle: str.touchIdSub,
                  value: s.touchIdEnabled,
                  onChanged: (v) => _handleMethodChange(
                    context,
                    controller,
                    str,
                    touchId: v,
                  ),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.scanFace(tokens.accentSaffron, size: 20),
                  title: str.faceIdLabel,
                  subtitle: str.faceIdSub,
                  value: s.faceIdEnabled,
                  onChanged: (v) => _handleMethodChange(
                    context,
                    controller,
                    str,
                    faceId: v,
                  ),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.keyRound(tokens.accentSaffron, size: 20),
                  title: str.pinPadLabel,
                  subtitle: str.pinFallbackSub,
                  value: s.pinFallbackEnabled,
                  onChanged: (v) => _handleMethodChange(
                    context,
                    controller,
                    str,
                    pinFallback: v,
                  ),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                ListTile(
                  leading: AppIcons.keyRound(tokens.accentGold, size: 18),
                  title: Text(
                    s.pinIsSet ? str.changePinButton : 'Set 4-Digit PIN',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                  trailing: AppIcons.chevronRight(tokens.textMuted, size: 18),
                  onTap: () {
                    if (!s.pinIsSet) {
                      showCreatePinSheet(
                        context: context,
                        strings: str,
                        onPinCreated: (newPin) {
                          controller.updatePinCode(newPin);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('4-Digit Security PIN saved'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    } else {
                      showChangePinSheet(
                        context: context,
                        strings: str,
                        verifyPin: controller.verifyPin,
                        onPinChanged: (newPin) {
                          controller.updatePinCode(newPin);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(str.changePinButton),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionHeader(title: str.autoLockHeader, tokens: tokens),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AutoLockOption.presets.map((opt) {
                    final selected = s.autoLockSeconds == opt.seconds;
                    return ChoiceChip(
                      label: Text(opt.label(s.language)),
                      selected: selected,
                      selectedColor: tokens.accentSaffron,
                      backgroundColor: tokens.surfaceElevated,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? tokens.onAccent
                            : tokens.textSecondary,
                      ),
                      side: BorderSide(
                        color: selected
                            ? tokens.accentSaffron
                            : tokens.borderSubtle,
                      ),
                      onSelected: (_) =>
                          controller.setAutoLockSeconds(opt.seconds),
                    );
                  }).toList(),
                ),
                if (s.appLockEnabled && s.autoLockSeconds > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      AppIcons.timer(tokens.accentGold, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        str.autoLockCountdownLabel(controller.autoLockRemaining),
                        style: TextStyle(
                          fontSize: 12,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionHeader(title: str.sectionGuardHeader, tokens: tokens),
          const SizedBox(height: 4),
          Text(
            str.sectionGuardHint,
            style: TextStyle(fontSize: 12, color: tokens.textMuted),
          ),
          const SizedBox(height: 8),

          Material(
            color: tokens.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: tokens.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(GuardedSectionInfo.all.length, (idx) {
                final info = GuardedSectionInfo.all[idx];
                final guarded = s.sectionLocks[info.id] ?? false;
                final unlockedInSession =
                    controller.sessionUnlockedSections.contains(info.id);

                final iconFallbackType = switch (info.id) {
                  GuardedSectionId.membership =>
                    GuardedSectionIdFallbackType.membership,
                  GuardedSectionId.parivaarVault =>
                    GuardedSectionIdFallbackType.parivaarVault,
                  GuardedSectionId.documents =>
                    GuardedSectionIdFallbackType.documents,
                  GuardedSectionId.payments =>
                    GuardedSectionIdFallbackType.payments,
                  _ => GuardedSectionIdFallbackType.app,
                };

                return Column(
                  children: [
                    if (idx > 0) Divider(height: 1, color: tokens.borderSubtle),
                    ListTile(
                      onTap: guarded
                          ? () => controller.startSectionChallenge(info.id)
                          : null,
                      leading: AppIcons.sectionIcon(
                        iconFallbackType,
                        guarded ? tokens.accentGold : tokens.textMuted,
                        size: 20,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              info.title(s.language),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ),
                          if (guarded)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: unlockedInSession
                                    ? tokens.successSurface
                                    : tokens.accentSaffron
                                        .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                unlockedInSession
                                    ? str.unlockedSessionBadge
                                    : str.guardedBadge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: unlockedInSession
                                      ? tokens.success
                                      : tokens.accentGold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        info.subtitle(s.language),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: tokens.textMuted,
                        ),
                      ),
                      trailing: Switch(
                        value: guarded,
                        activeTrackColor: tokens.accentSaffron,
                        onChanged: (v) {
                          if (v) {
                            if (!s.pinIsSet) {
                              showCreatePinSheet(
                                context: context,
                                strings: str,
                                onPinCreated: (newPin) {
                                  controller.updatePinCode(newPin);
                                  controller.toggleSectionGuard(info.id, true);
                                },
                              );
                            } else {
                              controller.toggleSectionGuard(info.id, true);
                            }
                          } else {
                            if (s.pinIsSet) {
                              showVerifyPinSheet(
                                context: context,
                                strings: str,
                                verifyPin: controller.verifyPin,
                                title: 'Enter PIN to Unlock Tool',
                                onVerified: () {
                                  controller.toggleSectionGuard(info.id, false);
                                },
                              );
                            } else {
                              controller.toggleSectionGuard(info.id, false);
                            }
                          }
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<void> _handleMethodChange(
    BuildContext context,
    SecurityController controller,
    AppStrings str, {
    bool? touchId,
    bool? faceId,
    bool? pinFallback,
  }) async {
    if (touchId == true || faceId == true) {
      final available = await controller.isBiometricHardwareAvailable();
      if (!context.mounted) return;
      if (!available) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(str.biometricNotEnrolled),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (!controller.settings.pinIsSet) {
        await showCreatePinSheet(
          context: context,
          strings: str,
          onPinCreated: (newPin) {
            controller.updatePinCode(newPin);
            controller.setAuthMethod(
              touchId: touchId,
              faceId: faceId,
              pinFallback: pinFallback,
            );
          },
        );
        return;
      }
    }

    final ok = controller.setAuthMethod(
      touchId: touchId,
      faceId: faceId,
      pinFallback: pinFallback,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(str.unlockPromptSubtitle),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final SutradhaarTokens tokens;

  const _SectionHeader({required this.title, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        color: tokens.textMuted,
      ),
    );
  }
}

class _SwitchCard extends StatelessWidget {
  final SutradhaarTokens tokens;
  final Widget leading;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchCard({
    required this.tokens,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tokens.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: _SwitchTileRow(
        tokens: tokens,
        leading: leading,
        title: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _SwitchTileRow extends StatelessWidget {
  final SutradhaarTokens tokens;
  final Widget leading;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTileRow({
    required this.tokens,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => onChanged(!value),
      leading: leading,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: tokens.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11.5,
          color: tokens.textMuted,
        ),
      ),
      trailing: Switch(
        value: value,
        activeTrackColor: tokens.accentSaffron,
        onChanged: onChanged,
      ),
    );
  }
}

class _IntruderAlertBanner extends StatelessWidget {
  final AppStrings strings;
  final SutradhaarTokens tokens;
  final VoidCallback onDismiss;

  const _IntruderAlertBanner({
    required this.strings,
    required this.tokens,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.dangerSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.danger.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          AppIcons.camera(tokens.danger, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.intruderTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.danger,
                  ),
                ),
                Text(
                  strings.intruderSub,
                  style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: AppIcons.close(tokens.textSecondary, size: 18),
          ),
        ],
      ),
    );
  }
}
