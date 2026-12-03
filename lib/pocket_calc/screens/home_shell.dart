import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/calc_models.dart';
import '../state/pocket_calc_controller.dart';
import '../theme/pocket_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/floating_theme_picker.dart';
import 'discount_view.dart';
import 'emi_view.dart';
import 'split_bill_view.dart';

class HomeShell extends StatelessWidget {
  final PocketCalcController controller;

  const HomeShell({super.key, required this.controller});

  String get _activeTabTitle {
    switch (controller.activeTab) {
      case CalcTab.discount:
        return 'Discount';
      case CalcTab.emi:
        return 'Loan EMI';
      case CalcTab.splitBill:
        return 'Split Bill';
    }
  }

  Widget _buildActiveView() {
    switch (controller.activeTab) {
      case CalcTab.discount:
        return DiscountView(
          key: const ValueKey('view_discount'),
          controller: controller,
        );
      case CalcTab.emi:
        return EmiView(
          key: const ValueKey('view_emi'),
          controller: controller,
        );
      case CalcTab.splitBill:
        return SplitBillView(
          key: const ValueKey('view_split_bill'),
          controller: controller,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final currency = controller.currency;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final handled = controller.handleHeaderBack();
        if (!handled && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.scaffoldBg,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  _TopHeaderBar(
                    controller: controller,
                    activeTabTitle: _activeTabTitle,
                    currencySymbol: currency.symbol,
                    currencyLabel: currency.label,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final offsetTween = Tween<Offset>(
                          begin: const Offset(0, 0.025),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: offsetTween,
                            child: child,
                          ),
                        );
                      },
                      child: _buildActiveView(),
                    ),
                  ),
                ],
              ),
              if (controller.isThemeMenuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: controller.closeThemeMenu,
                    behavior: HitTestBehavior.translucent,
                    child: AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 160),
                      child: Container(
                        color: tokens.shadowColor.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: 20 + MediaQuery.of(context).padding.bottom,
                child: FloatingThemeSwitcher(controller: controller),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopHeaderBar extends StatelessWidget {
  final PocketCalcController controller;
  final String activeTabTitle;
  final String currencySymbol;
  final String currencyLabel;

  const _TopHeaderBar({
    required this.controller,
    required this.activeTabTitle,
    required this.currencySymbol,
    required this.currencyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: tokens.surfaceCard,
        border: Border(
          bottom: BorderSide(color: tokens.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        children: [
          PressScaleButton(
            onTap: () {
              final handled = controller.handleHeaderBack();
              if (!handled && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.borderSubtle),
              ),
              child: Icon(
                LucideIcons.arrowLeft,
                size: 16,
                color: tokens.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tokens.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              LucideIcons.calculator,
              size: 18,
              color: tokens.accent,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Row(
              children: [
                Text(
                  'PocketCalc',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    activeTabTitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: tokens.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PressScaleButton(
            onTap: controller.cycleCurrency,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: tokens.accent.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currencySymbol,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.accent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    currencyLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    LucideIcons.arrowLeftRight,
                    size: 13,
                    color: tokens.accent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final PocketCalcController controller;

  const _BottomNavBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottomInset),
      decoration: BoxDecoration(
        color: tokens.navBg,
        border: Border(
          top: BorderSide(color: tokens.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        children: [
          _NavItem(
            label: 'Discount',
            icon: LucideIcons.percent,
            selected: controller.activeTab == CalcTab.discount,
            onTap: () => controller.selectTab(CalcTab.discount),
          ),
          const SizedBox(width: 8),
          _NavItem(
            label: 'Loan EMI',
            icon: LucideIcons.landmark,
            selected: controller.activeTab == CalcTab.emi,
            onTap: () => controller.selectTab(CalcTab.emi),
          ),
          const SizedBox(width: 8),
          _NavItem(
            label: 'Split Bill',
            icon: LucideIcons.receipt,
            selected: controller.activeTab == CalcTab.splitBill,
            onTap: () => controller.selectTab(CalcTab.splitBill),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Expanded(
      child: PressScaleButton(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? tokens.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? tokens.accent.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? tokens.accent : tokens.textMuted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? tokens.accent : tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
