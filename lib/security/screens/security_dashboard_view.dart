import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../models/security_models.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/safe_lucide_icon.dart';
import '../widgets/security_sheets.dart';
import '../widgets/sutradhaar_emblem.dart';

class SecurityDashboardView extends StatelessWidget {
  final SecurityController controller;
  final AppStrings strings;

  const SecurityDashboardView({
    super.key,
    required this.controller,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final s = controller.settings;
    final str = strings;
    final isShieldActive = s.appLockEnabled;

    return Scaffold(
      backgroundColor: tokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: tokens.bgPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            const SutradhaarMandalaEmblem(size: 34),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  str.brandName,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  str.brandTagline,
                  style: TextStyle(
                    fontSize: 11,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: str.lockNow,
            onPressed: () => controller.lockAppNow(),
            icon: AppIcons.lock(tokens.accentGold, size: 20),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: controller.toggleLanguage,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: tokens.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tokens.borderSubtle),
                ),
                child: Text(
                  s.language == AppLanguage.hi ? 'EN' : 'हिन्दी',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.accentGold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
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
                            onPressed: () => controller.lockAppNow(),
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
                            onPressed: () =>
                                controller.lockAppNow(simulatedTimeout: true),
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
            onChanged: controller.setMasterLock,
          ),

          const SizedBox(height: 18),
          _SectionHeader(title: str.authMethodsHeader, tokens: tokens),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.borderSubtle),
            ),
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
                    str.changePinButton,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                  trailing: AppIcons.chevronRight(tokens.textMuted, size: 18),
                  onTap: () => showChangePinSheet(
                    context: context,
                    strings: str,
                    currentSavedPin: s.pinCode,
                    onPinChanged: (newPin) {
                      controller.updatePinCode(newPin);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(str.changePinButton),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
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

          Container(
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.borderSubtle),
            ),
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
                };

                return Column(
                  children: [
                    if (idx > 0) Divider(height: 1, color: tokens.borderSubtle),
                    ListTile(
                      onTap: () => controller.startSectionChallenge(info.id),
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
                        onChanged: (v) =>
                            controller.toggleSectionGuard(info.id, v),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),

          const SizedBox(height: 18),
          _SectionHeader(title: str.stealthHeader, tokens: tokens),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.borderSubtle),
            ),
            child: Column(
              children: [
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.bellOff(tokens.accentSaffron, size: 18),
                  title: str.maskNotifTitle,
                  subtitle: str.maskNotifSub,
                  value: s.maskNotifications,
                  onChanged: (v) =>
                      controller.updateStealthSettings(maskNotifications: v),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.eyeOff(tokens.accentSaffron, size: 18),
                  title: str.blurRecentTitle,
                  subtitle: str.blurRecentSub,
                  value: s.blurRecentApps,
                  onChanged: (v) =>
                      controller.updateStealthSettings(blurRecentApps: v),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.vibrate(tokens.accentSaffron, size: 18),
                  title: str.vibrateErrorTitle,
                  subtitle: str.vibrateErrorSub,
                  value: s.vibrateOnError,
                  onChanged: (v) =>
                      controller.updateStealthSettings(vibrateOnError: v),
                ),
                Divider(height: 1, color: tokens.borderSubtle),
                _SwitchTileRow(
                  tokens: tokens,
                  leading: AppIcons.camera(tokens.accentSaffron, size: 18),
                  title: str.intruderTitle,
                  subtitle: str.intruderSub,
                  value: s.intruderSelfieAlert,
                  onChanged: (v) =>
                      controller.updateStealthSettings(intruderSelfieAlert: v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionHeader(title: str.activityLogHeader, tokens: tokens),
              if (s.logs.isNotEmpty)
                TextButton.icon(
                  onPressed: controller.clearActivityLogs,
                  icon: AppIcons.trash(tokens.textMuted, size: 14),
                  label: Text(
                    str.clearLogs,
                    style: TextStyle(fontSize: 12, color: tokens.textMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),

          Container(
            decoration: BoxDecoration(
              color: tokens.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.borderSubtle),
            ),
            child: s.logs.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(18),
                    child: Center(
                      child: Text(
                        '—',
                        style: TextStyle(color: tokens.textMuted),
                      ),
                    ),
                  )
                : Column(
                    children: List.generate(s.logs.length, (i) {
                      final entry = s.logs[i];
                      final isAlert =
                          entry.kind == SecurityLogKind.intruderAlert ||
                              entry.kind == SecurityLogKind.lockoutTriggered ||
                              entry.kind == SecurityLogKind.unlockFailed;
                      final hh =
                          entry.timestamp.hour.toString().padLeft(2, '0');
                      final mm =
                          entry.timestamp.minute.toString().padLeft(2, '0');

                      return Column(
                        children: [
                          if (i > 0)
                            Divider(height: 1, color: tokens.borderSubtle),
                          ListTile(
                            dense: true,
                            leading: AppIcons.history(
                              isAlert ? tokens.danger : tokens.accentGold,
                              size: 16,
                            ),
                            title: Text(
                              entry.title(s.language),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isAlert
                                    ? tokens.danger
                                    : tokens.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              entry.detail(s.language),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.textMuted,
                              ),
                            ),
                            trailing: Text(
                              '$hh:$mm',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textMuted,
                              ),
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
  }

  static void _handleMethodChange(
    BuildContext context,
    SecurityController controller,
    AppStrings str, {
    bool? touchId,
    bool? faceId,
    bool? pinFallback,
  }) {
    final ok = controller.setAuthMethod(
      touchId: touchId,
      faceId: faceId,
      pinFallback: pinFallback,
    );
    if (!ok) {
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
    return Container(
      decoration: BoxDecoration(
        color: tokens.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.borderSubtle),
      ),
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
