import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../models/security_models.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/safe_lucide_icon.dart';
import '../widgets/security_sheets.dart';

class SecurityDashboardView extends StatefulWidget {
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
  State<SecurityDashboardView> createState() => _SecurityDashboardViewState();
}

class _SecurityDashboardViewState extends State<SecurityDashboardView> {
  int _activeTab = 0; // 0 = Protection & Auth, 1 = Tool Locks, 2 = Privacy & Stealth
  String _toolSearchQuery = '';

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final strings = widget.strings;
    final s = controller.settings;
    final str = strings;
    final isShieldActive = s.appLockEnabled;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: SutradhaarTheme.build(isDark: isDark),
      child: Builder(
        builder: (context) {
          final tokens = SutradhaarTheme.of(context);
          final activeGuardedCount = s.sectionLocks.values.where((v) => v).length;

          return Scaffold(
            backgroundColor: tokens.bgPrimary,
            appBar: widget.onBack == null
                ? null
                : AppBar(
                    backgroundColor: tokens.bgPrimary,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    leading: IconButton(
                      onPressed: widget.onBack,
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

                // Hero Security Shield Status Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tokens.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isShieldActive ? tokens.borderAccent : tokens.borderSubtle,
                      width: isShieldActive ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isShieldActive
                                  ? tokens.successSurface
                                  : tokens.warningSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: isShieldActive
                                  ? AppIcons.shieldCheck(tokens.success, size: 24)
                                  : AppIcons.shieldAlert(tokens.warning, size: 24),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isShieldActive
                                          ? str.protectionActive
                                          : str.protectionPaused,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: tokens.textPrimary,
                                      ),
                                    ),
                                    Switch(
                                      value: s.appLockEnabled,
                                      activeTrackColor: tokens.accentSaffron,
                                      onChanged: (enabled) => _handleMasterLockToggle(
                                        context,
                                        controller,
                                        str,
                                        s,
                                        enabled,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  isShieldActive
                                      ? str.protectionDescActive
                                      : str.protectionDescPaused,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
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
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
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
                              icon: AppIcons.keyRound(tokens.textPrimary, size: 14),
                              label: Text(
                                s.pinIsSet ? str.changePinButton : 'Set PIN',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textPrimary,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: tokens.borderSubtle),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 3-Option Segmented Navigation Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTabChip(
                        index: 0,
                        label: 'Protection & Auth',
                        icon: Icons.security_rounded,
                        tokens: tokens,
                      ),
                      const SizedBox(width: 8),
                      _buildTabChip(
                        index: 1,
                        label: 'Tool Locks ($activeGuardedCount)',
                        icon: Icons.lock_outline_rounded,
                        tokens: tokens,
                      ),
                      const SizedBox(width: 8),
                      _buildTabChip(
                        index: 2,
                        label: 'Privacy & Stealth',
                        icon: Icons.visibility_off_outlined,
                        tokens: tokens,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Active Tab Content
                if (_activeTab == 0) ...[
                  // Protection & Auth Methods Tab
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
                        ] else if (s.appLockEnabled && s.autoLockSeconds == 0) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              AppIcons.lock(tokens.accentSaffron, size: 14),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Sutradhaar will lock immediately whenever you switch away or put the app in background.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: tokens.accentSaffron,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else if (_activeTab == 1) ...[
                  // Tool Locks Tab (Categorized Active Tools)
                  _SectionHeader(title: str.sectionGuardHeader, tokens: tokens),
                  const SizedBox(height: 4),
                  Text(
                    'Lock individual tools with PIN or Biometrics. Active tools are grouped below.',
                    style: TextStyle(fontSize: 12, color: tokens.textMuted),
                  ),
                  const SizedBox(height: 10),

                  // Tool Search Input
                  TextField(
                    onChanged: (v) => setState(() => _toolSearchQuery = v.trim().toLowerCase()),
                    style: TextStyle(fontSize: 13, color: tokens.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search tools to lock...',
                      hintStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
                      prefixIcon: Icon(Icons.search_rounded, size: 18, color: tokens.textMuted),
                      filled: true,
                      fillColor: tokens.surfaceCard,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: tokens.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: tokens.borderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildCategorizedToolLocks(context, controller, tokens, str, s),
                ] else if (_activeTab == 2) ...[
                  // Privacy & Stealth Tab
                  _SectionHeader(title: str.stealthHeader, tokens: tokens),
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
                          leading: AppIcons.bellOff(tokens.accentSaffron, size: 19),
                          title: str.maskNotifTitle,
                          subtitle: str.maskNotifSub,
                          value: s.maskNotifications,
                          onChanged: (v) =>
                              controller.updateStealthSettings(maskNotifications: v),
                        ),
                        Divider(height: 1, color: tokens.borderSubtle),
                        _SwitchTileRow(
                          tokens: tokens,
                          leading: AppIcons.eyeOff(tokens.accentSaffron, size: 19),
                          title: str.blurRecentTitle,
                          subtitle: '${str.blurRecentSub} (Default OFF)',
                          value: s.blurRecentApps,
                          onChanged: (v) =>
                              controller.updateStealthSettings(blurRecentApps: v),
                        ),
                        Divider(height: 1, color: tokens.borderSubtle),
                        _SwitchTileRow(
                          tokens: tokens,
                          leading: AppIcons.vibrate(tokens.accentSaffron, size: 19),
                          title: str.vibrateErrorTitle,
                          subtitle: str.vibrateErrorSub,
                          value: s.vibrateOnError,
                          onChanged: (v) =>
                              controller.updateStealthSettings(vibrateOnError: v),
                        ),
                        Divider(height: 1, color: tokens.borderSubtle),
                        _SwitchTileRow(
                          tokens: tokens,
                          leading: AppIcons.camera(tokens.accentSaffron, size: 19),
                          title: str.intruderTitle,
                          subtitle: str.intruderSub,
                          value: s.intruderSelfieAlert,
                          onChanged: (v) =>
                              controller.updateStealthSettings(intruderSelfieAlert: v),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabChip({
    required int index,
    required String label,
    required IconData icon,
    required SutradhaarTokens tokens,
  }) {
    final isSelected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? tokens.accentSaffron : tokens.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? tokens.accentSaffron : tokens.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? tokens.onAccent : tokens.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? tokens.onAccent : tokens.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorizedToolLocks(
    BuildContext context,
    SecurityController controller,
    SutradhaarTokens tokens,
    AppStrings str,
    SecuritySettingsState s,
  ) {
    final q = _toolSearchQuery;
    final allSections = GuardedSectionInfo.all.where((info) {
      if (q.isEmpty) return true;
      final t = info.title(s.language).toLowerCase();
      final sub = info.subtitle(s.language).toLowerCase();
      return t.contains(q) || sub.contains(q);
    }).toList();

    if (allSections.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tokens.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.borderSubtle),
        ),
        child: Center(
          child: Text(
            'No matching tools found',
            style: TextStyle(fontSize: 13, color: tokens.textMuted),
          ),
        ),
      );
    }

    // Group sections by Category
    final Map<String, List<GuardedSectionInfo>> categories = {
      'Finance & Wealth': [],
      'Productivity & Notes': [],
      'Utilities & Tools': [],
    };

    for (final info in allSections) {
      final catName = switch (info.id) {
        GuardedSectionId.budget ||
        GuardedSectionId.khata ||
        GuardedSectionId.vault ||
        GuardedSectionId.emi ||
        GuardedSectionId.discount ||
        GuardedSectionId.split ||
        GuardedSectionId.warranty ||
        GuardedSectionId.mandi =>
          'Finance & Wealth',
        GuardedSectionId.calendar ||
        GuardedSectionId.notes ||
        GuardedSectionId.habits ||
        GuardedSectionId.history ||
        GuardedSectionId.datecalc =>
          'Productivity & Notes',
        _ => 'Utilities & Tools',
      };
      categories[catName]?.add(info);
    }

    return Column(
      children: categories.entries.where((e) => e.value.isNotEmpty).map((catEntry) {
        final catTitle = catEntry.key;
        final list = catEntry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 12,
                    decoration: BoxDecoration(
                      color: tokens.accentSaffron,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${catTitle.toUpperCase()} (${list.length})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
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
                  children: List.generate(list.length, (idx) {
                    final info = list[idx];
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
      }).toList(),
    );
  }

  static void _handleMasterLockToggle(
    BuildContext context,
    SecurityController controller,
    AppStrings str,
    SecuritySettingsState s,
    bool enabled,
  ) {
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
      final isHi = controller.settings.language == AppLanguage.hi;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHi
                ? 'कम से कम एक प्रमाणीकरण विधि (पिन या बायोमेट्रिक) सक्षम होनी चाहिए।'
                : 'At least one authentication method (PIN or Biometrics) must remain enabled.',
          ),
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
