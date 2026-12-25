import 'package:flutter/material.dart';
import 'models/warranty_models.dart';
import 'sheets/add_edit_warranty_sheet.dart';
import 'sheets/claim_support_sheet.dart';
import 'sheets/warranty_detail_sheet.dart';
import 'state/vault_controller.dart';
import 'theme/vault_theme.dart';
import 'views/alerts_view.dart';
import 'views/home_view.dart';
import 'views/vault_view.dart';
import 'widgets/app_icon.dart';

class WarrantyVaultScreen extends StatefulWidget {
  final bool darkMode;
  const WarrantyVaultScreen({super.key, this.darkMode = false});

  @override
  State<WarrantyVaultScreen> createState() => _WarrantyVaultScreenState();
}

class _WarrantyVaultScreenState extends State<WarrantyVaultScreen> {
  late final VaultController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VaultController();
    _controller.initialize(globalDarkMode: widget.darkMode);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final VaultThemeTokens t = widget.darkMode
            ? VaultThemeTokens.dark
            : VaultThemeTokens.light;
        return Theme(
          data: t.toMaterialTheme(),
          child: _VaultShell(controller: _controller),
        );
      },
    );
  }
}

class _VaultShell extends StatefulWidget {
  const _VaultShell({required this.controller});

  final VaultController controller;

  @override
  State<_VaultShell> createState() => _VaultShellState();
}

class _VaultShellState extends State<_VaultShell> {
  bool _fabPressed = false;

