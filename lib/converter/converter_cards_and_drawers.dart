// Part 4/6: converter_cards_and_drawers.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme_and_primitives.dart';
import 'units_data_and_state.dart';

// ============================================================================
// 1. SINGLE MODE CONVERTER (FROM CARD, ANIMATED SWAP BUTTON, TO CARD)
// ============================================================================

class SingleConverterSection extends StatefulWidget {
  final ConverterController controller;
  final void Function(String target) onOpenUnitModal;

  const SingleConverterSection({
    super.key,
    required this.controller,
    required this.onOpenUnitModal,
  });

  @override
  State<SingleConverterSection> createState() => _SingleConverterSectionState();
}

class _SingleConverterSectionState extends State<SingleConverterSection> {
  late final TextEditingController _fromTextController;
  late final TextEditingController _toTextController;
  late final TextEditingController _compMajorController;
  late final TextEditingController _compMinorController;
  late final TextEditingController _rateEditController;

  String? _editingRateUnitId;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _fromTextController = TextEditingController(text: c.displayFromStr);
    _toTextController = TextEditingController(text: c.displayToStr);
    _compMajorController = TextEditingController(text: c.compMajor);
    _compMinorController = TextEditingController(text: c.compMinor);
    _rateEditController = TextEditingController();
  }

  @override
  void dispose() {
    _fromTextController.dispose();
    _toTextController.dispose();
    _compMajorController.dispose();
    _compMinorController.dispose();
    _rateEditController.dispose();
    super.dispose();
  }

  void _syncTextControllers(ConverterController c) {
    final String nextFrom = c.displayFromStr;
    if (_fromTextController.text != nextFrom) {
      _fromTextController.value = TextEditingValue(
        text: nextFrom,
        selection: TextSelection.collapsed(offset: nextFrom.length),
      );
    }

    final String nextTo = c.displayToStr;
    if (_toTextController.text != nextTo) {
      _toTextController.value = TextEditingValue(
        text: nextTo,
        selection: TextSelection.collapsed(offset: nextTo.length),
      );
    }

    if (_compMajorController.text != c.compMajor) {
      _compMajorController.value = TextEditingValue(
        text: c.compMajor,
        selection: TextSelection.collapsed(offset: c.compMajor.length),
      );
    }

    if (_compMinorController.text != c.compMinor) {
      _compMinorController.value = TextEditingValue(
        text: c.compMinor,
        selection: TextSelection.collapsed(offset: c.compMinor.length),
      );
    }
  }

  Future<void> _handlePasteFromClipboard(ConverterController c) async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final String text = (data?.text ?? '').trim();
      if (text.isNotEmpty) {
        c.toggleCompoundMode();
        if (c.compoundMode) c.toggleCompoundMode();
        c.setFromInput(text);
        final String preview = text.length > 20 ? '${text.substring(0, 20)}${AppSymbols.ellipsis}' : text;
        c.triggerToast('Pasted "$preview"');
        return;
      }
      c.triggerToast('Clipboard is empty');
    } catch (_) {
      c.triggerToast('Paste directly into the input field');
    }
  }

  void _copyToClipboard(ConverterController c, String text, String label) {
    FeedbackService.trigger(FeedbackIntensity.medium);
    Clipboard.setData(ClipboardData(text: text));
    c.triggerToast(label);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    _syncTextControllers(c);

    final bool isLiveRate = c.isOnline && c.lastRateSync != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // FROM CARD
        Container(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 22.0),
          decoration: BoxDecoration(
            color: ui.card,
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: ui.cardBorder),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 30.0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FROM',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: ui.faintText,
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (c.supportsCompound) ...[
                            SpringPressable(
                              onTap: () => c.toggleCompoundMode(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
                                decoration: BoxDecoration(
                                  color: c.compoundMode ? ui.accentSolidBtn : ui.softSurface,
                                  borderRadius: BorderRadius.circular(999.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppSvgIcon(
                                      name: 'layers',
                                      size: 12.0,
                                      color: c.compoundMode ? Colors.white : ui.mutedText,
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      '${c.majorTag} + ${c.minorTag}',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w600,
                                        color: c.compoundMode ? Colors.white : ui.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6.0),
                          ],
                          if (c.category == 'currency') ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
                              decoration: BoxDecoration(
                                color: ui.accentSoftBg,
                                borderRadius: BorderRadius.circular(999.0),
                                border: Border.all(color: ui.accentSoftBorder),
                              ),
                              child: Text(
                                isLiveRate ? 'Live Saved' : 'Offline Cached',
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w600,
                                  color: ui.accentSoftText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6.0),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
                            decoration: BoxDecoration(
                              color: ui.accentSoftBg,
                              borderRadius: BorderRadius.circular(999.0),
                              border: Border.all(color: ui.accentSoftBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppSvgIcon(name: 'info', size: 12.0, color: ui.accentSoftText),
                                const SizedBox(width: 4.0),
                                Text(
                                  'Standard',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: ui.accentSoftText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6.0),
              if (c.compoundMode && c.supportsCompound)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            color: ui.inputField,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: ui.inputFieldBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _compMajorController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  onChanged: (v) => c.setCompMajor(v),
                                  style: TextStyle(
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.w800,
                                    color: ui.headingText,
                                  ),
                                  decoration: InputDecoration.collapsed(
                                    hintText: '0',
                                    hintStyle: TextStyle(
                                      fontSize: 24.0,
                                      fontWeight: FontWeight.w800,
                                      color: ui.faintText.withValues(alpha: 0.4),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                c.majorTag,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: ui.faintText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            color: ui.inputField,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: ui.inputFieldBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _compMinorController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  onChanged: (v) => c.setCompMinor(v),
                                  style: TextStyle(
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.w800,
                                    color: ui.headingText,
                                  ),
                                  decoration: InputDecoration.collapsed(
                                    hintText: '0',
                                    hintStyle: TextStyle(
                                      fontSize: 24.0,
                                      fontWeight: FontWeight.w800,
                                      color: ui.faintText.withValues(alpha: 0.4),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                c.minorTag,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: ui.faintText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (hasFocus) c.focusFromInput();
                        },
                        child: TextField(
                          controller: _fromTextController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          onChanged: (val) => c.setFromInput(val),
                          style: TextStyle(
                            fontSize: 32.0,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: ui.headingText,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: 'Enter value or math (e.g. 2^5 * 3)',
                            hintStyle: TextStyle(
                              fontSize: 17.0,
                              fontWeight: FontWeight.w700,
                              color: ui.headingText.withValues(alpha: ui.isDark ? 0.35 : 0.45),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    if (c.displayFromStr.isEmpty)
                      SpringPressable(
                        onTap: () => _handlePasteFromClipboard(c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: ui.softSurface,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppSvgIcon(name: 'paste', size: 12.0, color: ui.mutedText),
                              const SizedBox(width: 4.0),
                              Text(
                                'Paste',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: ui.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SpringPressable(
                        onTap: () => c.setFromInput(''),
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: AppSvgIcon(name: 'x', size: 15.0, color: ui.faintText),
                        ),
                      ),
                  ],
                ),
              if (c.mathStatus == MathParseStatus.incomplete ||
                  c.mathStatus == MathParseStatus.invalid) ...[
                const SizedBox(height: 4.0),
                Text(
                  c.mathStatus == MathParseStatus.incomplete
                      ? 'Incomplete math expression'
                      : 'Invalid characters in expression',
                  style: const TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD97706),
                  ),
                ),
              ],
              const SizedBox(height: 6.0),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ...['1', '10', '50', '100', '1000', '${AppSymbols.multiply}2', '+10'].map((chip) {
                      final bool active =
                          !c.compoundMode && c.activeSide == 'from' && c.rawInput == chip;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: SpringPressable(
                          onTap: () => c.applyPresetChip(chip),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5),
                            decoration: BoxDecoration(
                              color: active ? ui.accentSolidBtn : ui.softSurface,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Text(
                              chip,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: active ? Colors.white : ui.mutedText,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    SpringPressable(
                      onTap: () => c.toggleRoundWhole(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: c.precision == '0' ? ui.accentSoftBg : ui.pillIdle,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                            color: c.precision == '0' ? ui.accentSoftBorder : ui.pillIdleBorder,
                          ),
                        ),
                        child: Text(
                          c.precision == '0' ? 'Whole ${AppSymbols.check}' : 'Round',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: c.precision == '0' ? ui.accentSoftText : ui.pillIdleText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    SpringPressable(
                      onTap: () => c.toggleKeypadBar(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: c.showKeypadBar ? ui.accentSolidBtn : ui.pillIdle,
                          borderRadius: BorderRadius.circular(8.0),
                          border: c.showKeypadBar ? null : Border.all(color: ui.pillIdleBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppSvgIcon(
                              name: 'keyboard',
                              size: 12.0,
                              color: c.showKeypadBar ? Colors.white : ui.pillIdleText,
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              'Numpad',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: c.showKeypadBar ? Colors.white : ui.pillIdleText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (c.showKeypadBar) ...[
                const SizedBox(height: 12.0),
                _InAppMathNumpad(controller: c),
              ],
              const SizedBox(height: 12.0),
              SpringPressable(
                onTap: () => widget.onOpenUnitModal('from'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: ui.softSurface,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: ui.softSurfaceBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${c.fromUnit.name} (${c.fromUnit.symbol})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: ui.bodyText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      AppSvgIcon(name: 'chevronDown', size: 16.0, color: ui.mutedText),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // OVERLAPPING ANIMATED 180-DEGREE SWAP BUTTON
        Transform.translate(
          offset: const Offset(0, -14.0),
          child: Center(
            child: SpringPressable(
              feedback: FeedbackIntensity.medium,
              onTap: () => c.handleSwapUnits(),
              child: Container(
                width: 44.0,
                height: 44.0,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ui.accentSolidBtn,
                  shape: BoxShape.circle,
                  border: Border.all(color: ui.swapRing, width: 4.0),
                  boxShadow: [
                    BoxShadow(
                      color: ui.accentSolidShadow,
                      blurRadius: 14.0,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: AnimatedRotation(
                  turns: c.swapSpinCount * 0.5,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: const AppSvgIcon(
                    name: 'swap',
                    size: 17.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),

        // TO CARD (shifted up slightly to preserve exact overlap geometry)
        Transform.translate(
          offset: const Offset(0, -28.0),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 16.0),
            decoration: BoxDecoration(
              color: ui.card,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: ui.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 30.0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TO',
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: ui.faintText,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (c.category == 'currency') ...[
                          SpringPressable(
                            onTap: () {
                              final targetUnit = c.toUnit.id != 'inr' ? c.toUnit : c.fromUnit;
                              if (targetUnit.id != 'inr') {
                                setState(() {
                                  _editingRateUnitId = targetUnit.id;
                                  _rateEditController.text = targetUnit.factor.toString();
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                              decoration: BoxDecoration(
                                color: ui.accentSoftBg,
                                borderRadius: BorderRadius.circular(999.0),
                                border: Border.all(color: ui.accentSoftBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppSvgIcon(name: 'edit', size: 11.0, color: ui.accentSoftText),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    'Edit Rate',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w600,
                                      color: ui.accentSoftText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4.0),
                        ],
                        SpringPressable(
                          feedback: FeedbackIntensity.medium,
                          onTap: () => _copyToClipboard(
                            c,
                            '${c.displayToStr} ${c.toUnit.symbol}',
                            'Copied ${c.displayToStr} ${c.toUnit.symbol}',
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: AppSvgIcon(name: 'copy', size: 15.0, color: ui.faintText),
                          ),
                        ),
                        SpringPressable(
                          feedback: FeedbackIntensity.medium,
                          onTap: () => c.togglePinCurrentPair(),
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: AppSvgIcon(
                              name: 'star',
                              size: 15.0,
                              filled: c.isCurrentPinned,
                              color: c.isCurrentPinned
                                  ? const Color(0xFFF59E0B)
                                  : ui.faintText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (c.category == 'currency' && _editingRateUnitId != null) ...[
                  const SizedBox(height: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: ui.accentSoftBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.accentSoftBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '1 ${c.allCategoryUnits.firstWhere((u) => u.id == _editingRateUnitId, orElse: () => c.toUnit).symbol} = ${AppSymbols.rupee}',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: ui.accentSoftText,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80.0,
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: ui.inputField,
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(color: ui.inputFieldBorder),
                              ),
                              child: TextField(
                                controller: _rateEditController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: ui.headingText,
                                ),
                                decoration: const InputDecoration.collapsed(hintText: '0.00'),
                              ),
                            ),
                            const SizedBox(width: 6.0),
                            SpringPressable(
                              feedback: FeedbackIntensity.medium,
                              onTap: () {
                                c.saveCurrencyRate(_editingRateUnitId!, _rateEditController.text);
                                setState(() => _editingRateUnitId = null);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                                decoration: BoxDecoration(
                                  color: ui.accentSolidBtn,
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                child: const Text(
                                  'Save',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 4.0),
                Focus(
                  onFocusChange: (hasFocus) {
                    if (hasFocus) c.focusToInput();
                  },
                  child: TextField(
                    controller: _toTextController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    onChanged: (val) => c.setToInput(val),
                    style: TextStyle(
                      fontSize: 32.0,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: c.activeSide == 'to' ? ui.accentText : ui.headingText,
                    ),
                    decoration: const InputDecoration.collapsed(hintText: '0'),
                  ),
                ),
                if (c.indianWordsText != null) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    '${AppSymbols.approx} ${c.indianWordsText} ${c.toUnit.symbol}',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: ui.accentText,
                    ),
                  ),
                ],
                if (c.compoundBreakdown != null) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    '${AppSymbols.approx} ${c.compoundBreakdown}',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: ui.accentText,
                    ),
                  ),
                ],
                if (c.currencyCrossRateText != null) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    c.currencyCrossRateText!,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: ui.mutedText,
                    ),
                  ),
                ],
                if (c.realWorldScaleCue != null) ...[
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      AppSvgIcon(name: 'compass', size: 12.0, color: ui.accentText),
                      const SizedBox(width: 4.0),
                      Flexible(
                        child: Text(
                          c.realWorldScaleCue!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: ui.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8.0),
                SpringPressable(
                  onTap: () => widget.onOpenUnitModal('to'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: ui.softSurface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.softSurfaceBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${c.toUnit.name} (${c.toUnit.symbol})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: ui.bodyText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        AppSvgIcon(name: 'chevronDown', size: 16.0, color: ui.mutedText),
                      ],
                    ),
                  ),
                ),
                if (c.extraTargetIds.isNotEmpty) ...[
                  const SizedBox(height: 12.0),
                  Container(
                    padding: const EdgeInsets.only(top: 12.0),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: ui.divider)),
                    ),
                    child: Column(
                      children: c.extraTargetIds.map((tid) {
                        final tUnit = c.allCategoryUnits.where((u) => u.id == tid).firstOrNull;
                        if (tUnit == null) return const SizedBox.shrink();
                        final double tVal = convertValue(
                          c.effectiveFromVal,
                          c.fromUnit,
                          tUnit,
                          c.category,
                          densityGPerMl: c.activeIngredient.densityGPerMl,
                        );
                        final String tFmt = formatConvertedNumber(
                          tVal,
                          precision: c.precision,
                          scientific: c.scientificMode,
                          locale: c.numberLocale,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: SpringPressable(
                            onTap: () => _copyToClipboard(
                              c,
                              '$tFmt ${tUnit.symbol}',
                              'Copied $tFmt ${tUnit.symbol}',
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                color: ui.softSurface,
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(color: ui.softSurfaceBorder),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${tUnit.name} (${tUnit.symbol})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: ui.mutedText,
                                          ),
                                        ),
                                        Text(
                                          tFmt,
                                          style: TextStyle(
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.w800,
                                            color: ui.headingText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SpringPressable(
                                    onTap: () => c.removeExtraTarget(tid),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: AppSvgIcon(name: 'x', size: 14.0, color: ui.faintText),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                if (c.extraTargetIds.length < 2 && c.allCategoryUnits.length > 2) ...[
                  const SizedBox(height: 10.0),
                  SpringPressable(
                    onTap: () => widget.onOpenUnitModal('extra'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: ui.divider),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppSvgIcon(name: 'plus', size: 12.0, color: ui.mutedText),
                          const SizedBox(width: 4.0),
                          Text(
                            'Add Simultaneous Target',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: ui.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InAppMathNumpad extends StatelessWidget {
  final ConverterController controller;

  const _InAppMathNumpad({required this.controller});

  static const List<List<String>> _rows = [
    ['7', '8', '9', AppSymbols.divide],
    ['4', '5', '6', AppSymbols.multiply],
    ['1', '2', '3', '-'],
    ['.', '0', '(', '+'],
    [')', '^', AppSymbols.backspace, 'C'],
  ];

  @override
  Widget build(BuildContext context) {
    final ui = controller.ui;
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: ui.softSurface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: ui.softSurfaceBorder),
      ),
      child: Column(
        children: _rows.map((row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              children: row.map((token) {
                final bool isOp = [
                  AppSymbols.divide,
                  AppSymbols.multiply,
                  '-',
                  '+',
                  '^',
                  '(',
                  ')',
                ].contains(token);
                final bool isClear = token == 'C';
                final bool isBack = token == AppSymbols.backspace;

                Color bg = ui.card;
                Color fg = ui.headingText;
                if (isClear) {
                  bg = const Color(0x26F43F5E);
                  fg = const Color(0xFFE11D48);
                } else if (isBack) {
                  bg = const Color(0x26F59E0B);
                  fg = const Color(0xFFB45309);
                } else if (isOp) {
                  bg = ui.accentSoftBg;
                  fg = ui.accentSoftText;
                }

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: SpringPressable(
                      pressedScale: 0.94,
                      onTap: () => controller.handleKeypadInsert(token),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8.5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          token,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: fg,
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
      ),
    );
  }
}

// ============================================================================
// 2. BULK CONVERTER SECTION
// ============================================================================

class BulkConverterSection extends StatefulWidget {
  final ConverterController controller;
  final void Function(String target) onOpenUnitModal;

  const BulkConverterSection({
    super.key,
    required this.controller,
    required this.onOpenUnitModal,
  });

  @override
  State<BulkConverterSection> createState() => _BulkConverterSectionState();
}

class _BulkConverterSectionState extends State<BulkConverterSection> {
  late final TextEditingController _bulkTextController;

  @override
  void initState() {
    super.initState();
    _bulkTextController = TextEditingController(text: widget.controller.bulkInput);
  }

  @override
  void dispose() {
    _bulkTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    if (_bulkTextController.text != c.bulkInput) {
      _bulkTextController.text = c.bulkInput;
    }

    final results = c.bulkResults;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: ui.card,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: ui.cardBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 30.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'BULK INPUT (${c.fromUnit.symbol} ${AppSymbols.arrowRight} ${c.toUnit.symbol})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: ui.faintText,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpringPressable(
                    feedback: FeedbackIntensity.medium,
                    onTap: () => c.handleSwapUnits(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: ui.softSurface,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: ui.softSurfaceBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(name: 'swap', size: 12.0, color: ui.bodyText),
                          const SizedBox(width: 4.0),
                          Text(
                            'Swap',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: ui.bodyText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  SpringPressable(
                    feedback: FeedbackIntensity.medium,
                    onTap: () {
                      final lines = results
                          .map((r) => '${r.rawToken} ${c.fromUnit.symbol} = ${r.formatted} ${c.toUnit.symbol}')
                          .join('\n');
                      Clipboard.setData(ClipboardData(text: lines));
                      c.triggerToast('Copied bulk results');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: ui.accentSoftBg,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: ui.accentSoftBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(name: 'copy', size: 12.0, color: ui.accentSoftText),
                          const SizedBox(width: 4.0),
                          Text(
                            'Copy All',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: ui.accentSoftText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Row(
            children: [
              Expanded(
                child: SpringPressable(
                  onTap: () => widget.onOpenUnitModal('from'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: ui.softSurface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.softSurfaceBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            c.fromUnit.symbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: ui.bodyText,
                            ),
                          ),
                        ),
                        AppSvgIcon(name: 'chevronDown', size: 14.0, color: ui.mutedText),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: SpringPressable(
                  onTap: () => widget.onOpenUnitModal('to'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: ui.softSurface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.softSurfaceBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            c.toUnit.symbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: ui.bodyText,
                            ),
                          ),
                        ),
                        AppSvgIcon(name: 'chevronDown', size: 14.0, color: ui.mutedText),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: ui.inputField,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: ui.inputFieldBorder),
            ),
            child: TextField(
              controller: _bulkTextController,
              maxLines: 4,
              onChanged: (v) => c.setBulkInput(v),
              style: TextStyle(
                fontSize: 12.0,
                fontFamily: 'monospace',
                color: ui.headingText,
              ),
              decoration: InputDecoration.collapsed(
                hintText: 'Enter one value per line or comma-separated...',
                hintStyle: TextStyle(
                  fontSize: 12.0,
                  color: ui.faintText,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Container(
            constraints: const BoxConstraints(maxHeight: 192.0),
            decoration: BoxDecoration(
              color: ui.softSurface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: ui.softSurfaceBorder),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: results.length,
              separatorBuilder: (_, __) => Divider(height: 1.0, color: ui.divider),
              itemBuilder: (_, idx) {
                final row = results[idx];
                return SpringPressable(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: '${row.formatted} ${c.toUnit.symbol}'));
                    c.triggerToast('Copied ${row.formatted}');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${row.rawToken} ${c.fromUnit.symbol}',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w500,
                            color: ui.mutedText,
                          ),
                        ),
                        Text(
                          '${row.formatted} ${c.toUnit.symbol}',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: ui.headingText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. ACTION BAR ROW (FORMULA, ALL, SAVE, COMPARE, SETTINGS)
// ============================================================================

class ActionBarRow extends StatelessWidget {
  final ConverterController controller;
  final VoidCallback onOpenCompare;
  final VoidCallback onOpenSettings;

  const ActionBarRow({
    super.key,
    required this.controller,
    required this.onOpenCompare,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SpringPressable(
            onTap: () => c.toggleFormula(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: c.showFormula ? ui.accentSolidBtn : ui.pillIdle,
                borderRadius: BorderRadius.circular(999.0),
                border: c.showFormula ? null : Border.all(color: ui.pillIdleBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(
                    name: 'info',
                    size: 14.0,
                    color: c.showFormula ? Colors.white : ui.pillIdleText,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    'Formula',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: c.showFormula ? Colors.white : ui.pillIdleText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          SpringPressable(
            onTap: () => c.toggleAllConversions(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: c.showAllConversions ? ui.accentSolidBtn : ui.pillIdle,
                borderRadius: BorderRadius.circular(999.0),
                border: c.showAllConversions ? null : Border.all(color: ui.pillIdleBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(
                    name: 'grid',
                    size: 14.0,
                    color: c.showAllConversions ? Colors.white : ui.pillIdleText,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    'All',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: c.showAllConversions ? Colors.white : ui.pillIdleText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          SpringPressable(
            feedback: FeedbackIntensity.medium,
            onTap: () => c.handleSaveToHistory(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: ui.pillIdle,
                borderRadius: BorderRadius.circular(999.0),
                border: Border.all(color: ui.pillIdleBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(name: 'history', size: 14.0, color: ui.pillIdleText),
                  const SizedBox(width: 6.0),
                  Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: ui.pillIdleText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          SpringPressable(
            onTap: onOpenCompare,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(999.0),
                border: Border.all(color: const Color(0xCCFDE68A)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(name: 'eye', size: 14.0, color: Color(0xFFB45309)),
                  SizedBox(width: 6.0),
                  Text(
                    'Compare',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          SpringPressable(
            onTap: onOpenSettings,
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: ui.pillIdle,
                shape: BoxShape.circle,
                border: Border.all(color: ui.pillIdleBorder),
              ),
              child: AppSvgIcon(name: 'sliders', size: 14.0, color: ui.pillIdleText),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. FORMULA DRAWER CARD
// ============================================================================

class FormulaDrawerCard extends StatelessWidget {
  final ConverterController controller;

  const FormulaDrawerCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: ui.card,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: ui.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CONVERSION FORMULA',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: ui.accentText,
                ),
              ),
              SpringPressable(
                feedback: FeedbackIntensity.medium,
                onTap: () {
                  final String cleanFrom = formatConvertedNumber(
                    c.effectiveFromVal,
                    precision: 'auto',
                    scientific: false,
                    locale: c.numberLocale,
                  );
                  final String text =
                      '$cleanFrom ${c.fromUnit.symbol} = ${c.displayToStr} ${c.toUnit.symbol} | Formula: ${c.formulaText}';
                  Clipboard.setData(ClipboardData(text: text));
                  c.triggerToast('Copied formula + result');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                  decoration: BoxDecoration(
                    color: ui.accentSoftBg,
                    borderRadius: BorderRadius.circular(6.0),
                    border: Border.all(color: ui.accentSoftBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSvgIcon(name: 'copy', size: 11.0, color: ui.accentSoftText),
                      const SizedBox(width: 4.0),
                      Text(
                        'Copy Formula + Result',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: ui.accentSoftText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          Text(
            c.formulaText,
            style: TextStyle(
              fontSize: 12.0,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: ui.bodyText,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. ALL CONVERSIONS GRID DRAWER
// ============================================================================

class AllConversionsGridDrawer extends StatelessWidget {
  final ConverterController controller;

  const AllConversionsGridDrawer({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;
    final items = c.allConversionsList;

    return Container(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
      decoration: BoxDecoration(
        color: ui.card,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: ui.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ALL CONVERSIONS',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: ui.faintText,
                ),
              ),
              SpringPressable(
                feedback: FeedbackIntensity.medium,
                onTap: () {
                  final lines = items
                      .map((it) => '${it.unit.name} (${it.unit.symbol}): ${it.formatted}')
                      .join('\n');
                  Clipboard.setData(ClipboardData(text: lines));
                  c.triggerToast('Copied all conversions');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: ui.accentSoftBg,
                    borderRadius: BorderRadius.circular(999.0),
                    border: Border.all(color: ui.accentSoftBorder),
                  ),
                  child: Text(
                    'Copy All',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: ui.accentSoftText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 1.85,
            ),
            itemCount: items.length,
            itemBuilder: (_, idx) {
              final item = items[idx];
              final bool isTarget = item.unit.id == c.toUnit.id;
              return SpringPressable(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: '${item.formatted} ${item.unit.symbol}'));
                  c.triggerToast('Copied ${item.formatted} ${item.unit.symbol}');
                },
                child: Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: isTarget ? ui.accentSoftBg : ui.softSurface,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: isTarget ? ui.accentSoftBorder : ui.softSurfaceBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              item.unit.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                                color: ui.mutedText,
                              ),
                            ),
                          ),
                          SpringPressable(
                            onTap: () {
                              c.setToUnitId(item.unit.id);
                              c.triggerToast('Target set to ${item.unit.name}');
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: AppSvgIcon(name: 'upDown', size: 12.0, color: ui.faintText),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        item.formatted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w800,
                          color: ui.headingText,
                        ),
                      ),
                      Text(
                        item.unit.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: ui.faintText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 6. RECENT HISTORY STRIP
// ============================================================================

class RecentHistorySection extends StatelessWidget {
  final ConverterController controller;

  const RecentHistorySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECENT HISTORY',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: ui.faintText,
                ),
              ),
              SpringPressable(
                onTap: () => c.clearHistory(),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w500,
                    color: ui.faintText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: c.history.map((h) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Container(
                  padding: const EdgeInsets.only(left: 12.0, right: 6.0, top: 8.0, bottom: 8.0),
                  decoration: BoxDecoration(
                    color: ui.card,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: ui.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SpringPressable(
                        onTap: () => c.applyHistoryEntry(h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${h.fromVal} ${h.fromSymbol}',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: ui.mutedText,
                              ),
                            ),
                            const SizedBox(width: 6.0),
                            AppSvgIcon(name: 'swap', size: 12.0, color: ui.accentText),
                            const SizedBox(width: 6.0),
                            Text(
                              h.toVal,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w800,
                                color: ui.headingText,
                              ),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              '(${h.toName})',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: ui.faintText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      SpringPressable(
                        onTap: () => c.removeHistoryEntry(h.key),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: AppSvgIcon(name: 'x', size: 11.0, color: ui.faintText),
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
    );
  }
}

// ============================================================================
// 7. BOTTOM THUMB-ZONE QUICK DOCK & FLOATING TOAST BANNER
// ============================================================================

class BottomThumbZoneDock extends StatelessWidget {
  final ConverterController controller;
  final VoidCallback onOpenCategorySheet;

  const BottomThumbZoneDock({
    super.key,
    required this.controller,
    required this.onOpenCategorySheet,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return Container(
      decoration: BoxDecoration(
        color: ui.card.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: ui.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SpringPressable(
                    onTap: onOpenCategorySheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: ui.accentSoftBg,
                        borderRadius: BorderRadius.circular(999.0),
                        border: Border.all(color: ui.accentSoftBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(
                            name: c.activeCategoryObj.icon,
                            size: 13.0,
                            color: ui.accentSoftText,
                          ),
                          const SizedBox(width: 6.0),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 96.0),
                            child: Text(
                              c.activeCategoryObj.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: ui.accentSoftText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['length', 'area', 'weight', 'currency', 'numbering'].map((id) {
                          final catObj = kCategories.where((cat) => cat.id == id).firstOrNull;
                          if (catObj == null) return const SizedBox.shrink();
                          final bool isAct = c.category == id;
                          final String shortLabel = id == 'numbering'
                              ? 'Lakh/Cr'
                              : catObj.name.split('/').first.trim();
                          return Padding(
                            padding: const EdgeInsets.only(right: 4.0),
                            child: SpringPressable(
                              onTap: () => c.handleCategoryChange(id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                                decoration: BoxDecoration(
                                  color: isAct ? ui.accentSolidBtn : ui.softSurface,
                                  borderRadius: BorderRadius.circular(999.0),
                                ),
                                child: Text(
                                  shortLabel,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w700,
                                    color: isAct ? Colors.white : ui.mutedText,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  SpringPressable(
                    onTap: () => c.toggleKeypadBar(),
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: c.showKeypadBar ? ui.accentSolidBtn : ui.softSurface,
                        shape: BoxShape.circle,
                      ),
                      child: AppSvgIcon(
                        name: 'keyboard',
                        size: 14.0,
                        color: c.showKeypadBar ? Colors.white : ui.mutedText,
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
  }
}

class FloatingToastBanner extends StatelessWidget {
  final String message;
  final AppThemeTokens ui;

  const FloatingToastBanner({
    super.key,
    required this.message,
    required this.ui,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (_, val, child) {
        return Opacity(
          opacity: val,
          child: Transform.translate(
            offset: Offset(0, (1.0 - val) * 8.0),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.5),
        decoration: BoxDecoration(
          color: ui.toastBg,
          borderRadius: BorderRadius.circular(999.0),
          border: Border.all(color: ui.toastBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 16.0,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSvgIcon(name: 'check', size: 14.0, color: ui.toastIcon),
            const SizedBox(width: 8.0),
            Flexible(
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: ui.toastText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
