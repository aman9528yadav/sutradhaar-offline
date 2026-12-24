import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/feedback_service.dart';
import '../state/mandi_app_controller.dart';
import '../utils/mandi_formatters.dart';
import '../widgets/app_icon.dart';
import '../widgets/motion_primitives.dart';

class LooseRateCalculatorView extends StatefulWidget {
  final MandiAppController controller;

  const LooseRateCalculatorView({super.key, required this.controller});

  @override
  State<LooseRateCalculatorView> createState() => _LooseRateCalculatorViewState();
}

class _LooseRateCalculatorViewState extends State<LooseRateCalculatorView> {
  String _labelName = 'धान / आलू तौल';
  final TextEditingController _rateController =
      TextEditingController(text: '25');
  final TextEditingController _bagsController =
      TextEditingController(text: '10');
  final TextEditingController _grossController =
      TextEditingController(text: '500');
  final TextEditingController _tareController =
      TextEditingController(text: '0.7');
  final TextEditingController _freightController =
      TextEditingController(text: '150');
  final TextEditingController _commissionController =
      TextEditingController(text: '2');
  final TextEditingController _budgetController =
      TextEditingController(text: '1000');

  bool _copiedSlip = false;
  Timer? _copyTimer;
  int? _lastAppliedPrefillTs;

  static const List<Map<String, String>> _weightPresets = [
    {'label': '5 kg', 'kg': '5'},
    {'label': '10 kg', 'kg': '10'},
    {'label': '25 kg', 'kg': '25'},
    {'label': '40 kg (कट्टा)', 'kg': '40'},
    {'label': '100 kg (1 Qtl)', 'kg': '100'},
  ];

  static const List<String> _budgetPresets = [
    '200',
    '500',
    '1000',
    '2000',
    '5000',
  ];

  @override
  void initState() {
    super.initState();
    _applyPrefillIfNeeded();
  }

  @override
  void didUpdateWidget(covariant LooseRateCalculatorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _applyPrefillIfNeeded();
  }

