import 'package:flutter/material.dart';
import '../models/credential.dart';
import '../services/feedback_service.dart';
import '../state/vault_controller.dart';
import '../theme/vault_tokens.dart';
import '../widgets/credential_form_sheet.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/vault_icon.dart';

class GeneratorAuditorScreen extends StatelessWidget {
  final VaultController controller;

  const GeneratorAuditorScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final ctrl = controller;
    final strength = ctrl.generatedStrength;
    final health = ctrl.vaultHealth;

    Color pillBg;
    Color pillFg;
    Color pillBorder;
    Color barActiveColor;

    switch (strength.tier) {
      case StrengthTier.strong:
        pillBg = tokens.successBg;
        pillFg = tokens.successText;
        pillBorder = tokens.successBorder;
        barActiveColor = tokens.successBar;
        break;
      case StrengthTier.fair:
        pillBg = tokens.warningBg;
        pillFg = tokens.warningText;
        pillBorder = tokens.warningBorder;
        barActiveColor = tokens.warningBar;
        break;
      case StrengthTier.weak:
        pillBg = tokens.dangerBg;
        pillFg = tokens.dangerText;
        pillBorder = tokens.dangerBorder;
        barActiveColor = tokens.dangerBar;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      VaultIcon(name: 'sparkles', size: 14, color: tokens.accentDark),
                      const SizedBox(width: 6),
                      Text(
                        'SECRET GENERATOR',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: tokens.accentDark,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: pillBorder, width: 1),
                    ),
                    child: Text(
                      '${strength.label} (${strength.score}%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: pillFg,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: tokens.surfaceHover,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.border, width: 1),
                ),
                child: Row(
                  children: [
                    _ModeTab(
                      label: 'Characters',
                      active: ctrl.genMode == GeneratorMode.chars,
                      onTap: () => ctrl.switchGeneratorMode(GeneratorMode.chars),
                    ),
                    _ModeTab(
                      label: 'Passphrase',
                      active: ctrl.genMode == GeneratorMode.passphrase,
                      onTap: () => ctrl.switchGeneratorMode(GeneratorMode.passphrase),
                    ),
                    _ModeTab(
                      label: '4-Digit PIN',
                      active: ctrl.genMode == GeneratorMode.pin,
                      onTap: () => ctrl.switchGeneratorMode(GeneratorMode.pin),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.border, width: 1),
                ),
                child: SelectableText(
                  ctrl.generatedPassword,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: tokens.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: List.generate(4, (idx) {
                  final bool isFilled = (idx + 1) <= strength.bars;
                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      height: 6,
                      margin: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: isFilled ? barActiveColor : tokens.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: PressableScale(
                      onTap: () => ctrl.regenerateSecret(haptic: true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: tokens.surfaceHover,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            VaultIcon(name: 'refreshCw', size: 14, color: tokens.accent),
                            const SizedBox(width: 6),
                            Text(
                              'Regenerate',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PressableScale(
                      onTap: () => ctrl.copyToClipboard(
                        ctrl.generatedPassword,
                        'generated secret',
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: tokens.accent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            VaultIcon(name: 'copy', size: 14, color: tokens.onAccent),
                            const SizedBox(width: 6),
                            Text(
                              'Copy',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.onAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              PressableScale(
                onTap: () {
                  FeedbackService.lightTap();
                  CredentialFormSheet.show(
                    context,
                    controller: ctrl,
                    prefilledPassword: ctrl.generatedPassword,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: tokens.accentSoft.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tokens.accentBorder, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Use in New Account',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.accentDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        if (ctrl.genMode == GeneratorMode.chars)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Length (Min 4 – Max 32)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        PressableScale(
                          onTap: ctrl.genLength <= 4
                              ? null
                              : () => ctrl.stepGeneratorLength(-1),
                          pressedScale: 0.90,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: tokens.surfaceHover,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '-',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ctrl.genLength <= 4
                                    ? tokens.textMuted.withValues(alpha: 0.4)
                                    : tokens.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tokens.accentSoft,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: tokens.accentBorder, width: 1),
                          ),
                          child: Text(
                            '${ctrl.genLength} chars',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: tokens.accentDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        PressableScale(
                          onTap: ctrl.genLength >= 32
                              ? null
                              : () => ctrl.stepGeneratorLength(1),
                          pressedScale: 0.90,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: tokens.surfaceHover,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '+',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ctrl.genLength >= 32
                                    ? tokens.textMuted.withValues(alpha: 0.4)
                                    : tokens.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: tokens.accent,
                    inactiveTrackColor: tokens.border,
                    thumbColor: tokens.accent,
                    overlayColor: tokens.accent.withValues(alpha: 0.14),
                  ),
                  child: Slider(
                    min: 4,
                    max: 32,
                    divisions: 28,
                    value: ctrl.genLength.toDouble(),
                    onChanged: (val) => ctrl.setGeneratorLength(val.round()),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('4 (Min)', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: tokens.textMuted)),
                    Text('12', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: tokens.textMuted)),
                    Text('20', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: tokens.textMuted)),
                    Text('32', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: tokens.textMuted)),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.1,
                  children: [
                    _OptionToggleTile(
                      label: 'Uppercase (A-Z)',
                      checked: ctrl.optUppercase,
                      onTap: () => ctrl.toggleCharOption('uppercase'),
                    ),
                    _OptionToggleTile(
                      label: 'Lowercase (a-z)',
                      checked: ctrl.optLowercase,
                      onTap: () => ctrl.toggleCharOption('lowercase'),
                    ),
                    _OptionToggleTile(
                      label: 'Numbers (0-9)',
                      checked: ctrl.optNumbers,
                      onTap: () => ctrl.toggleCharOption('numbers'),
                    ),
                    _OptionToggleTile(
                      label: 'Symbols (!@#)',
                      checked: ctrl.optSymbols,
                      onTap: () => ctrl.toggleCharOption('symbols'),
                    ),
                  ],
                ),
              ],
            ),
          )
        else if (ctrl.genMode == GeneratorMode.passphrase)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Word Count (3 – 6 words)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: tokens.accentSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: tokens.accentBorder, width: 1),
                      ),
                      child: Text(
                        '${ctrl.wordCount} words',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: tokens.accentDark,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: tokens.accent,
                    inactiveTrackColor: tokens.border,
                    thumbColor: tokens.accent,
                    overlayColor: tokens.accent.withValues(alpha: 0.14),
                  ),
                  child: Slider(
                    min: 3,
                    max: 6,
                    divisions: 3,
                    value: ctrl.wordCount.toDouble(),
                    onChanged: (val) => ctrl.setWordCount(val.round()),
                  ),
                ),
                const SizedBox(height: 6),
                _OptionToggleTile(
                  label: 'Append 2-digit number suffix',
                  checked: ctrl.includePhraseNumber,
                  onTap: ctrl.toggleIncludePhraseNumber,
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.successBg.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.successBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '4-Digit Numeric PIN Mode',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.successText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Generates a cryptographically random 4-digit code ideal for device passcodes, bank cards, and quick-unlock vaults.',
                  style: TextStyle(
                    fontSize: 11,
                    color: tokens.successText,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VaultIcon(name: 'shieldCheck', size: 15, color: tokens.successText),
                          const SizedBox(width: 6),
                          Text(
                            'Vault Health Audit',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap any metric below to inspect & fix items',
                        style: TextStyle(fontSize: 11, color: tokens.textMuted),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${health.healthScore}%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: tokens.accentDark,
                        ),
                      ),
                      Text(
                        health.statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AuditMetricButton(
                      iconName: 'shieldAlert',
                      count: health.weakCount,
                      label: 'Weak →',
                      bgColor: tokens.dangerBg,
                      borderColor: tokens.dangerBorder,
                      fgColor: tokens.dangerText,
                      onTap: () => ctrl.applyAuditDrillDown(
                        AuditFilterType.weak,
                        'Weak Passwords',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AuditMetricButton(
                      iconName: 'alertTriangle',
                      count: health.shortOrPinCount,
                      label: 'Short / PIN →',
                      bgColor: tokens.warningBg,
                      borderColor: tokens.warningBorder,
                      fgColor: tokens.warningText,
                      onTap: () => ctrl.applyAuditDrillDown(
                        AuditFilterType.shortOrPin,
                        'Short / PIN Items',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AuditMetricButton(
                      iconName: 'keyRound',
                      count: health.reusedCount,
                      label: 'Reused →',
                      bgColor: tokens.accentSoft,
                      borderColor: tokens.accentBorder,
                      fgColor: tokens.accentDark,
                      onTap: () => ctrl.applyAuditDrillDown(
                        AuditFilterType.reused,
                        'Reused Passwords',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.96,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? tokens.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: active
                ? Border.all(color: tokens.border.withValues(alpha: 0.85), width: 1)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active ? tokens.accentDark : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionToggleTile extends StatelessWidget {
  final String label;
  final bool checked;
  final VoidCallback onTap;

  const _OptionToggleTile({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    return PressableScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: checked ? tokens.accentSoft : tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: checked ? tokens.accentBorder : tokens.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: checked ? tokens.textPrimary : tokens.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: checked ? tokens.accent : tokens.border,
                borderRadius: BorderRadius.circular(5),
              ),
              alignment: Alignment.center,
              child: checked
                  ? Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tokens.onAccent,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuditMetricButton extends StatelessWidget {
  final String iconName;
  final int count;
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color fgColor;
  final VoidCallback onTap;

  const _AuditMetricButton({
    required this.iconName,
    required this.count,
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.fgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    return PressableScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor.withValues(alpha: 0.85), width: 1),
        ),
        child: Column(
          children: [
            VaultIcon(name: iconName, size: 16, color: fgColor),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
