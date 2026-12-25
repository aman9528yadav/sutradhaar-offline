import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'screens/galla_shift_tab.dart';
import 'screens/mandi_compare_tab.dart';
import 'screens/mandi_rates_tab.dart';
import 'screens/weigh_calculator_tab.dart';
import 'services/feedback_service.dart';
import 'services/storage_service.dart';
import 'state/mandi_app_controller.dart';
import 'theme/app_theme_tokens.dart';
import 'widgets/app_icon.dart';
import 'widgets/how_to_use_sheet.dart';
import 'widgets/motion_primitives.dart';

class MandiScreen extends StatefulWidget {
  final bool darkMode;
  const MandiScreen({super.key, this.darkMode = false});

  @override
  State<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends State<MandiScreen> {
  MandiAppController? _controller;

  @override
  void initState() {
    super.initState();
    StorageService.init().then((storage) {
      if (!mounted) return;
      final ctrl = MandiAppController(storage);
      ctrl.setDarkMode(widget.darkMode);
      setState(() => _controller = ctrl);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ui = controller.ui;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: ui.outerBg,
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: const Color(0xFF10B981),
                    onPrimary: const Color(0xFF041F17),
                    secondary: const Color(0xFFFCD34D),
                    onSecondary: const Color(0xFF022C22),
                    surface: ui.shellBg,
                    onSurface: ui.textPrimary,
                  )
                : ColorScheme.light(
                    primary: const Color(0xFF065F46),
                    onPrimary: Colors.white,
                    secondary: const Color(0xFFFCD34D),
                    onSecondary: const Color(0xFF022C22),
                    surface: ui.shellBg,
                    onSurface: ui.textPrimary,
                  ),
          ),
          child: MandiShellScreen(controller: controller),
        );
      },
    );
  }
}

class MandiShellScreen extends StatelessWidget {
  final MandiAppController controller;

  const MandiShellScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ui = controller.ui;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final reduceMotion =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;

        return Scaffold(
          backgroundColor: ui.outerBg,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: ui.shellBg,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        decoration: BoxDecoration(
                          color: ui.headerBg,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1F000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBBF24),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const AppIcon(
                                lucideIcon: LucideIcons.wheat,
                                fallbackIcon: Icons.grass,
                                size: 20,
                                color: Color(0xFF022C22),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'मंडी भाव व व्यापार सूट',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: ui.headerText,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFDE68A),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'FREE',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF022C22),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'अपडेट: ${controller.liveHeaderTimestamp}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: ui.headerSubText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (false)
                              PressScaleBox(
                                onTap: controller.toggleThemeMode,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF125240)
                                      : const Color(0xFF065F46),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0x99FBBF24)
                                        : const Color(0xFF047857),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const AppIcon(
                                      lucideIcon: LucideIcons.sparkles,
                                      fallbackIcon: Icons.auto_awesome,
                                      size: 14,
                                      color: Color(0xFFFCD34D),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isDark ? 'एमरल्ड' : 'लाइट',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFFFCD34D)
                                            : const Color(0xFFD1FAE5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            PressScaleBox(
                              onTap: () {
                                FeedbackService.lightTap();
                                showHowToUseModalSheet(
                                  context: context,
                                  ui: ui,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF065F46),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF047857),
                                  ),
                                ),
                                child: const AppIcon(
                                  lucideIcon: LucideIcons.helpCircle,
                                  fallbackIcon: Icons.help_outline,
                                  size: 16,
                                  color: Color(0xFFFCD34D),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            PressScaleBox(
                              onTap: controller.toggleOfflineMode,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: controller.isOfflineMode
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFF065F46),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: controller.isOfflineMode
                                        ? const Color(0xFFFDE68A)
                                        : const Color(0xFF047857),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(
                                      lucideIcon: controller.isOfflineMode
                                          ? LucideIcons.wifiOff
                                          : LucideIcons.wifi,
                                      fallbackIcon: controller.isOfflineMode
                                          ? Icons.wifi_off
                                          : Icons.wifi,
                                      size: 14,
                                      color: controller.isOfflineMode
                                          ? const Color(0xFF020617)
                                          : const Color(0xFF6EE7B7),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      controller.isOfflineMode
                                          ? 'ऑफ़लाइन'
                                          : 'लाइव',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: controller.isOfflineMode
                                            ? const Color(0xFF020617)
                                            : const Color(0xFFD1FAE5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _buildCurrentTab(controller),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ui.navBg,
                          border: Border(
                            top: BorderSide(color: ui.navBorder, width: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            _BottomNavButton(
                              ui: ui,
                              active: controller.activeTab == MainNavTab.mandi,
                              onTap: () =>
                                  controller.setActiveTab(MainNavTab.mandi),
                              lucideIcon: LucideIcons.wheat,
                              fallbackIcon: Icons.grass,
                              label: 'मंडी भाव',
                            ),
                            _BottomNavButton(
                              ui: ui,
                              active:
                                  controller.activeTab == MainNavTab.compare,
                              onTap: () =>
                                  controller.setActiveTab(MainNavTab.compare),
                              lucideIcon: LucideIcons.barChart3,
                              fallbackIcon: Icons.bar_chart,
                              label: 'भाव तुलना',
                            ),
                            _BottomNavButton(
                              ui: ui,
                              active: controller.activeTab == MainNavTab.weigh,
                              onTap: () =>
                                  controller.setActiveTab(MainNavTab.weigh),
                              lucideIcon: LucideIcons.scale,
                              fallbackIcon: Icons.scale,
                              label: 'तौल हिसाब',
                            ),
                            _BottomNavButton(
                              ui: ui,
                              active: controller.activeTab == MainNavTab.galla,
                              onTap: () =>
                                  controller.setActiveTab(MainNavTab.galla),
                              lucideIcon: LucideIcons.wallet,
                              fallbackIcon: Icons.account_balance_wallet,
                              label: 'गल्ला हिसाब',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrentTab(MandiAppController c) {
    switch (c.activeTab) {
      case MainNavTab.mandi:
        return MandiRatesTabView(
          key: const ValueKey('tab-mandi'),
          controller: c,
        );
      case MainNavTab.compare:
        return MandiCompareTabView(
          key: const ValueKey('tab-compare'),
          controller: c,
        );
      case MainNavTab.weigh:
        return LooseRateCalculatorView(
          key: const ValueKey('tab-weigh'),
          controller: c,
        );
      case MainNavTab.galla:
        return GallaShiftTallyView(
          key: const ValueKey('tab-galla'),
          controller: c,
        );
    }
  }
}

class _BottomNavButton extends StatelessWidget {
  final AppThemeTokens ui;
  final bool active;
  final VoidCallback onTap;
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final String label;

  const _BottomNavButton({
    required this.ui,
    required this.active,
    required this.onTap,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressScaleBox(
        pressedScale: 0.96,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? ui.navActiveBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                lucideIcon: lucideIcon,
                fallbackIcon: fallbackIcon,
                size: 20,
                color: active
                    ? ui.navActiveText
                    : ui.navInactiveText.withValues(alpha: 0.75),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? ui.navActiveText : ui.navInactiveText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
