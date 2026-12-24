import 'package:flutter/material.dart';
import '../models/credential.dart';
import '../services/security_engine.dart';
import '../theme/vault_tokens.dart';
import 'category_badge.dart';
import 'pressable_scale.dart';
import 'vault_icon.dart';

class CredentialCard extends StatefulWidget {
  final Credential credential;
  final bool isRevealed;
  final bool isReused;
  final bool showFixNow;
  final String? totpCode;
  final int totpRemaining;
  final VoidCallback onToggleFavorite;
  final VoidCallback onEdit;
  final VoidCallback onCopyUser;
  final VoidCallback onCopyPassword;
  final VoidCallback onToggleReveal;
  final VoidCallback? onCopyTotp;

  const CredentialCard({
    super.key,
    required this.credential,
    required this.isRevealed,
    required this.isReused,
    required this.showFixNow,
    required this.totpCode,
    required this.totpRemaining,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onCopyUser,
    required this.onCopyPassword,
    required this.onToggleReveal,
    this.onCopyTotp,
  });

  @override
  State<CredentialCard> createState() => _CredentialCardState();
}

class _CredentialCardState extends State<CredentialCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final strength = SecurityEngine.evaluatePasswordStrength(widget.credential.password);

    Color badgeBg;
    Color badgeFg;
    Color badgeBorder;
    switch (strength.tier) {
      case StrengthTier.strong:
        badgeBg = tokens.successBg;
        badgeFg = tokens.successText;
        badgeBorder = tokens.successBorder;
        break;
      case StrengthTier.fair:
        badgeBg = tokens.warningBg;
        badgeFg = tokens.warningText;
        badgeBorder = tokens.warningBorder;
        break;
      case StrengthTier.weak:
        badgeBg = tokens.dangerBg;
        badgeFg = tokens.dangerText;
        badgeBorder = tokens.dangerBorder;
        break;
    }

    final String? code = widget.totpCode;
    final bool isLowTime = widget.totpRemaining <= 6;
    final String formattedCode = (code != null && code.length == 6)
        ? '${code.substring(0, 3)} ${code.substring(3)}'
        : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: tokens.textPrimary.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryBadge(category: widget.credential.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.credential.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: tokens.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tokens.surfaceHover,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.credential.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        if (widget.isReused)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: tokens.dangerBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: tokens.dangerBorder, width: 1),
                            ),
                            child: Text(
                              'Reused',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: tokens.dangerText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.credential.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PressableScale(
                    onTap: widget.onToggleFavorite,
                    pressedScale: 0.90,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: VaultIcon(
                        name: 'star',
                        size: 16,
                        color: widget.credential.isFavorite
                            ? tokens.starFill
                            : tokens.textMuted,
                      ),
                    ),
                  ),
                  PressableScale(
                    onTap: widget.onEdit,
                    pressedScale: 0.90,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: VaultIcon(
                        name: 'edit3',
                        size: 16,
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.border, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    widget.isRevealed
                        ? widget.credential.password
                        : '••••••••••••',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.showFixNow) ...[
                  PressableScale(
                    onTap: widget.onEdit,
                    pressedScale: 0.94,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tokens.accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Fix Now',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: tokens.onAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: badgeBorder, width: 1),
                  ),
                  child: Text(
                    strength.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (code != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: tokens.accentSoft.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.accentBorder, width: 1),
              ),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final double opacity = (!isLowTime || reduceMotion)
                          ? 1.0
                          : (0.35 + (_pulseController.value * 0.65));
                      return Opacity(opacity: opacity, child: child);
                    },
                    child: VaultIcon(
                      name: 'timer',
                      size: 14,
                      color: isLowTime ? tokens.dangerBar : tokens.accent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '2FA CODE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: tokens.accentDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formattedCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.totpRemaining}s',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isLowTime ? tokens.dangerBar : tokens.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressableScale(
                    onTap: widget.onCopyTotp,
                    pressedScale: 0.94,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: tokens.accentBorder, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VaultIcon(
                            name: 'copy',
                            size: 10,
                            color: tokens.accentDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '2FA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: tokens.accentDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: PressableScale(
                  onTap: widget.onCopyUser,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      color: tokens.surfaceHover,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VaultIcon(name: 'copy', size: 13, color: tokens.accent),
                        const SizedBox(width: 5),
                        Text(
                          'User',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: PressableScale(
                  onTap: widget.onCopyPassword,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      color: tokens.accentSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.accentBorder, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VaultIcon(name: 'copy', size: 13, color: tokens.accent),
                        const SizedBox(width: 5),
                        Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.accentDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: PressableScale(
                  onTap: widget.onToggleReveal,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      color: tokens.surfaceHover,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VaultIcon(
                          name: widget.isRevealed ? 'eyeOff' : 'eye',
                          size: 13,
                          color: tokens.textMuted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          widget.isRevealed ? 'Hide' : 'Reveal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
