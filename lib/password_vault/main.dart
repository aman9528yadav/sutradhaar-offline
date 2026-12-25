import 'package:flutter/material.dart';
import 'screens/generator_auditor_screen.dart';
import 'screens/vault_dashboard_screen.dart';
import 'state/vault_controller.dart';
import 'theme/vault_tokens.dart';
import 'widgets/pressable_scale.dart';
import 'widgets/toast_banner.dart';
import 'widgets/vault_icon.dart';

class PasswordVaultScreen extends StatefulWidget {
  final bool darkMode;
  const PasswordVaultScreen({super.key, this.darkMode = false});

  @override
  State<PasswordVaultScreen> createState() => _PasswordVaultScreenState();
}

class _PasswordVaultScreenState extends State<PasswordVaultScreen> {
  late final VaultController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VaultController()..init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final tokens = isDark ? VaultTokens.dark : VaultTokens.light;

    final ThemeData theme = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: tokens.canvasBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: tokens.accent,
        brightness: isDark ? Brightness.dark : Brightness.light,
        surface: tokens.surface,
        onSurface: tokens.textPrimary,
        primary: tokens.accent,
        onPrimary: tokens.onAccent,
        error: tokens.dangerBar,
        onError: tokens.onAccent,
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );

    return Theme(
      data: theme,
      child: _VaultMobileShell(controller: _controller),
    );
  }
}

class _VaultMobileShell extends StatelessWidget {
  final VaultController controller;

  const _VaultMobileShell({required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      backgroundColor: tokens.canvasBg,
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth >= 600;

                Widget mobileFrame = Container(
                  width: isWide ? 410 : double.infinity,
                  height: isWide ? constraints.maxHeight.clamp(560.0, 820.0) : double.infinity,
                  decoration: BoxDecoration(
                    color: tokens.shellBg,
                    borderRadius: isWide ? BorderRadius.circular(36) : BorderRadius.zero,
                    border: isWide
                        ? Border.all(color: tokens.border, width: 5)
                        : null,
                    boxShadow: isWide
                        ? [
                            BoxShadow(
                              color: tokens.textPrimary.withValues(alpha: 0.14),
                              blurRadius: 48,
                              offset: const Offset(0, 20),
                            ),
                          ]
                        : null,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                            decoration: BoxDecoration(
                              color: tokens.surface.withValues(alpha: 0.96),
                              border: Border(
                                bottom: BorderSide(color: tokens.border, width: 1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [tokens.accent, const Color(0xFF6366F1)],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: VaultIcon(
                                        name: 'shieldCheck',
                                        size: 16,
                                        color: tokens.onAccent,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'VaultKey',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                        color: tokens.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tokens.successBg,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: tokens.successBorder,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        'AES-256',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                          color: tokens.successText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.successBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: tokens.successBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    'Active',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: tokens.successText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                              child: AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 180),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                child: controller.activeTabIndex == 0
                                    ? KeyedSubtree(
                                        key: const ValueKey('tab-vault'),
                                        child: VaultDashboardScreen(controller: controller),
                                      )
                                    : KeyedSubtree(
                                        key: const ValueKey('tab-generator'),
                                        child: GeneratorAuditorScreen(controller: controller),
                                      ),
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: tokens.surface.withValues(alpha: 0.96),
                              border: Border(
                                top: BorderSide(color: tokens.border, width: 1),
                              ),
                            ),
                            child: Row(
                              children: [
                                _BottomNavItem(
                                  label: 'Vault',
                                  iconName: 'shieldCheck',
                                  selected: controller.activeTabIndex == 0,
                                  onTap: () => controller.setActiveTab(0),
                                ),
                                const SizedBox(width: 8),
                                _BottomNavItem(
                                  label: 'Generator',
                                  iconName: 'sliders',
                                  selected: controller.activeTabIndex == 1,
                                  onTap: () => controller.setActiveTab(1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      Positioned(
                        top: 56,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: ToastBanner(toast: controller.toast),
                        ),
                      ),
                    ],
                  ),
                );

                if (isWide) {
                  return Center(child: mobileFrame);
                }
                return mobileFrame;
              },
            ),
          );
        },
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String label;
  final String iconName;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    required this.iconName,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.96,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? tokens.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? tokens.accentBorder : Colors.transparent,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VaultIcon(
                name: iconName,
                size: 16,
                color: selected ? tokens.accent : tokens.textMuted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? tokens.accentDark : tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
