import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import '../theme/pocket_theme.dart';

class PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;

  const PressScaleButton({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 95),
  });

  @override
  State<PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<PressScaleButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: widget.child,
        ),
      ),
    );
  }
}

class PocketSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool elevated;

  const PocketSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final cardColor =
        color ?? (elevated ? tokens.surfaceElevated : tokens.surfaceCard);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      padding: padding,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: tokens.shadowColor,
            blurRadius: elevated ? 16 : 8,
            offset: Offset(0, elevated ? 6 : 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SamplePreviewBadge extends StatelessWidget {
  final bool visible;

  const SamplePreviewBadge({super.key, required this.visible});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: visible
          ? Container(
              key: const ValueKey('sample_badge_active'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: tokens.accent.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.eye,
                    size: 12,
                    color: tokens.accent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Sample Preview',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: tokens.accent,
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(key: ValueKey('sample_badge_hidden')),
    );
  }
}

class PocketNumericField extends StatefulWidget {
  final String label;
  final String value;
  final String hintText;
  final String? prefixText;
  final String? suffixText;
  final IconData leadingIcon;
  final bool allowDecimal;
  final ValueChanged<String> onChanged;

  const PocketNumericField({
    super.key,
    required this.label,
    required this.value,
    required this.hintText,
    required this.leadingIcon,
    required this.onChanged,
    this.prefixText,
    this.suffixText,
    this.allowDecimal = true,
  });

  @override
  State<PocketNumericField> createState() => _PocketNumericFieldState();
}

class _PocketNumericFieldState extends State<PocketNumericField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode()
      ..addListener(() {
        if (mounted) {
          setState(() => _hasFocus = _focusNode.hasFocus);
        }
      });
  }

  @override
  void didUpdateWidget(covariant PocketNumericField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      final selection = _controller.selection;
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: selection.baseOffset <= widget.value.length
            ? selection
            : TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasText = widget.value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _hasFocus ? tokens.accent : tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: tokens.inputBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hasFocus ? tokens.accent : tokens.borderSubtle,
              width: _hasFocus ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(
                widget.leadingIcon,
                size: 18,
                color: _hasFocus ? tokens.accent : tokens.textMuted,
              ),
              if (widget.prefixText != null) ...[
                const SizedBox(width: 8),
                Text(
                  widget.prefixText!,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: widget.allowDecimal,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      widget.allowDecimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
                    ),
                  ],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: tokens.textMuted,
                    ),
                  ),
                  onChanged: widget.onChanged,
                ),
              ),
              if (widget.suffixText != null) ...[
                Text(
                  widget.suffixText!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (hasText)
                GestureDetector(
                  onTap: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Icon(
                      LucideIcons.xCircle,
                      size: 16,
                      color: tokens.textMuted,
                    ),
                  ),
                )
              else
                const SizedBox(width: 6),
            ],
          ),
        ),
      ],
    );
  }
}

class BreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const BreakdownRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 14 : 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? tokens.textPrimary : tokens.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 13.5,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class PocketErrorFallbackCard extends StatelessWidget {
  final String message;
  final VoidCallback onReset;

  const PocketErrorFallbackCard({
    super.key,
    required this.message,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: PocketSurfaceCard(
          elevated: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.circleAlert, color: tokens.danger, size: 32),
              const SizedBox(height: 10),
              Text(
                'Display Recovery',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: tokens.textSecondary),
              ),
              const SizedBox(height: 14),
              PressScaleButton(
                onTap: onReset,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: tokens.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.rotateCcw, size: 16, color: tokens.onAccent),
                      const SizedBox(width: 6),
                      Text(
                        'Reset State',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: tokens.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
