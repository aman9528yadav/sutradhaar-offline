import 'package:flutter/material.dart';
import '../theme/sutradhaar_theme.dart';
import 'app_icon.dart';

class SpringToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final SutradhaarThemeTokens tokens;

  const SpringToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Duration duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        toggled: value,
        button: true,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: 46,
          height: 27,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: value ? tokens.accent : tokens.toggleTrackOff,
          ),
          child: AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutBack,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PressableScaleTile extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const PressableScaleTile({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  State<PressableScaleTile> createState() => _PressableScaleTileState();
}

class _PressableScaleTileState extends State<PressableScaleTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class SettingsSectionCard extends StatelessWidget {
  final String? sectionLabel;
  final List<Widget> children;
  final SutradhaarThemeTokens tokens;

  const SettingsSectionCard({
    super.key,
    this.sectionLabel,
    required this.children,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sectionLabel != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 7),
            child: Text(
              sectionLabel!.toUpperCase(),
              style: TextStyle(
                fontSize: 11 * tokens.textScaleFactor,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: tokens.textMuted,
              ),
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: tokens.cardBackground,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.borderSubtle, width: 1),
            boxShadow: tokens.isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Column(
            children: _intersperseDividers(children),
          ),
        ),
      ],
    );
  }

  List<Widget> _intersperseDividers(List<Widget> items) {
    final List<Widget> output = [];
    for (int i = 0; i < items.length; i++) {
      output.add(items[i]);
      if (i < items.length - 1) {
        output.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: tokens.borderSubtle,
          ),
        );
      }
    }
    return output;
  }
}

class SettingToggleRow extends StatelessWidget {
  final AppGlyph glyph;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final SutradhaarThemeTokens tokens;

  const SettingToggleRow({
    super.key,
    required this.glyph,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 15,
          vertical: tokens.rowVerticalPadding,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: tokens.pillBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: AppIcon(glyph, size: 17, color: tokens.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tokens.bodyStyle(14, weight: FontWeight.w600),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: tokens.bodyStyle(
                        12,
                        weight: FontWeight.w400,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            SpringToggleSwitch(
              value: value,
              onChanged: onChanged,
              tokens: tokens,
            ),
          ],
        ),
      ),
    );
  }
}

class SettingSegmentedRow extends StatelessWidget {
  final AppGlyph glyph;
  final String title;
  final String? subtitle;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final SutradhaarThemeTokens tokens;

  const SettingSegmentedRow({
    super.key,
    required this.glyph,
    required this.title,
    this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 15,
        vertical: tokens.rowVerticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tokens.pillBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: AppIcon(glyph, size: 17, color: tokens.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tokens.bodyStyle(14, weight: FontWeight.w600),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: tokens.bodyStyle(
                          12,
                          weight: FontWeight.w400,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: tokens.pillBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.borderSubtle),
            ),
            child: Row(
              children: options.map((opt) {
                final bool isSelected = opt == selected;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelected(opt),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? tokens.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        opt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12 * tokens.textScaleFactor,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? tokens.onAccent : tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
