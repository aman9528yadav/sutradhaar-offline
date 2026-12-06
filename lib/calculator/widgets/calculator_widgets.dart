import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/calculator_models.dart';
import '../state/calculator_controller.dart';
import '../utils/calculator_utils.dart';

class TopHeaderBar extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const TopHeaderBar({
    super.key,
    required this.controller,
    required this.palette,
  });

  Widget _iconCircleButton({
    required BuildContext context,
    required Widget icon,
    required VoidCallback onPressed,
    required String tooltip,
    required String semanticLabel,
  }) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: Material(
          color: palette.pillBg,
          shape: CircleBorder(
            side: BorderSide(color: palette.pillBorder, width: 1),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 30,
              height: 30,
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _iconCircleButton(
          context: context,
          tooltip: 'Back',
          semanticLabel: 'Back',
          onPressed: () {
            controller.triggerKeyFeedback('tap');
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              controller.showToast('Returning to Hub');
            }
          },
          icon: Icon(LucideIcons.arrowLeft, size: 15, color: palette.accentText),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: palette.swatch,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Calculator',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconCircleButton(
              context: context,
              tooltip: controller.soundEnabled ? 'Mute key sound' : 'Enable key sound',
              semanticLabel: 'Toggle Sound Feedback',
              onPressed: controller.toggleSound,
              icon: Icon(
                controller.soundEnabled ? LucideIcons.volume2 : LucideIcons.volumeX,
                size: 14,
                color: controller.soundEnabled ? palette.accentText : palette.textMuted,
              ),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: 'Customize Theme, Keypad & Feedback',
              semanticLabel: 'Customize Calculator',
              onPressed: () => controller.setCustomizeOpen(true),
              icon: Icon(LucideIcons.slidersHorizontal, size: 14, color: palette.accentText),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: controller.isDarkTheme ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              semanticLabel: 'Toggle Light or Dark Theme',
              onPressed: controller.toggleDarkTheme,
              icon: Icon(
                controller.isDarkTheme ? LucideIcons.sun : LucideIcons.moon,
                size: 14,
                color: palette.accentText,
              ),
            ),
            const SizedBox(width: 4),
            _iconCircleButton(
              context: context,
              tooltip: 'Close Calculator',
              semanticLabel: 'Close Calculator',
              onPressed: () {
                controller.triggerKeyFeedback('tap');
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  controller.showToast('Closed Calculator tool');
                }
              },
              icon: Icon(LucideIcons.x, size: 14, color: palette.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class DisplaySection extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const DisplaySection({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<DisplaySection> createState() => _DisplaySectionState();
}

class _DisplaySectionState extends State<DisplaySection> {
  Timer? _blinkTimer;
  bool _caretVisible = true;
  double _dragAccumX = 0.0;

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 525), (_) {
      if (mounted) {
        setState(() {
          _caretVisible = !_caretVisible;
        });
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final isNegBal = c.availableBalance < -0.004;
    final isProg = c.mode == CalcMode.programmer;

    return GestureDetector(
      onHorizontalDragStart: (_) {
        _dragAccumX = 0.0;
      },
      onHorizontalDragUpdate: (details) {
        _dragAccumX += details.delta.dx;
      },
      onHorizontalDragEnd: (_) {
        if (_dragAccumX < -36.0) {
          c.handleBackspace();
          c.showToast('Backspace');
        }
        _dragAccumX = 0.0;
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 4,
          right: 4,
          top: c.isCompactMode ? 6 : 12,
          bottom: c.isCompactMode ? 4 : 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isNegBal ? p.expenseSoftBg : p.pillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isNegBal ? p.expenseSoftBorder : p.pillBorder,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Bal: ${NumberFormatter.formatSignedCurrency(c.availableBalance, c.numberGrouping)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: isNegBal ? p.expenseAmountText : p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (c.hasMemory && c.mode != CalcMode.scientific) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: () => c.handleMemoryAction('MR'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.accentSoftBg,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: p.accentSoftBorder, width: 1),
                            ),
                            child: Text(
                              'M = ${NumberFormatter.formatGroupedNumber(NumberFormatter.formatNumberRaw(c.memoryValue, c.decimalPrecision), c.numberGrouping)}',
                              style: TextStyle(
                                fontSize: 10,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                                color: p.accentSoftFg,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (c.livePreview.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      final cleaned = c.livePreview.replaceFirst(RegExp(r'^=\s*'), '');
                      c.copyTextToClipboard(cleaned, 'Copied $cleaned');
                    },
                    child: Text(
                      c.livePreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: p.accentText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            if (isProg)
              GestureDetector(
                onTap: () => c.copyTextToClipboard(
                  c.mainDisplayValue,
                  'Copied ${c.mainDisplayValue}',
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    c.mainDisplayValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: c.mainDisplayValue.length > 10 ? 25.6 : 36.0,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.6,
                      height: 1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: p.textPrimary,
                    ),
                  ),
                ),
              )
            else
              GestureDetector(
                onLongPress: () => c.copyTextToClipboard(c.formula, 'Copied ${c.formula}'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: p.accentText.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: _buildCursorFormulaRow(c, p),
                      ),
                    ),
                  ],
                ),
              ),
            if (isProg) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.pillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.pillBorder, width: 1),
                ),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 4.4,
                  children: ProgBase.values.map((b) {
                    final selected = c.progBase == b;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => c.setProgBase(b),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: selected ? p.accentSoftBg : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: selected
                              ? Border.all(color: p.accentSoftBorder, width: 1)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              b.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontFamily: 'monospace',
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                color: selected ? p.accentSoftFg : p.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                c.formatInBase(c.progValue, b),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCursorFormulaRow(CalculatorController c, AccentPaletteSpec p) {
    final len = c.formula.length;
    final fontSize = c.isCompactMode
        ? (len > 12 ? 23.2 : 33.6)
        : (len > 13 ? 30.4 : 45.6);

    final children = <Widget>[];
    final effectivePos = c.effectiveCursorPos;

    children.add(
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => c.placeMobileCursor(0),
        child: const SizedBox(width: 8, height: 32),
      ),
    );

    if (effectivePos == 0) {
      children.add(_buildCaret(fontSize, p.swatch));
    }

    for (var i = 0; i < len; i++) {
      final ch = c.formula[i];
      final isOpChar = RegExp(r'[+\-×÷^()%]').hasMatch(ch);
      children.add(
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapDown: (details) {
            const width = 18.0;
            if (details.localPosition.dx < width * 0.5) {
              c.placeMobileCursor(i);
            } else {
              c.placeMobileCursor(i + 1);
            }
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isOpChar ? 1.0 : 0.0),
            child: Text(
              ch,
              style: TextStyle(
                fontSize: fontSize,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                letterSpacing: -0.6,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isOpChar ? p.accentText : p.textPrimary,
              ),
            ),
          ),
        ),
      );

      if (effectivePos == i + 1) {
        children.add(_buildCaret(fontSize, p.swatch));
      }
    }

    children.add(
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => c.placeMobileCursor(len),
        child: const SizedBox(width: 8, height: 32),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  Widget _buildCaret(double fontSize, Color color) {
    return Container(
      width: 2.5,
      height: fontSize * 0.95,
      margin: const EdgeInsets.symmetric(horizontal: 1.0),
      decoration: BoxDecoration(
        color: _caretVisible ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class ModeSelectorBar extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ModeSelectorBar({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final modes = [
      (CalcMode.standard, 'Standard', LucideIcons.calculator),
      (CalcMode.scientific, 'Scientific', LucideIcons.zap),
      (CalcMode.programmer, 'Programmer', LucideIcons.cpu),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.pillBorder, width: 1),
      ),
      child: Row(
        children: modes.map((entry) {
          final calcMode = entry.$1;
          final label = entry.$2;
          final iconData = entry.$3;
          final active = controller.mode == calcMode;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: active ? palette.primaryBtnBg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                elevation: active ? 1 : 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => controller.setMode(calcMode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          iconData,
                          size: 13,
                          color: active ? palette.primaryBtnFg : palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active ? palette.primaryBtnFg : palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class StandardToolsSection extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const StandardToolsSection({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final isAddGst = c.gstMode == GstMode.add;

    final memButtons = [
      ('MC', 'MC', !c.hasMemory),
      ('MR', 'MR', !c.hasMemory),
      ('M+', 'M+', false),
      ('M-', 'M−', false),
      ('ANS', 'Ans', false),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: c.toggleGstMode,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.opBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.opBorder, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.percent, size: 10, color: p.opText),
                    const SizedBox(width: 3),
                    Text(
                      isAddGst ? '+GST' : '−GST',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: p.opText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...kGstRates.map((rate) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => c.handleApplyGst(rate),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          isAddGst ? '+$rate%' : '−$rate%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w500,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(width: 4),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: c.toggleSplitPopover,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.splitPopoverOpen ? p.primaryBtnBg : p.opBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: c.splitPopoverOpen ? Colors.transparent : p.opBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.split,
                      size: 10,
                      color: c.splitPopoverOpen ? p.primaryBtnFg : p.opText,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Split',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: c.splitPopoverOpen ? p.primaryBtnFg : p.opText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (c.splitPopoverOpen) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: p.menuBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.pillBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Split ÷',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: p.textSecondary,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: kSplitWays.map((ways) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => c.handleQuickSplit(ways),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.pillBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.pillBorder, width: 1),
                          ),
                          child: Text(
                            '$ways',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        Row(
          children: List.generate(memButtons.length, (idx) {
            final item = memButtons[idx];
            final action = item.$1;
            final label = item.$2;
            final disabled = item.$3;
            final isAns = action == 'ANS';

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: idx == 0 ? 0 : 4),
                child: Opacity(
                  opacity: disabled ? 0.4 : 1.0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: disabled ? null : () => c.handleMemoryAction(action),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: isAns ? p.opText : p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class ScientificKeypad extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ScientificKeypad({
    super.key,
    required this.controller,
    required this.palette,
  });

  Widget _sciKey({
    required String label,
    required VoidCallback onTap,
    required Color bg,
    required Color border,
    required Color fg,
    bool bold = false,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border, width: 1),
              ),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                    color: fg,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _sciKey(
                label: c.angleUnit == AngleUnit.deg ? 'DEG' : 'RAD',
                onTap: c.toggleAngleUnit,
                bg: p.opBg,
                border: p.opBorder,
                fg: p.opText,
                bold: true,
              ),
              _sciKey(
                label: 'sin',
                onTap: () => c.handleScientificOp('sin'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'cos',
                onTap: () => c.handleScientificOp('cos'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'tan',
                onTap: () => c.handleScientificOp('tan'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: '√x',
                onTap: () => c.handleScientificOp('sqrt'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _sciKey(
                label: 'log',
                onTap: () => c.handleScientificOp('log'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'ln',
                onTap: () => c.handleScientificOp('ln'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'x²',
                onTap: () => c.handleScientificOp('sq'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'xʸ',
                onTap: () => c.handleOperator('^'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: '1/x',
                onTap: c.handleReciprocal,
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _sciKey(
                label: '(',
                onTap: () => c.handleParenthesis('('),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: ')',
                onTap: () => c.handleParenthesis(')'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.textPrimary,
              ),
              _sciKey(
                label: 'n!',
                onTap: () => c.handleScientificOp('fact'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'π',
                onTap: () => c.handleScientificOp('pi'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
              _sciKey(
                label: 'e',
                onTap: () => c.handleScientificOp('e'),
                bg: p.pillBg,
                border: p.pillBorder,
                fg: p.opText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProgrammerKeypad extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const ProgrammerKeypad({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final bitwiseOps = [
      ('&', 'AND'),
      ('|', 'OR'),
      ('^', 'XOR'),
      ('<<', 'LSH'),
      ('>>', 'RSH'),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ...bitwiseOps.map((bOp) {
                final op = bOp.$1;
                final label = bOp.$2;
                final isPending = c.progPendingOp == op;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => c.handleOperator(op),
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: isPending ? p.primaryBtnBg : p.pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPending ? Colors.transparent : p.pillBorder,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: isPending ? p.primaryBtnFg : p.opText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: c.handleProgrammerNot,
                    child: Container(
                      height: 28,
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.pillBorder, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          'NOT',
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: p.opText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (c.progBase == ProgBase.hex) ...[
            const SizedBox(height: 4),
            Row(
              children: ['A', 'B', 'C', 'D', 'E', 'F'].map((hexChar) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => c.handleDigitInput(hexChar),
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.opBorder, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            hexChar,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.opText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class MainKeypadGrid extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const MainKeypadGrid({
    super.key,
    required this.controller,
    required this.palette,
  });

  BorderRadius _shapeRadius() {
    switch (controller.keyShape) {
      case KeyShape.pill:
        return BorderRadius.circular(999);
      case KeyShape.sharp:
        return BorderRadius.circular(8);
      case KeyShape.squircle:
        return BorderRadius.circular(16);
    }
  }

  double _keyHeight() {
    if (controller.isCompactMode) {
      return controller.keyDensity == KeyDensity.compact ? 36.0 : 40.0;
    }
    return controller.keyDensity == KeyDensity.compact ? 44.0 : 56.0;
  }

  Widget _buildKey({
    required String? label,
    Widget? childWidget,
    required Color bg,
    required Color border,
    required Color fg,
    required double fontSize,
    required FontWeight fontWeight,
    required String tooltip,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    bool isPrimary = false,
  }) {
    final radius = _shapeRadius();
    final height = _keyHeight();

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        borderRadius: radius,
        elevation: isPrimary ? 1 : 0,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: border, width: 1),
            ),
            child: Center(
              child: childWidget ??
                  Text(
                    label ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontFamily: 'monospace',
                      fontWeight: fontWeight,
                      color: fg,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowOf(List<Widget> cells, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
      child: Row(
        children: List.generate(cells.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: cells[i],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;

    Widget digitBtn(String d) => _buildKey(
          label: d,
          bg: p.digitBg,
          border: p.pillBorder,
          fg: p.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          tooltip: 'Digit $d',
          onTap: () => c.handleDigitInput(d),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _rowOf([
          _buildKey(
            label: 'AC',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            tooltip: 'Tap to clear, long-press to copy',
            onTap: c.handleClearAll,
            onLongPress: () => c.copyTextToClipboard(
              c.formula,
              'Copied ${c.mainDisplayValue}',
            ),
          ),
          _buildKey(
            label: '%',
            bg: p.pillBg,
            border: p.pillBorder,
            fg: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            tooltip: 'Tap for %, long-press for ±',
            onTap: c.handlePercent,
            onLongPress: c.handleSignToggle,
          ),
          _buildKey(
            label: null,
            childWidget: Icon(LucideIcons.delete, size: 16, color: p.textPrimary),
            bg: p.pillBg,
            border: p.pillBorder,
            fg: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            tooltip: 'Backspace',
            onTap: c.handleBackspace,
          ),
          _buildKey(
            label: '÷',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Divide',
            onTap: () => c.handleOperator('÷'),
          ),
        ]),
        _rowOf([
          digitBtn('7'),
          digitBtn('8'),
          digitBtn('9'),
          _buildKey(
            label: '×',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Multiply',
            onTap: () => c.handleOperator('×'),
          ),
        ]),
        _rowOf([
          digitBtn('4'),
          digitBtn('5'),
          digitBtn('6'),
          _buildKey(
            label: '−',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Subtract',
            onTap: () => c.handleOperator('-'),
          ),
        ]),
        _rowOf([
          digitBtn('1'),
          digitBtn('2'),
          digitBtn('3'),
          _buildKey(
            label: '+',
            bg: p.opBg,
            border: p.opBorder,
            fg: p.opText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            tooltip: 'Add',
            onTap: () => c.handleOperator('+'),
          ),
        ]),
        _rowOf(
          [
            _buildKey(
              label: '±',
              bg: p.digitBg,
              border: p.pillBorder,
              fg: p.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              tooltip: 'Toggle positive / negative sign',
              onTap: c.handleSignToggle,
            ),
            digitBtn('0'),
            _buildKey(
              label: '.',
              bg: p.digitBg,
              border: p.pillBorder,
              fg: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              tooltip: 'Decimal point',
              onTap: () => c.handleDigitInput('.'),
            ),
            _buildKey(
              label: '=',
              bg: p.primaryBtnBg,
              border: Colors.transparent,
              fg: p.primaryBtnFg,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              tooltip: 'Tap for result, long-press to copy',
              onTap: c.handleEquals,
              onLongPress: () => c.copyTextToClipboard(
                c.formula,
                'Copied ${c.mainDisplayValue}',
              ),
              isPrimary: true,
            ),
          ],
          isLast: true,
        ),
      ],
    );
  }
}

class CustomizeSheet extends StatelessWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const CustomizeSheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final swatches = ThemePalettes.swatches();

    return Container(
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.pillBorder, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.palette, size: 16, color: p.accentText),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customize',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              'Themes, keypad layout, formatting & feedback',
                              style: TextStyle(
                                fontSize: 11,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        c.setCustomizeOpen(false);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'COLOR PALETTE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(swatches.length, (i) {
                  final pal = swatches[i];
                  final selected = c.accentId == pal.id;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => c.setAccentId(pal.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            color: selected ? p.menuItemActiveBg : p.pillBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected ? p.menuItemActiveBorder : p.pillBorder,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: pal.swatch,
                                  shape: BoxShape.circle,
                                ),
                                child: selected
                                    ? const Icon(LucideIcons.check, size: 12, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                pal.label.split(' ').first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? p.menuItemActiveFg : p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _togglePill(
                      label: 'Click Audio',
                      enabled: c.soundEnabled,
                      onTap: c.toggleSound,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _togglePill(
                      label: 'Haptics',
                      enabled: c.hapticEnabled,
                      onTap: c.toggleHaptics,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KEYCAP SHAPE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (KeyShape.squircle, 'Soft'),
                          (KeyShape.pill, 'Pill'),
                          (KeyShape.sharp, 'Sharp'),
                        ], c.keyShape, c.setKeyShape),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KEYPAD DENSITY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (KeyDensity.compact, 'Compact'),
                          (KeyDensity.spacious, 'Spacious'),
                        ], c.keyDensity, c.setKeyDensity),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NUMBER FORMAT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox([
                          (NumberGrouping.indian, '1,23,456'),
                          (NumberGrouping.international, '123,456'),
                        ], c.numberGrouping, c.setNumberGrouping, mono: true),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DECIMALS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _segmentedBox(
                          kDecimalOptions.map((d) => (d, d)).toList(),
                          c.decimalPrecision,
                          c.setDecimalPrecision,
                          mono: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Material(
                color: p.primaryBtnBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    c.setCustomizeOpen(false);
                    Navigator.of(context).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: p.primaryBtnFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _togglePill({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.pillBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.pillBorder, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: palette.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: enabled ? palette.primaryBtnBg : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                enabled ? 'On' : 'Off',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: enabled ? palette.primaryBtnFg : palette.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentedBox<T>(
    List<(T, String)> options,
    T currentValue,
    void Function(T) onSelect, {
    bool mono = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.pillBorder, width: 1),
      ),
      child: Row(
        children: options.map((opt) {
          final val = opt.$1;
          final title = opt.$2;
          final active = currentValue == val;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelect(val),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                decoration: BoxDecoration(
                  color: active ? palette.primaryBtnBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: mono ? 'monospace' : null,
                      fontWeight: FontWeight.w600,
                      color: active ? palette.primaryBtnFg : palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class HistorySheet extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const HistorySheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<HistorySheet> {
  late final TextEditingController _searchCtrl;
  late final FocusNode _searchFocus;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.historySearch);
    _searchFocus = FocusNode()
      ..addListener(() {
        if (mounted) {
          setState(() => _focused = _searchFocus.hasFocus);
        }
      });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final items = c.filteredHistory;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.pillBorder, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.history, size: 16, color: p.accentText),
                        const SizedBox(width: 8),
                        Text(
                          'Calculation History',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.accentSoftBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${c.historyItems.length}',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: p.accentSoftFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (c.historyItems.isNotEmpty) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: c.clearAllHistory,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: p.pillBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.pillBorder, width: 1),
                              ),
                              child: Icon(LucideIcons.rotateCcw, size: 14, color: p.textSecondary),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            c.setHistoryOpen(false);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: p.pillBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                onChanged: c.setHistorySearch,
                style: TextStyle(fontSize: 12, color: p.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search expression, result, or badge...',
                  hintStyle: TextStyle(fontSize: 12, color: p.inputHint),
                  filled: true,
                  fillColor: p.inputBg,
                  prefixIcon: Icon(
                    LucideIcons.search,
                    size: 15,
                    color: _focused ? p.opText : p.textMuted,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(LucideIcons.x, size: 14, color: p.textMuted),
                          onPressed: () {
                            _searchCtrl.clear();
                            c.clearHistorySearch();
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.inputBorder, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.focusBorder, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'No calculation history yet.',
                          style: TextStyle(fontSize: 14, color: p.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.pinned ? p.opBg : p.pillBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: item.pinned ? p.opBorder : p.pillBorder,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => c.insertHistoryResult(item.result),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.expression,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontFamily: 'monospace',
                                                  color: p.textSecondary,
                                                ),
                                              ),
                                            ),
                                            if (item.tag.isNotEmpty) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: p.accentSoftBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  item.tag,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontFamily: 'monospace',
                                                    fontWeight: FontWeight.w600,
                                                    color: p.accentSoftFg,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          NumberFormatter.formatGroupedNumber(
                                            item.result,
                                            c.numberGrouping,
                                          ),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w600,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.timestamp,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontFamily: 'monospace',
                                            color: p.accentText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _actionIconBtn(
                                  icon: LucideIcons.pin,
                                  color: item.pinned ? p.accentText : p.textMuted,
                                  tooltip: item.pinned ? 'Unpin formula' : 'Pin formula to top',
                                  onTap: () => c.togglePinHistoryItem(item.id),
                                ),
                                const SizedBox(width: 4),
                                _actionIconBtn(
                                  icon: LucideIcons.copy,
                                  color: p.textSecondary,
                                  tooltip: 'Copy calculation',
                                  onTap: () => c.copyTextToClipboard(
                                    '${item.expression} = ${item.result}',
                                    'Copied calculation',
                                  ),
                                ),
                                const SizedBox(width: 4),
                                _actionIconBtn(
                                  icon: LucideIcons.trash2,
                                  color: const Color(0xFFEF4444),
                                  tooltip: 'Delete history entry',
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    c.deleteHistoryItem(item.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionIconBtn({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final p = widget.palette;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.frameBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.pillBorder, width: 1),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}

class AddBudgetSheet extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const AddBudgetSheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<AddBudgetSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _tagCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _inlineCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _amountCtrl = TextEditingController(text: c.txAmount);
    _descCtrl = TextEditingController(text: c.txDescription);
    _tagCtrl = TextEditingController(text: c.txTag);
    _dateCtrl = TextEditingController(text: c.txDate);
    _inlineCtrl = TextEditingController(text: c.inlineNewLabel);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _tagCtrl.dispose();
    _dateCtrl.dispose();
    _inlineCtrl.dispose();
    super.dispose();
  }

  void _syncAmountController(String nextVal) {
    if (_amountCtrl.text != nextVal) {
      _amountCtrl.text = nextVal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final isExpense = c.txType == TransactionType.expense;
    final isBalNeg = c.availableBalance < -0.004;
    final isProjNeg = c.projectedBalanceAfter < -0.004;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: p.frameBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: p.frameBorder, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add to Budget',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        'Balance starts at ₹0.00 (supports negative)',
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      c.closeBudgetModal();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p.pillBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(LucideIcons.x, size: 16, color: p.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isProjNeg ? p.expenseSoftBg : p.pillBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isProjNeg ? p.expenseSoftBorder : p.pillBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AVAILABLE BALANCE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormatter.formatSignedCurrency(
                            c.availableBalance,
                            c.numberGrouping,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isBalNeg
                                ? p.expenseAmountText
                                : (c.availableBalance > 0.004
                                    ? p.accentText
                                    : p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'BALANCE AFTER TX',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          NumberFormatter.formatSignedCurrency(
                            c.projectedBalanceAfter,
                            c.numberGrouping,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isProjNeg
                                ? p.expenseAmountText
                                : (c.projectedBalanceAfter > 0.004
                                    ? p.accentText
                                    : p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.pillBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.pillBorder, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setTxType(TransactionType.expense),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isExpense ? p.expenseActiveBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.arrowUpRight,
                                size: 15,
                                color: isExpense ? p.expenseActiveFg : p.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Expense (−)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isExpense ? p.expenseActiveFg : p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setTxType(TransactionType.income),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !isExpense ? p.primaryBtnBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.arrowDownLeft,
                                size: 15,
                                color: !isExpense ? p.primaryBtnFg : p.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Income (+)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: !isExpense ? p.primaryBtnFg : p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isExpense ? p.expenseSoftBg : p.incomeSoftBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isExpense ? p.expenseSoftBorder : p.incomeSoftBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      isExpense ? '−₹' : '+₹',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isExpense ? p.expenseAmountText : p.accentText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: c.setTxAmount,
                        style: TextStyle(
                          fontSize: 28,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isExpense ? p.expenseAmountText : p.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            c.stepBudgetAmount(10);
                            _syncAmountController(c.txAmount);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: p.frameBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.pillBorder, width: 1),
                            ),
                            child: Icon(LucideIcons.chevronUp, size: 14, color: p.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () {
                            c.stepBudgetAmount(-10);
                            _syncAmountController(c.txAmount);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: p.frameBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.pillBorder, width: 1),
                            ),
                            child: Icon(LucideIcons.chevronDown, size: 14, color: p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DESCRIPTION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _descCtrl,
                          onChanged: c.setTxDescription,
                          style: TextStyle(fontSize: 13, color: p.textPrimary),
                          decoration: _inputDecoration('What is this for?'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.tag, size: 11, color: p.accentText),
                            const SizedBox(width: 4),
                            Text(
                              'TAG',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tagCtrl,
                          onChanged: c.setTxTag,
                          style: TextStyle(fontSize: 13, color: p.textPrimary),
                          decoration: _inputDecoration('shared'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _dropdownField(
                      label: 'CATEGORY',
                      value: c.txCategory,
                      isOpen: c.openSelectField == 'category',
                      onToggle: () => c.toggleSelectField('category'),
                      options: c.customCategories,
                      onSelect: c.setTxCategory,
                      addNewLabel: '+ New Category',
                      onAddNew: () {
                        _inlineCtrl.clear();
                        c.startInlineAdd('category');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdownField(
                      label: 'ACCOUNT',
                      value: c.txAccount,
                      isOpen: c.openSelectField == 'account',
                      onToggle: () => c.toggleSelectField('account'),
                      options: c.customAccounts,
                      onSelect: c.setTxAccount,
                      addNewLabel: '+ New Account',
                      onAddNew: () {
                        _inlineCtrl.clear();
                        c.startInlineAdd('account');
                      },
                    ),
                  ),
                ],
              ),
              if (c.addingInlineType != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.pillBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.pillBorder, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inlineCtrl,
                          autofocus: true,
                          onChanged: c.setInlineNewLabel,
                          style: TextStyle(fontSize: 12, color: p.textPrimary),
                          decoration: _inputDecoration(
                            'Enter new ${c.addingInlineType} name...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: c.saveInlineCustomItem,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.primaryBtnBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.primaryBtnFg,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: c.cancelInlineAdd,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(LucideIcons.x, size: 14, color: p.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.calendar, size: 11, color: p.accentText),
                            const SizedBox(width: 4),
                            Text(
                              'DATE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.7,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _dateCtrl,
                          readOnly: true,
                          onTap: () async {
                            final initial =
                                DateTime.tryParse(_dateCtrl.text) ?? DateTime.now();
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: initial,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              final formatted =
                                  '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              _dateCtrl.text = formatted;
                              c.setTxDate(formatted);
                            }
                          },
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: p.textPrimary,
                          ),
                          decoration: _inputDecoration('YYYY-MM-DD'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdownField(
                      label: 'REPEAT',
                      icon: LucideIcons.repeat,
                      value: c.txRepeat,
                      isOpen: c.openSelectField == 'repeat',
                      onToggle: () => c.toggleSelectField('repeat'),
                      options: kRepeatOptions,
                      onSelect: c.setTxRepeat,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                      FocusScope.of(context).unfocus();
                      c.closeBudgetModal();
                      Navigator.of(context).pop();
                    },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: p.pillBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.pillBorder, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        c.handleAddTransaction();
                        if (!c.budgetModalOpen && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isExpense ? p.expenseActiveBg : p.primaryBtnBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.check,
                              size: 16,
                              color: isExpense ? p.expenseActiveFg : p.primaryBtnFg,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Add Transaction',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isExpense ? p.expenseActiveFg : p.primaryBtnFg,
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
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    final p = widget.palette;
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: p.inputHint),
      filled: true,
      fillColor: p.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.inputBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.focusBorder, width: 1.5),
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    IconData? icon,
    required String value,
    required bool isOpen,
    required VoidCallback onToggle,
    required List<String> options,
    required void Function(String) onSelect,
    String? addNewLabel,
    VoidCallback? onAddNew,
  }) {
    final p = widget.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 11, color: p.accentText),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                  color: isOpen ? p.accentText : p.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (isOpen) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 190),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.menuBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.pillBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...options.map((opt) {
                    final selected = value == opt;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(opt),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: selected ? p.menuItemActiveBg : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: selected
                              ? Border.all(color: p.menuItemActiveBorder, width: 1)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                opt,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? p.menuItemActiveFg : p.menuItemIdleFg,
                                ),
                              ),
                            ),
                            if (selected)
                              Icon(LucideIcons.check, size: 14, color: p.accentText),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (addNewLabel != null && onAddNew != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onAddNew,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 8, left: 10, right: 10, bottom: 6),
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: p.pillBorder, width: 1)),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.plus, size: 14, color: p.accentText),
                            const SizedBox(width: 6),
                            Text(
                              addNewLabel.replaceFirst('+ ', ''),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.accentText,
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
        ],
      ],
    );
  }
}
