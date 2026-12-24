import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/feedback_service.dart';
import '../state/mandi_app_controller.dart';
import '../utils/mandi_formatters.dart';
import '../widgets/app_icon.dart';
import '../widgets/motion_primitives.dart';

class GallaShiftTallyView extends StatefulWidget {
  final MandiAppController controller;

  const GallaShiftTallyView({super.key, required this.controller});

  @override
  State<GallaShiftTallyView> createState() => _GallaShiftTallyViewState();
}

class _GallaShiftTallyViewState extends State<GallaShiftTallyView> {
  late final TextEditingController _openingController;
  late final TextEditingController _countedController;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String _entryType = 'in';
  bool _confirmReset = false;
  bool _copiedGalla = false;
  Timer? _copyTimer;

  @override
  void initState() {
    super.initState();
    _openingController =
        TextEditingController(text: widget.controller.gallaOpeningCash);
    _countedController =
        TextEditingController(text: widget.controller.gallaCountedNotesCash);
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _openingController.dispose();
    _countedController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _copyGallaSummary({
    required double numOpening,
    required double cashInTotal,
    required double cashOutTotal,
    required double expectedGalla,
    required double numCounted,
    required double difference,
  }) async {
    FeedbackService.success();
    final diffLabel = difference == 0
        ? 'हिसाब बराबर (₹0)'
        : (difference > 0
            ? '+${formatINR(difference)} अधिक'
            : '-${formatINR(difference.abs())} कम');

    final text = [
      'गल्ला / कैश शिफ्ट हिसाब',
      'शुरुआती गल्ला: ${formatINR(numOpening)}',
      'कुल आवक: +${formatINR(cashInTotal)} | कुल खर्च: -${formatINR(cashOutTotal)}',
      'अनुमानित गल्ला: ${formatINR(expectedGalla)} | गिनी गई रोकड़: ${formatINR(numCounted)}',
      'मिलान अंतर: $diffLabel',
    ].join('\n');

    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}

    _copyTimer?.cancel();
    setState(() => _copiedGalla = true);
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedGalla = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final isDark = c.isDarkEmerald;

    final numOpening =
        math.max(0.0, double.tryParse(_openingController.text) ?? 0.0);
    final numCounted =
        math.max(0.0, double.tryParse(_countedController.text) ?? 0.0);

    double cashInTotal = 0.0;
    double cashOutTotal = 0.0;
    for (final e in c.gallaEntries) {
      if (e.type == 'in') {
        cashInTotal += e.amount;
      } else {
        cashOutTotal += e.amount;
      }
    }

    final expectedGalla = numOpening + cashInTotal - cashOutTotal;
    final difference = numCounted - expectedGalla;

    Color diffBg;
    Color diffBorder;
    Color diffText;
    if (difference == 0) {
      diffBg = isDark ? const Color(0xFF083428) : const Color(0xFFECFDF5);
      diffBorder = isDark ? const Color(0xFF1E6F57) : const Color(0xFFA7F3D0);
      diffText = isDark ? const Color(0xFF34D399) : const Color(0xFF064E3B);
    } else if (difference > 0) {
      diffBg = isDark ? const Color(0xFF0D4233) : const Color(0xFFF0F9FF);
      diffBorder = isDark ? const Color(0x80FBBF24) : const Color(0xFFBAE6FD);
      diffText = isDark ? const Color(0xFFFDE68A) : const Color(0xFF0C4A6E);
    } else {
      diffBg = ui.roseSurfaceBg;
      diffBorder = ui.roseSurfaceBorder;
      diffText = ui.roseText;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      physics: const BouncingScrollPhysics(),
      children: [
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'अनुमानित गल्ला रोकड़',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ui.textMuted,
                        ),
                      ),
                      Text(
                        formatINR(expectedGalla),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: ui.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      PressScaleBox(
                        onTap: () => _copyGallaSummary(
                          numOpening: numOpening,
                          cashInTotal: cashInTotal,
                          cashOutTotal: cashOutTotal,
                          expectedGalla: expectedGalla,
                          numCounted: numCounted,
                          difference: difference,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: ui.accentPillBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ui.accentPillBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                lucideIcon: _copiedGalla
                                    ? LucideIcons.check
                                    : LucideIcons.copy,
                                fallbackIcon:
                                    _copiedGalla ? Icons.check : Icons.copy,
                                size: 14,
                                color: ui.accentPillText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'कॉपी',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: ui.accentPillText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PressScaleBox(
                        triggerHaptic: true,
                        onTap: () =>
                            setState(() => _confirmReset = !_confirmReset),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: ui.softSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                lucideIcon: LucideIcons.rotateCcw,
                                fallbackIcon: Icons.rotate_left,
                                size: 14,
                                color: ui.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'नई शिफ्ट',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: ui.textSecondary,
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
              if (_confirmReset) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECDD3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'क्या पक्का शिफ्ट रीसेट करनी है?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9F1239),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressScaleBox(
                        onTap: () {
                          c.resetGallaShift();
                          _openingController.text = '0';
                          _countedController.text = '0';
                          setState(() => _confirmReset = false);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE11D48),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'हाँ, रीसेट',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PressScaleBox(
                        triggerHaptic: true,
                        onTap: () => setState(() => _confirmReset = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: const Text(
                            'रद्द',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Divider(height: 1, color: ui.softBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF083428)
                            : const Color(0xB3ECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E6F57)
                              : const Color(0xFFD1FAE5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'कुल आवक (Cash In)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ui.accentPrice,
                            ),
                          ),
                          Text(
                            '+${formatINR(cashInTotal)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: ui.accentPrice,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ui.roseSurfaceBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ui.roseSurfaceBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'कुल खर्च (Cash Out)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ui.roseText,
                            ),
                          ),
                          Text(
                            '-${formatINR(cashOutTotal)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: ui.roseText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'शुरुआती गल्ला (₹)',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _openingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: c.updateGallaOpeningCash,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ui.textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: ui.inputBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ui.inputBorder),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'गिनी गई रोकड़ (₹)',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _countedController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: c.updateGallaCountedNotesCash,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ui.textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: ui.inputBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ui.inputBorder),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: diffBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: diffBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'गल्ला मिलान अंतर:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: diffText,
                      ),
                    ),
                    Text(
                      difference == 0
                          ? 'हिसाब बराबर (₹0)'
                          : (difference > 0
                              ? '+${formatINR(difference)} अधिक'
                              : '-${formatINR(difference.abs())} कम'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: diffText,
                      ),
                    ),
                  ],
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
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: ui.softSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: PressScaleBox(
                        triggerHaptic: true,
                        onTap: () => setState(() => _entryType = 'in'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: _entryType == 'in'
                                ? const Color(0xFF059669)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                lucideIcon: LucideIcons.plus,
                                fallbackIcon: Icons.add,
                                size: 14,
                                color: _entryType == 'in'
                                    ? Colors.white
                                    : ui.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'आवक (Cash In)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _entryType == 'in'
                                      ? Colors.white
                                      : ui.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: PressScaleBox(
                        triggerHaptic: true,
                        onTap: () => setState(() => _entryType = 'out'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: _entryType == 'out'
                                ? const Color(0xFFE11D48)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                lucideIcon: LucideIcons.minus,
                                fallbackIcon: Icons.remove,
                                size: 14,
                                color: _entryType == 'out'
                                    ? Colors.white
                                    : ui.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'खर्च (Cash Out)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _entryType == 'out'
                                      ? Colors.white
                                      : ui.textSecondary,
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                        hintText: 'राशि ₹',
                        hintStyle: TextStyle(fontSize: 12, color: ui.textMuted),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ui.inputBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _noteController,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
                        hintText: 'विवरण (जैसे किराना बिक्री / भाड़ा)',
                        hintStyle: TextStyle(fontSize: 11, color: ui.textMuted),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ui.inputBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PressScaleBox(
                pressedScale: 0.98,
                onTap: () {
                  final amt = double.tryParse(_amountController.text) ?? 0.0;
                  if (amt <= 0) return;
                  c.addGallaEntry(
                    type: _entryType,
                    amount: amt,
                    note: _noteController.text,
                  );
                  _amountController.clear();
                  _noteController.clear();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _entryType == 'in'
                        ? const Color(0xFF059669)
                        : const Color(0xFFE11D48),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _entryType == 'in' ? '+ आवक जोड़ें' : '- खर्च जोड़ें',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'आज की एंट्री (${c.gallaEntries.length})',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ui.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (c.gallaEntries.isEmpty)
          ThemedSurface(
            ui: ui,
            padding: const EdgeInsets.all(24),
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: Text(
                'अभी कोई एंट्री नहीं है।',
                style: TextStyle(fontSize: 12, color: ui.textMuted),
              ),
            ),
          )
        else
          ...c.gallaEntries.map((item) {
            final isIn = item.type == 'in';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ThemedSurface(
                ui: ui,
                borderRadius: BorderRadius.circular(12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ui.textPrimary,
                            ),
                          ),
                          Text(
                            item.mode,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: ui.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${isIn ? '+' : '-'}${formatINR(item.amount)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isIn ? ui.accentPrice : ui.roseText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