  @override
  Widget build(BuildContext context) {
    final VaultController c = widget.controller;
    final VaultThemeTokens t = c.tokens;
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final int alertBadgeCount = c.totalAlertsBadge;
    final EnrichedWarrantyItem? detailItem = c.selectedWarranty;
    final EnrichedWarrantyItem? claimItem = c.claimSheetWarranty;

    return Scaffold(
      backgroundColor: t.scaffoldBg,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wideScreen = constraints.maxWidth >= 900;

          final Widget mobileFrame = Container(
            width: wideScreen ? 402 : double.infinity,
            height: wideScreen ? 844 : double.infinity,
            decoration: BoxDecoration(
              color: t.scaffoldBg,
              borderRadius:
                  wideScreen ? BorderRadius.circular(44) : BorderRadius.zero,
              border: wideScreen
                  ? Border.all(
                      color: t.isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFF0F172A),
                      width: 10,
                    )
                  : null,
              boxShadow: wideScreen
                  ? const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 32,
                        offset: Offset(0, 18),
                      ),
                    ]
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: <Widget>[
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 76),
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: switch (c.activeTab) {
                        VaultTab.home => KeyedSubtree(
                            key: const ValueKey<String>('tab-home'),
                            child: HomeView(controller: c),
                          ),
                        VaultTab.vault => KeyedSubtree(
                            key: const ValueKey<String>('tab-vault'),
                            child: VaultView(controller: c),
                          ),
                        VaultTab.alerts => KeyedSubtree(
                            key: const ValueKey<String>('tab-alerts'),
                            child: AlertsView(controller: c),
                          ),
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 52,
                  left: 24,
                  right: 24,
                  child: IgnorePointer(
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      transitionBuilder:
                          (Widget child, Animation<double> anim) {
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, -0.25),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: c.toastMessage != null
                          ? Center(
                              key: ValueKey<String>(c.toastMessage!),
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 320),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xF20F172A),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFF10B981)
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const AppIcon(
                                      AppIconName.checkCircle2,
                                      size: 14,
                                      color: Color(0xFF34D399),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        c.toastMessage!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('toast-empty'),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.navBarBg,
                      border: Border(top: BorderSide(color: t.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: SizedBox(
                        height: 68,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            _navItem(
                              label: 'Home',
                              icon: AppIconName.home,
                              active: c.activeTab == VaultTab.home,
                              tokens: t,
                              onTap: () => c.dispatch(
                                const NavigateTabEvent(VaultTab.home),
                              ),
                            ),
                            _navItem(
                              label: 'Vault',
                              icon: AppIconName.shieldCheck,
                              active: c.activeTab == VaultTab.vault,
                              tokens: t,
                              onTap: () => c.dispatch(
                                const NavigateTabEvent(VaultTab.vault),
                              ),
                            ),
                            GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _fabPressed = true),
                              onTapUp: (_) {
                                setState(() => _fabPressed = false);
                                c.dispatch(const OpenAddFormEvent());
                              },
                              onTapCancel: () =>
                                  setState(() => _fabPressed = false),
                              child: AnimatedScale(
                                scale: _fabPressed && !reduceMotion ? 0.95 : 1.0,
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 120),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: <Color>[
                                            Color(0xFF059669),
                                            Color(0xFF14B8A6),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: t.accent
                                                .withValues(alpha: 0.3),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const AppIcon(
                                        AppIconName.plus,
                                        size: 22,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Add',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: t.accentSoftText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _navItem(
                              label: 'Alerts',
                              icon: AppIconName.bell,
                              active: c.activeTab == VaultTab.alerts,
                              badgeCount: alertBadgeCount,
                              tokens: t,
                              onTap: () => c.dispatch(
                                const NavigateTabEvent(VaultTab.alerts),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (detailItem != null)
                  WarrantyDetailSheet(
                    enriched: detailItem,
                    tokens: t,
                    copiedSerialId: c.copiedSerialId,
                    onEvent: c.dispatch,
                  ),
                if (c.isFormOpen)
                  AddEditWarrantySheet(
                    initialItem: c.editingWarranty,
                    tokens: t,
                    onEvent: c.dispatch,
                  ),
                if (claimItem != null)
                  ClaimSupportSheet(
                    enriched: claimItem,
                    tokens: t,
                    onEvent: c.dispatch,
                  ),
              ],
            ),
          );

          if (!wideScreen) return mobileFrame;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[t.outerBackdropStart, t.outerBackdropEnd],
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 360,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentSoftBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: t.borderAccent),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AppIcon(
                                  AppIconName.sparkles,
                                  size: 14,
                                  color: t.accentSoftText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Flutter Native Parity Prototype',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: t.accentSoftText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'WarrantyVault',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Mobile-first warranty & claim tracker with receipt image vault, service history logs, configurable expiry cadence, swipe actions, and JSON/CSV export/import.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: t.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: t.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    AppIcon(
                                      AppIconName.info,
                                      size: 16,
                                      color: t.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Architecture & Parity',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: t.accent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '• VaultController + VaultEvent unidirectional state\n'
                                  '• Swipe right to Claim, swipe left to Edit cards\n'
                                  '• Configurable ${c.reminderCadenceDays}-day expiry cadence\n'
                                  '• Export or import JSON / CSV anytime',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.6,
                                    color: t.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: <Widget>[
                                    if (false)
                                      GestureDetector(
                                        onTap: () => c.dispatch(
                                          const ToggleDarkModeEvent(),
                                        ),
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: 40,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.accentSoftBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            AppIcon(
                                              t.isDark
                                                  ? AppIconName.sun
                                                  : AppIconName.moon,
                                              size: 14,
                                              color: t.accentSoftText,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              t.isDark
                                                  ? 'Light Mode'
                                                  : 'Dark Mode',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: t.accentSoftText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => c.dispatch(
                                        const ResetDemoDataEvent(),
                                      ),
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: 40,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.surfaceSubtle,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            AppIcon(
                                              AppIconName.rotateCcw,
                                              size: 14,
                                              color: t.textPrimary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Reset Sample',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: t.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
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
                    const SizedBox(width: 32),
                    mobileFrame,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _navItem({
    required String label,
    required AppIconName icon,
    required bool active,
    required VaultThemeTokens tokens,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    final Color fg = active ? tokens.accent : tokens.navInactive;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 60),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                AppIcon(icon, size: 20, color: fg),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF43F5E),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: tokens.surface,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
