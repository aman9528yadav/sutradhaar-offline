import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../state/pocket_calc_controller.dart';
import '../theme/pocket_theme.dart';
import 'common_widgets.dart';

class FloatingThemeSwitcher extends StatelessWidget {
  final PocketCalcController controller;

  const FloatingThemeSwitcher({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isOpen = controller.isThemeMenuOpen;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1.0).animate(animation),
                alignment: Alignment.bottomRight,
                child: child,
              ),
            );
          },
          child: isOpen
              ? Container(
                  key: const ValueKey('theme_popover_open'),
                  width: 268,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tokens.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: tokens.borderStrong, width: 1.1),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.shadowColor,
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Theme & Mode',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                          _BrightnessSegmentedControl(
                            isDark: controller.isDarkMode,
                            onChanged: controller.setDarkMode,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Color Theme',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...PocketPalette.values.map((pal) {
                        final selected = controller.palette == pal;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: PressScaleButton(
                            onTap: () => controller.setPalette(pal),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? tokens.accentSoft
                                    : tokens.surfaceMuted,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? tokens.accent
                                      : tokens.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: pal.swatchColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: tokens.borderStrong,
                                        width: 1,
                                      ),
                                    ),
                                    child: selected
                                        ? Icon(
                                            LucideIcons.check,
                                            size: 12,
                                            color: tokens.onAccent,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      pal.displayName,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selected
                                            ? tokens.textPrimary
                                            : tokens.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    controller.isDarkMode ? 'Dark' : 'Soft Light',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? tokens.accent
                                          : tokens.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('theme_popover_closed')),
        ),
        if (false)
          PressScaleButton(
            onTap: controller.toggleThemeMenu,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isOpen ? tokens.accent : tokens.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isOpen ? tokens.accent : tokens.borderStrong,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: tokens.shadowColor,
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOpen ? LucideIcons.x : LucideIcons.palette,
                  size: 18,
                  color: isOpen ? tokens.onAccent : tokens.accent,
                ),
                const SizedBox(width: 7),
                Text(
                  controller.palette.displayName,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isOpen ? tokens.onAccent : tokens.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrightnessSegmentedControl extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const _BrightnessSegmentedControl({
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: tokens.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tokens.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeChip(
            icon: LucideIcons.sun,
            selected: !isDark,
            onTap: () => onChanged(false),
          ),
          _ModeChip(
            icon: LucideIcons.moon,
            selected: isDark,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? tokens.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 15,
          color: selected ? tokens.onAccent : tokens.textMuted,
        ),
      ),
    );
  }
}
