import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/feedback_service.dart';
import '../theme/sutradhaar_theme.dart';
import 'safe_lucide_icon.dart';

class PinKeypadWidget extends StatefulWidget {
  final String enteredPin;
  final int errorSequence;
  final String? errorText;
  final bool isLockedOut;
  final int lockoutSeconds;
  final String lockoutTitle;
  final String lockoutSubtitle;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onForgotPin;
  final String? forgotPinLabel;

  const PinKeypadWidget({
    super.key,
    required this.enteredPin,
    required this.errorSequence,
    required this.errorText,
    required this.isLockedOut,
    required this.lockoutSeconds,
    required this.lockoutTitle,
    required this.lockoutSubtitle,
    required this.onDigit,
    required this.onBackspace,
    this.onForgotPin,
    this.forgotPinLabel,
  });

  @override
  State<PinKeypadWidget> createState() => _PinKeypadWidgetState();
}

class _PinKeypadWidgetState extends State<PinKeypadWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didUpdateWidget(covariant PinKeypadWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorSequence != oldWidget.errorSequence &&
        widget.errorSequence > 0) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final disableMotion = MediaQuery.of(context).disableAnimations;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            final t = _shakeController.value;
            final dx = disableMotion || !_shakeController.isAnimating
                ? 0.0
                : math.sin(t * math.pi * 6) * 12.0 * (1.0 - t);
            return Transform.translate(
              offset: Offset(dx, 0),
              child: child,
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final filled = index < widget.enteredPin.length;
              final dotColor = widget.isLockedOut || hasError
                  ? tokens.danger
                  : (filled ? tokens.accentGold : tokens.borderSubtle);

              return AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: filled ? 16 : 14,
                height: filled ? 16 : 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? dotColor : Colors.transparent,
                  border: Border.all(
                    color: dotColor,
                    width: 2,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        if (widget.isLockedOut)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.dangerSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.danger.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                Text(
                  widget.lockoutTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.lockoutSubtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else if (hasError)
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tokens.danger,
            ),
          )
        else
          const SizedBox(height: 18),
        const SizedBox(height: 16),
        _buildKeypadGrid(tokens),
        if (widget.onForgotPin != null && widget.forgotPinLabel != null) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              FeedbackService.selection();
              widget.onForgotPin!();
            },
            child: Text(
              widget.forgotPinLabel!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: tokens.accentGold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKeypadGrid(SutradhaarTokens tokens) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) {
                return const SizedBox(width: 68, height: 56);
              }
              if (key == 'del') {
                return SizedBox(
                  width: 68,
                  height: 56,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: widget.isLockedOut ? null : widget.onBackspace,
                      child: Center(
                        child: AppIcons.backspace(
                          widget.isLockedOut
                              ? tokens.textMuted
                              : tokens.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                );
              }

              return SizedBox(
                width: 68,
                height: 56,
                child: Material(
                  color: tokens.surfaceElevated,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                    side: BorderSide(color: tokens.borderSubtle),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: widget.isLockedOut ? null : () => widget.onDigit(key),
                    child: Center(
                      child: Text(
                        key,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                          color: widget.isLockedOut
                              ? tokens.textMuted
                              : tokens.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
