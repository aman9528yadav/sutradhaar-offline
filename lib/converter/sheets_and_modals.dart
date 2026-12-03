// Part 5/6: sheets_and_modals.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme_and_primitives.dart';
import 'units_data_and_state.dart';

// ============================================================================
// 1. CONVERSION COMPARISON MODAL (LOG / LINEAR SCALE BAR CHART + UNIT LIST)
// ============================================================================

class ConversionComparisonModal extends StatefulWidget {
  final ConverterController controller;
  final VoidCallback onClose;

  const ConversionComparisonModal({
    super.key,
    required this.controller,
    required this.onClose,
  });

  @override
  State<ConversionComparisonModal> createState() =>
      _ConversionComparisonModalState();
}

class _ConversionComparisonModalState extends State<ConversionComparisonModal> {
  String _scaleType = 'log'; // 'log' | 'linear'
  bool _copiedAll = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  String _plainLabelFor(double numVal) {
    final double abs = numVal.abs();
    final int sig = (abs >= 1e9 || (abs > 0 && abs < 1e-4)) ? 6 : 8;
    final String exp = numVal.toStringAsExponential(sig - 1);
    final double parsed = double.tryParse(exp) ?? numVal;
    String plain = parsed.toString();
    if (plain.contains('e') || plain.contains('E')) {
      return parsed
          .toStringAsFixed(math.min(10, sig))
          .replaceAll(RegExp(r'\.?0+$'), '');
    }
    if (plain.contains('.')) {
      plain = plain.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return plain;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final fromUnit = c.fromUnit;
    final toUnit = c.toUnit;

    final String amountStr = c.effectiveFromVal.isFinite
        ? formatConvertedNumber(c.effectiveFromVal,
            precision: 'auto', locale: 'en-US')
        : (c.rawInput.isNotEmpty ? c.rawInput : '0');

    final List<ConvertedUnitItem> sortedItems = c.allConversionsList
        .where((it) => it.unit.id != fromUnit.id && it.numeric.isFinite)
        .toList()
      ..sort((a, b) => a.numeric.abs().compareTo(b.numeric.abs()));

    final List<double> positives = sortedItems
        .map((it) => it.numeric.abs())
        .where((v) => v.isFinite && v > 0)
        .toList();
    final double maxVal =
        positives.isNotEmpty ? positives.reduce(math.max) : 1.0;
    final double minVal =
        positives.isNotEmpty ? positives.reduce(math.min) : 1.0;

    final double logMax = math.log(maxVal > 0 ? maxVal : 1.0) / math.ln10;
    final double logMin = math.log(minVal > 0 ? minVal : 1.0) / math.ln10;
    final double rawSpan = logMax - logMin;
    final double logSpan =
        (rawSpan.isFinite && rawSpan.abs() > 1e-9) ? rawSpan : 1.0;

    final double maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 448.0,
        maxHeight: maxSheetHeight,
      ),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: ui.modalBg,
          borderRadius: BorderRadius.circular(24.0),
          border: Border.all(color: ui.modalBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: ui.isDark ? 0.55 : 0.22),
              blurRadius: 32.0,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conversion Comparison',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w800,
                          color: ui.headingText,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'Comparing $amountStr ${fromUnit.symbol} to other units in the ${c.activeCategoryObj.name} category.',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: ui.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                SpringPressable(
                  onTap: widget.onClose,
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: AppSvgIcon(name: 'x', size: 16.0, color: ui.mutedText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.all(2.0),
                decoration: BoxDecoration(
                  color: ui.softSurface,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: ui.softSurfaceBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SpringPressable(
                      onTap: () => setState(() => _scaleType = 'log'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: _scaleType == 'log'
                              ? ui.card
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          'Log Scale',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: _scaleType == 'log'
                                ? ui.accentText
                                : ui.mutedText,
                          ),
                        ),
                      ),
                    ),
                    SpringPressable(
                      onTap: () => setState(() => _scaleType = 'linear'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: _scaleType == 'linear'
                              ? ui.card
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          'Linear',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: _scaleType == 'linear'
                                ? ui.accentText
                                : ui.mutedText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            Flexible(
              flex: 5,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sortedItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                itemBuilder: (_, idx) {
                  final row = sortedItems[idx];
                  final bool isTarget = row.unit.id == toUnit.id;
                  final bool isNegative = row.numeric < 0;
                  final bool isZero = row.numeric == 0;
                  final double abs = row.numeric.abs();

                  double fraction = 0.01;
                  if (!isZero && abs > 0) {
                    if (_scaleType == 'linear') {
                      fraction =
                          (abs / (maxVal > 0 ? maxVal : 1.0)).clamp(0.02, 0.72);
                    } else {
                      final double logAbs = math.log(abs) / math.ln10;
                      final double norm =
                          ((logAbs - logMin) / logSpan).clamp(0.0, 1.0);
                      fraction =
                          (math.pow(norm, 1.45).toDouble() * 0.68).clamp(0.015, 0.72);
                    }
                  }

                  final Color barColor = isNegative
                      ? const Color(0xFFF59E0B)
                      : isZero
                          ? const Color(0x8094A3B8)
                          : isTarget
                              ? ui.barTarget
                              : ui.barPrimary;

                  return Row(
                    children: [
                      SizedBox(
                        width: 92.0,
                        child: Text(
                          row.unit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight:
                                isTarget ? FontWeight.w700 : FontWeight.w500,
                            color: isTarget ? ui.accentText : ui.mutedText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (_, constraints) {
                            final double barWidth =
                                (constraints.maxWidth * fraction)
                                    .clamp(4.0, constraints.maxWidth * 0.68);
                            return Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  width: barWidth,
                                  height: 16.0,
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: const BorderRadius.horizontal(
                                      right: Radius.circular(6.0),
                                    ),
                                    border: isTarget && !isNegative && !isZero
                                        ? Border.all(
                                            color: ui.barTargetRing,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 8.0),
                                Flexible(
                                  child: Text(
                                    _plainLabelFor(row.numeric),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w600,
                                      color: isTarget
                                          ? ui.accentText
                                          : ui.bodyText,
                                    ),
                                  ),
                                ),
                                if (isNegative) ...[
                                  const SizedBox(width: 4.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0x26F59E0B),
                                      borderRadius: BorderRadius.circular(4.0),
                                    ),
                                    child: const Text(
                                      'Neg',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                ],
                                if (isZero) ...[
                                  const SizedBox(width: 4.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0x2664748B),
                                      borderRadius: BorderRadius.circular(4.0),
                                    ),
                                    child: const Text(
                                      'Zero',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12.0),
            Flexible(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: ui.softSurface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: ui.softSurfaceBorder),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: sortedItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                  itemBuilder: (_, idx) {
                    final it = sortedItems[idx];
                    final bool isTarget = it.unit.id == toUnit.id;
                    return SpringPressable(
                      feedback: FeedbackIntensity.medium,
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(
                              text: '${it.formatted} ${it.unit.symbol}'),
                        );
                        c.triggerToast(
                            'Copied ${it.formatted} ${it.unit.symbol}');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          color: ui.card,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: isTarget
                                ? ui.accentSoftBorder
                                : ui.cardBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      it.unit.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w700,
                                        color: ui.headingText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6.0),
                                  Text(
                                    it.unit.symbol,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w500,
                                      color: ui.faintText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              it.formatted,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w800,
                                color: ui.accentText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            SpringPressable(
              feedback: FeedbackIntensity.medium,
              onTap: () {
                final lines = sortedItems
                    .map((it) =>
                        '${it.unit.name} (${it.unit.symbol}): ${it.formatted}')
                    .join('\n');
                Clipboard.setData(ClipboardData(text: lines));
                c.triggerToast('Copied all unit comparisons');
                setState(() => _copiedAll = true);
                _copyTimer?.cancel();
                _copyTimer = Timer(const Duration(milliseconds: 1800), () {
                  if (mounted) setState(() => _copiedAll = false);
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                decoration: BoxDecoration(
                  color: ui.accentSolidBtn,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppSvgIcon(
                      name: _copiedAll ? 'check' : 'copy',
                      size: 15.0,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      _copiedAll ? 'Copied All!' : 'Copy All',
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. MEASUREMENT SYSTEM BOTTOM SHEET
// ============================================================================

class SystemSelectorSheet extends StatelessWidget {
  final ConverterController controller;

  const SystemSelectorSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 448.0,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 28.0),
            decoration: BoxDecoration(
              color: ui.modalBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24.0)),
              border: Border(top: BorderSide(color: ui.modalBorder)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: ui.headingText.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Measurement System',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: ui.headingText,
                      ),
                    ),
                    SpringPressable(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6.0),
                        decoration: BoxDecoration(
                          color: ui.softSurface,
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(
                            name: 'x', size: 16.0, color: ui.mutedText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                ...kSystems.map((sys) {
                  final bool selected = c.system == sys.id;
                  final String subtitle = sys.id == 'indian'
                      ? 'Bigha, Biswa, Kanal, Marla, Tola, Ratti, Seer & Indian commas'
                      : sys.id == 'scientific'
                          ? 'SI units with scientific exponent notation'
                          : 'Global metric & imperial standards';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: SpringPressable(
                      onTap: () {
                        c.handleSystemChange(sys.id);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 14.0),
                        decoration: BoxDecoration(
                          color: selected ? ui.accentSoftBg : ui.softSurface,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: selected
                                ? ui.accentSoftBorder
                                : ui.softSurfaceBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sys.name,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? ui.accentSoftText
                                          : ui.bodyText,
                                    ),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      color: ui.faintText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(width: 8.0),
                              AppSvgIcon(
                                  name: 'check',
                                  size: 16.0,
                                  color: ui.accentText),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. CATEGORY GRID BOTTOM SHEET
// ============================================================================

class CategorySelectorSheet extends StatelessWidget {
  final ConverterController controller;

  const CategorySelectorSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ui = c.ui;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 448.0,
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 28.0),
            decoration: BoxDecoration(
              color: ui.modalBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24.0)),
              border: Border(top: BorderSide(color: ui.modalBorder)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: ui.headingText.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Category',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: ui.headingText,
                      ),
                    ),
                    SpringPressable(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6.0),
                        decoration: BoxDecoration(
                          color: ui.softSurface,
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(
                            name: 'x', size: 16.0, color: ui.mutedText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8.0,
                      mainAxisSpacing: 8.0,
                      childAspectRatio: 3.1,
                    ),
                    itemCount: kCategories.length,
                    itemBuilder: (_, idx) {
                      final cat = kCategories[idx];
                      final bool active = c.category == cat.id;
                      return SpringPressable(
                        onTap: () {
                          c.handleCategoryChange(cat.id);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            color: active ? ui.accentSoftBg : ui.softSurface,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(
                              color: active
                                  ? ui.accentSoftBorder
                                  : ui.softSurfaceBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28.0,
                                height: 28.0,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? ui.accentSolidBtn : ui.card,
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: AppSvgIcon(
                                  name: cat.icon,
                                  size: 14.0,
                                  color: active ? Colors.white : ui.mutedText,
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Expanded(
                                child: Text(
                                  cat.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? ui.accentSoftText
                                        : ui.bodyText,
                                  ),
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
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. UNIT SELECTOR MODAL (SEARCH, RECENTS, REGIONAL/CUSTOM BADGES, EDIT/DELETE)
// ============================================================================

class UnitSelectorModal extends StatefulWidget {
  final ConverterController controller;
  final String target; // 'from' | 'to' | 'extra'

  const UnitSelectorModal({
    super.key,
    required this.controller,
    required this.target,
  });

  @override
  State<UnitSelectorModal> createState() => _UnitSelectorModalState();
}

class _UnitSelectorModalState extends State<UnitSelectorModal> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCustomUnitDialog(
    BuildContext context,
    AppThemeTokens ui, {
    UnitItem? editingUnit,
  }) {
    showAppCustomDialog<void>(
      context: context,
      ui: ui,
      barrierLabel: 'Custom Unit',
      builder: (dialogCtx) => CustomUnitFormDialog(
        controller: widget.controller,
        modalTarget: widget.target,
        editingUnit: editingUnit,
        onSavedAndCloseParent: () {
          Navigator.of(dialogCtx).pop();
          if (editingUnit == null && mounted) {
            Navigator.of(context).pop();
          }
        },
        onCancel: () => Navigator.of(dialogCtx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final ui = c.ui;
        final q = _search.trim().toLowerCase();
        final filtered = q.isEmpty
            ? c.allCategoryUnits
            : c.allCategoryUnits
                .where((u) =>
                    u.name.toLowerCase().includes(q) ||
                    u.symbol.toLowerCase().includes(q))
                .toList();

        final recents = c.recentUnitsInCategory;
        final String targetLabel = widget.target == 'from'
            ? 'Source (FROM)'
            : widget.target == 'extra'
                ? 'Additional Target'
                : 'Target (TO)';

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 448.0,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.85,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
                  decoration: BoxDecoration(
                    color: ui.modalBg,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24.0)),
                    border: Border.all(color: ui.modalBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Select $targetLabel Unit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                color: ui.headingText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (c.category != 'temperature' &&
                                  c.category != 'fuel') ...[
                                SpringPressable(
                                  onTap: () =>
                                      _openCustomUnitDialog(context, ui),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0, vertical: 4.5),
                                    decoration: BoxDecoration(
                                      color: ui.accentSoftBg,
                                      borderRadius: BorderRadius.circular(999.0),
                                      border: Border.all(
                                          color: ui.accentSoftBorder),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppSvgIcon(
                                            name: 'plus',
                                            size: 12.0,
                                            color: ui.accentSoftText),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          'Custom Unit',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w700,
                                            color: ui.accentSoftText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6.0),
                              ],
                              SpringPressable(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: const EdgeInsets.all(6.0),
                                  decoration: BoxDecoration(
                                    color: ui.softSurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: AppSvgIcon(
                                      name: 'x',
                                      size: 16.0,
                                      color: ui.mutedText),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          color: ui.inputField,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: ui.inputFieldBorder),
                        ),
                        child: Row(
                          children: [
                            AppSvgIcon(
                                name: 'search',
                                size: 15.0,
                                color: ui.faintText),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                onChanged: (val) =>
                                    setState(() => _search = val),
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w500,
                                  color: ui.headingText,
                                ),
                                decoration: InputDecoration.collapsed(
                                  hintText: 'Search unit name or symbol...',
                                  hintStyle: TextStyle(
                                    fontSize: 12.0,
                                    color: ui.faintText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_search.isEmpty && recents.isNotEmpty) ...[
                        const SizedBox(height: 10.0),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: Text(
                                  'RECENT:',
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: ui.faintText,
                                  ),
                                ),
                              ),
                              ...recents.map((ru) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: SpringPressable(
                                    onTap: () {
                                      c.selectUnitFromModal(widget.target, ru);
                                      Navigator.of(context).pop();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 4.5),
                                      decoration: BoxDecoration(
                                        color: ui.pillIdle,
                                        borderRadius:
                                            BorderRadius.circular(999.0),
                                        border: Border.all(
                                            color: ui.pillIdleBorder),
                                      ),
                                      child: Text(
                                        '${ru.name} (${ru.symbol})',
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w600,
                                          color: ui.pillIdleText,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8.0),
                      Flexible(
                        child: filtered.isEmpty
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 32.0),
                                child: Text(
                                  'No matching units found',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: ui.faintText,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    Divider(height: 1.0, color: ui.divider),
                                itemBuilder: (_, idx) {
                                  final u = filtered[idx];
                                  final bool selected =
                                      (widget.target == 'from' &&
                                              u.id == c.fromUnit.id) ||
                                          (widget.target == 'to' &&
                                              u.id == c.toUnit.id) ||
                                          (widget.target == 'extra' &&
                                              c.extraTargetIds.contains(u.id));
                                  final bool isRegional =
                                      u.systems.contains('indian') &&
                                          !u.systems.contains('international');

                                  return SpringPressable(
                                    onTap: () {
                                      c.selectUnitFromModal(widget.target, u);
                                      Navigator.of(context).pop();
                                    },
                                    child: Container(
                                      color: selected
                                          ? Colors.black.withValues(alpha: 0.05)
                                          : Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12.0, vertical: 12.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        u.name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 12.0,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: selected
                                                              ? ui.accentText
                                                              : ui.bodyText,
                                                        ),
                                                      ),
                                                    ),
                                                    if (isRegional) ...[
                                                      const SizedBox(
                                                          width: 6.0),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 6.0,
                                                                vertical: 1.5),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: const Color(
                                                              0xFFFFFBEB),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      4.0),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xCCFDE68A),
                                                          ),
                                                        ),
                                                        child: const Text(
                                                          'Regional',
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          style: TextStyle(
                                                            fontSize: 10.0,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Color(
                                                                0xFFB45309),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                    if (u.isCustom) ...[
                                                      const SizedBox(
                                                          width: 6.0),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 6.0,
                                                                vertical: 1.5),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              ui.accentSoftBg,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      4.0),
                                                          border: Border.all(
                                                              color: ui
                                                                  .accentSoftBorder),
                                                        ),
                                                        child: Text(
                                                          'Custom',
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          style: TextStyle(
                                                            fontSize: 10.0,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: ui
                                                                .accentSoftText,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                const SizedBox(height: 2.0),
                                                Text(
                                                  u.symbol,
                                                  style: TextStyle(
                                                    fontSize: 11.0,
                                                    color: ui.faintText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8.0),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (u.isCustom) ...[
                                                SpringPressable(
                                                  onTap: () =>
                                                      _openCustomUnitDialog(
                                                    context,
                                                    ui,
                                                    editingUnit: u,
                                                  ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            6.0),
                                                    child: AppSvgIcon(
                                                      name: 'edit',
                                                      size: 14.0,
                                                      color: ui.mutedText,
                                                    ),
                                                  ),
                                                ),
                                                SpringPressable(
                                                  feedback:
                                                      FeedbackIntensity.medium,
                                                  onTap: () => c
                                                      .deleteCustomUnit(u.id),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6.0),
                                                    child: AppSvgIcon(
                                                      name: 'trash',
                                                      size: 14.0,
                                                      color: Color(0xFFF43F5E),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              if (selected)
                                                AppSvgIcon(
                                                  name: 'check',
                                                  size: 16.0,
                                                  color: ui.accentText,
                                                ),
                                            ],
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
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

extension _StringContainsExt on String {
  bool includes(String other) => contains(other);
}

// ============================================================================
// 5. ADD / EDIT CUSTOM UNIT MODAL DIALOG
// ============================================================================

class CustomUnitFormDialog extends StatefulWidget {
  final ConverterController controller;
  final String modalTarget;
  final UnitItem? editingUnit;
  final VoidCallback onSavedAndCloseParent;
  final VoidCallback onCancel;

  const CustomUnitFormDialog({
    super.key,
    required this.controller,
    required this.modalTarget,
    this.editingUnit,
    required this.onSavedAndCloseParent,
    required this.onCancel,
  });

  @override
  State<CustomUnitFormDialog> createState() => _CustomUnitFormDialogState();
}

class _CustomUnitFormDialogState extends State<CustomUnitFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _symbolController;
  late final TextEditingController _ratioController;
  late String _baseUnitId;

  @override
  void initState() {
    super.initState();
    final units = widget.controller.allCategoryUnits;
    final edit = widget.editingUnit;
    _nameController = TextEditingController(text: edit?.name ?? '');
    _symbolController = TextEditingController(text: edit?.symbol ?? '');
    _ratioController = TextEditingController(text: edit != null ? '1' : '');
    _baseUnitId = edit?.id ?? (units.isNotEmpty ? units.first.id : '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    _ratioController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final c = widget.controller;
    final String name = _nameController.text.trim();
    final String symbol = _symbolController.text.trim();
    final double? ratio = double.tryParse(_ratioController.text.trim());

    if (name.isEmpty || symbol.isEmpty || ratio == null || !ratio.isFinite || ratio <= 0) {
      FeedbackService.trigger(FeedbackIntensity.heavy);
      c.triggerToast('Enter valid name, symbol, and positive value');
      return;
    }

    FeedbackService.trigger(FeedbackIntensity.medium);
    c.saveCustomUnit(
      editingUnitId: widget.editingUnit?.id,
      name: name,
      symbol: symbol,
      baseUnitId: _baseUnitId,
      ratio: ratio,
      modalTarget: widget.modalTarget,
    );
    widget.onSavedAndCloseParent();
  }

  void _openBaseUnitDropdown(BuildContext anchorCtx, AppThemeTokens ui) {
    final units = widget.controller.allCategoryUnits;
    showAnchoredPopover(
      anchorContext: anchorCtx,
      width: 210.0,
      alignment: Alignment.topRight,
      builder: (popCtx) => ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 220.0),
        child: Container(
          padding: const EdgeInsets.all(6.0),
          decoration: BoxDecoration(
            color: ui.card,
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(color: ui.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: ui.isDark ? 0.5 : 0.16),
                blurRadius: 20.0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: units.length,
            itemBuilder: (_, idx) {
              final u = units[idx];
              final bool active = u.id == _baseUnitId;
              return SpringPressable(
                onTap: () {
                  setState(() => _baseUnitId = u.id);
                  Navigator.of(popCtx).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: active ? ui.accentSoftBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${u.name} (${u.symbol})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: active ? ui.accentSoftText : ui.bodyText,
                          ),
                        ),
                      ),
                      if (active)
                        AppSvgIcon(
                            name: 'check', size: 13.0, color: ui.accentText),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final units = c.allCategoryUnits;
    final selectedBase = units.firstWhere(
      (u) => u.id == _baseUnitId,
      orElse: () => units.first,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: ui.modalBg,
          borderRadius: BorderRadius.circular(24.0),
          border: Border.all(color: ui.modalBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: ui.isDark ? 0.55 : 0.22),
              blurRadius: 32.0,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    widget.editingUnit != null
                        ? 'Edit Custom Unit'
                        : 'Add Custom ${c.activeCategoryObj.name} Unit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: ui.headingText,
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                SpringPressable(
                  onTap: widget.onCancel,
                  child: Container(
                    padding: const EdgeInsets.all(4.0),
                    decoration: BoxDecoration(
                      color: ui.softSurface,
                      shape: BoxShape.circle,
                    ),
                    child: AppSvgIcon(
                        name: 'x', size: 16.0, color: ui.mutedText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14.0),
            Text(
              'Unit Name',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                color: ui.mutedText,
              ),
            ),
            const SizedBox(height: 4.0),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
              decoration: BoxDecoration(
                color: ui.inputField,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: ui.inputFieldBorder),
              ),
              child: TextField(
                controller: _nameController,
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: ui.headingText,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: 'e.g. Cement Bag, Local Bigha',
                  hintStyle: TextStyle(fontSize: 12.0, color: ui.faintText),
                ),
              ),
            ),
            const SizedBox(height: 14.0),
            Text(
              'Short Symbol',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                color: ui.mutedText,
              ),
            ),
            const SizedBox(height: 4.0),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
              decoration: BoxDecoration(
                color: ui.inputField,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: ui.inputFieldBorder),
              ),
              child: TextField(
                controller: _symbolController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  color: ui.headingText,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: 'e.g. bag',
                  hintStyle: TextStyle(fontSize: 12.0, color: ui.faintText),
                ),
              ),
            ),
            const SizedBox(height: 14.0),
            Text(
              '1 ${_symbolController.text.trim().isNotEmpty ? _symbolController.text.trim() : 'Custom Unit'} equals:',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                color: ui.mutedText,
              ),
            ),
            const SizedBox(height: 4.0),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 9.0),
                    decoration: BoxDecoration(
                      color: ui.inputField,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.inputFieldBorder),
                    ),
                    child: TextField(
                      controller: _ratioController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: ui.headingText,
                      ),
                      decoration: InputDecoration.collapsed(
                        hintText: 'e.g. 50',
                        hintStyle:
                            TextStyle(fontSize: 12.0, color: ui.faintText),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Builder(
                    builder: (dropdownAnchorCtx) => SpringPressable(
                      onTap: () =>
                          _openBaseUnitDropdown(dropdownAnchorCtx, ui),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 9.0),
                        decoration: BoxDecoration(
                          color: ui.inputField,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: ui.inputFieldBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${selectedBase.name} (${selectedBase.symbol})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: ui.headingText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4.0),
                            AppSvgIcon(
                              name: 'chevronDown',
                              size: 14.0,
                              color: ui.mutedText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            SpringPressable(
              feedback: FeedbackIntensity.medium,
              onTap: _handleSubmit,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11.0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ui.accentSolidBtn,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  widget.editingUnit != null
                      ? 'Update Custom Unit'
                      : 'Save Custom Unit',
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