  void _applyPrefillIfNeeded() {
    final prefill = widget.controller.weighPrefill;
    if (prefill != null && prefill.timestamp != _lastAppliedPrefillTs) {
      _lastAppliedPrefillTs = prefill.timestamp;
      if (prefill.cropName.isNotEmpty) {
        _labelName = prefill.cropName;
      }
      if (prefill.ratePerKg.isNotEmpty) {
        _rateController.text = prefill.ratePerKg;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.controller.clearWeighPrefill();
      });
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _rateController.dispose();
    _bagsController.dispose();
    _grossController.dispose();
    _tareController.dispose();
    _freightController.dispose();
    _commissionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  String _formatCleanWeight(double val) {
    final fixed = double.parse(val.toStringAsFixed(2));
    if (fixed == fixed.roundToDouble()) {
      return fixed.round().toString();
    }
    return fixed.toString();
  }

  Future<void> _copySlip({
    required double netWeightKg,
    required double numRate,
    required int numBags,
    required double numGross,
    required double totalTareKg,
    required double numCommPct,
    required double commissionAmount,
    required double numFreight,
    required double finalNetAmount,
  }) async {
    FeedbackService.success();
    final slipText = [
      'तौल पर्ची: $_labelName',
      'सकल वज़न: ${_formatCleanWeight(numGross)} kg | बोरा: $numBags | बरदाना: -${totalTareKg.toStringAsFixed(2)} kg',
      'शुद्ध तौल: ${_formatCleanWeight(netWeightKg)} kg @ ₹${_formatCleanWeight(numRate)}/kg',
      'आढ़त (${_formatCleanWeight(numCommPct)}%): ${formatINR(commissionAmount)} | भाड़ा: ${formatINR(numFreight)}',
      'कुल देय/प्राप्य राशि: ${formatINR(finalNetAmount)}',
    ].join('\n');

    try {
      await Clipboard.setData(ClipboardData(text: slipText));
    } catch (_) {}

    _copyTimer?.cancel();
    setState(() => _copiedSlip = true);
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedSlip = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final isDark = c.isDarkEmerald;

    final numRate =
        math.max(0.0, double.tryParse(_rateController.text) ?? 0.0);
    final numBags = math.max(0, int.tryParse(_bagsController.text) ?? 0);
    final numGross =
        math.max(0.0, double.tryParse(_grossController.text) ?? 0.0);
    final numTare =
        math.max(0.0, double.tryParse(_tareController.text) ?? 0.0);
    final numFreight =
        math.max(0.0, double.tryParse(_freightController.text) ?? 0.0);
    final numCommPct =
        math.max(0.0, double.tryParse(_commissionController.text) ?? 0.0);
    final numBudget =
        math.max(0.0, double.tryParse(_budgetController.text) ?? 0.0);

    final totalTareKg = numBags * numTare;
    final netWeightKg = math.max(0.0, numGross - totalTareKg);
    final baseGoodsAmount = netWeightKg * numRate;
    final commissionAmount = (baseGoodsAmount * numCommPct) / 100.0;
    final finalNetAmount = baseGoodsAmount + commissionAmount + numFreight;
    final qtyForBudgetKg = numRate > 0 ? numBudget / numRate : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? ui.cardBg : const Color(0xFF064E3B),
            borderRadius: BorderRadius.circular(16),
            border: isDark ? Border.all(color: ui.cardBorder) : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _labelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFA7F3D0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF06281E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'शुद्ध तौल: ${_formatCleanWeight(netWeightKg)} kg',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFCD34D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      formatINR(finalNetAmount),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFCD34D),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressScaleBox(
                    onTap: () => _copySlip(
                      netWeightKg: netWeightKg,
                      numRate: numRate,
                      numBags: numBags,
                      numGross: numGross,
                      totalTareKg: totalTareKg,
                      numCommPct: numCommPct,
                      commissionAmount: commissionAmount,
                      numFreight: numFreight,
                      finalNetAmount: finalNetAmount,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF06281E)
                            : const Color(0xFF065F46),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E6F57)
                              : const Color(0xFF047857),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            lucideIcon: _copiedSlip
                                ? LucideIcons.check
                                : LucideIcons.copy,
                            fallbackIcon:
                                _copiedSlip ? Icons.check : Icons.copy,
                            size: 14,
                            color: _copiedSlip
                                ? const Color(0xFF6EE7B7)
                                : const Color(0xFFFCD34D),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _copiedSlip ? 'कॉपी हो गया' : 'हिसाब कॉपी करें',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFECFDF5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'सकल वज़न',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xBFE6FFFA),
                        ),
                      ),
                      Text(
                        '${_grossController.text.isEmpty ? '0' : _grossController.text} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD1FAE5),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'बरदाना कटौती',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xBFE6FFFA),
                        ),
                      ),
                      Text(
                        '-${totalTareKg.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFDA4AF),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'आढ़त + भाड़ा',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xBFE6FFFA),
                        ),
                      ),
                      Text(
                        '+${formatINR(commissionAmount + numFreight)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD1FAE5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ThemedSurface(
          ui: ui,
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppIcon(
                    lucideIcon: LucideIcons.package,
                    fallbackIcon: Icons.inventory_2,
                    size: 16,
                    color: ui.accentPrice,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'तौल, बोरा/कट्टा व खर्च विवरण',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ui.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'दर (₹ प्रति kg)',
                      controller: _rateController,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'बोरा / कट्टा संख्या',
                      controller: _bagsController,
                      integerOnly: true,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'सकल वज़न (kg)',
                      controller: _grossController,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'प्रति बोरा बरदाना (kg)',
                      controller: _tareController,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'आढ़त / कमीशन (%)',
                      controller: _commissionController,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CalcField(
                      ui: ui,
                      label: 'भाड़ा / तुलाई (₹)',
                      controller: _freightController,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _weightPresets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final preset = _weightPresets[idx];
                    return PressScaleBox(
                      triggerHaptic: true,
                      onTap: () {
                        _grossController.text = preset['kg']!;
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ui.softSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          preset['label']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ui.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ThemedSurface(
          ui: ui,
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppIcon(
                        lucideIcon: LucideIcons.calculator,
                        fallbackIcon: Icons.calculate,
                        size: 16,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : const Color(0xFF4338CA),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'रकम से तौल निकालें (₹ → kg)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ui.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    qtyForBudgetKg >= 1
                        ? '${qtyForBudgetKg.toStringAsFixed(2)} kg'
                        : '${(qtyForBudgetKg * 1000).round()} g',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFF3730A3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _budgetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: ui.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: ui.inputBg,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  hintText: 'रकम ₹ में लिखें',
                  hintStyle: TextStyle(fontSize: 12, color: ui.textMuted),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: ui.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF10B981)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: _budgetPresets.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final amt = entry.value;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: idx == 0 ? 0 : 6),
                      child: PressScaleBox(
                        triggerHaptic: true,
                        onTap: () {
                          _budgetController.text = amt;
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF125240)
                                : const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '₹$amt',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFF1E1B4B),
                            ),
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
    );
  }
}

class _CalcField extends StatelessWidget {
  final AppThemeTokens ui;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool integerOnly;

  const _CalcField({
    required this.ui,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.integerOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ui.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: integerOnly
              ? TextInputType.number
              : const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: ui.textPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: ui.inputBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: ui.inputBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF10B981)),
            ),
          ),
        ),
      ],
    );
  }
}
