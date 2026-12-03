import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mandi_seed_data.dart';
import '../models/mandi_models.dart';
import '../services/feedback_service.dart';
import '../state/mandi_app_controller.dart';
import '../utils/mandi_formatters.dart';
import '../widgets/app_icon.dart';
import '../widgets/motion_primitives.dart';
import '../widgets/themed_dropdown.dart';

class MandiCompareTabView extends StatefulWidget {
  final MandiAppController controller;

  const MandiCompareTabView({super.key, required this.controller});

  @override
  State<MandiCompareTabView> createState() => _MandiCompareTabViewState();
}

class _MandiCompareTabViewState extends State<MandiCompareTabView> {
  String _selectedCrop = 'धान';
  String _selectedVariety = '';
  String _leftDistrict = 'मैनपुरी';
  String _leftMandi = 'बेवर मंडी';
  String _rightDistrict = 'कन्नौज';
  String _rightMandi = 'मैनपुरी मुख्य मंडी';

  final TextEditingController _freightController =
      TextEditingController(text: '60');
  final TextEditingController _qtlController = TextEditingController(text: '10');

  @override
  void initState() {
    super.initState();
    _leftDistrict = widget.controller.selectedDistrict;
    final districts = widget.controller.availableDistricts;
    _rightDistrict = districts.firstWhere(
      (d) => d != _leftDistrict,
      orElse: () => _leftDistrict,
    );
  }

  @override
  void dispose() {
    _freightController.dispose();
    _qtlController.dispose();
    super.dispose();
  }

  MandiRateRecord? _resolveSideRate(
    List<MandiRateRecord> stateRows,
    String distName,
    String mandiName,
    String crop,
    String variety,
  ) {
    final matches = stateRows.where((r) {
      return r.district == distName &&
          r.commodity == crop &&
          (variety.isEmpty || r.variety == variety) &&
          (mandiName == 'सभी मंडियाँ' || r.market == mandiName);
    }).toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.modalPrice.compareTo(a.modalPrice));
    return matches.first;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final isDark = c.isDarkEmerald;

    final stateRows =
        c.mandiRates.where((r) => r.state == c.selectedState).toList();

    final cropSet = <String>{};
    for (final r in stateRows) {
      if (r.commodity.isNotEmpty) cropSet.add(r.commodity);
    }
    final cropOptions = cropSet.isEmpty ? ['धान'] : cropSet.toList();
    final activeCrop =
        cropOptions.contains(_selectedCrop) ? _selectedCrop : cropOptions.first;

    final varietySet = <String>{};
    for (final r in stateRows) {
      if (r.commodity == activeCrop && r.variety.isNotEmpty) {
        varietySet.add(r.variety);
      }
    }
    final varietyOptions = varietySet.toList();
    final activeVariety = varietyOptions.isEmpty
        ? ''
        : (varietyOptions.contains(_selectedVariety)
            ? _selectedVariety
            : varietyOptions.first);

    final districts = c.availableDistricts;
    final activeLeftDist =
        districts.contains(_leftDistrict) ? _leftDistrict : districts.first;
    final leftMandis = [
      'सभी मंडियाँ',
      ...(kStateDistricts[c.selectedState]?.subMandis[activeLeftDist] ??
          ['$activeLeftDist मुख्य मंडी']),
    ];
    final activeLeftMandi =
        leftMandis.contains(_leftMandi) ? _leftMandi : leftMandis.first;

    final fallbackRightDist = districts.firstWhere(
      (d) => d != activeLeftDist,
      orElse: () => activeLeftDist,
    );
    final activeRightDist = districts.contains(_rightDistrict)
        ? _rightDistrict
        : fallbackRightDist;
    final rightMandis = [
      'सभी मंडियाँ',
      ...(kStateDistricts[c.selectedState]?.subMandis[activeRightDist] ??
          ['$activeRightDist मुख्य मंडी']),
    ];
    final activeRightMandi =
        rightMandis.contains(_rightMandi) ? _rightMandi : rightMandis.first;

    final leftRecord = _resolveSideRate(
      stateRows,
      activeLeftDist,
      activeLeftMandi,
      activeCrop,
      activeVariety,
    );
    final rightRecord = _resolveSideRate(
      stateRows,
      activeRightDist,
      activeRightMandi,
      activeCrop,
      activeVariety,
    );

    final int? sideDiff = (leftRecord != null && rightRecord != null)
        ? leftRecord.modalPrice - rightRecord.modalPrice
        : null;

    final freightNum =
        math.max(0.0, double.tryParse(_freightController.text) ?? 0.0);
    final qtlNum = math.max(0.0, double.tryParse(_qtlController.text) ?? 0.0);

    final double? leftNetTotal = leftRecord != null
        ? math.max(0.0, leftRecord.modalPrice - freightNum) * qtlNum
        : null;
    final double? rightNetTotal = rightRecord != null
        ? math.max(0.0, rightRecord.modalPrice - freightNum) * qtlNum
        : null;

    final comparisonRows = stateRows
        .where((r) =>
            r.commodity == activeCrop &&
            (activeVariety.isEmpty || r.variety == activeVariety))
        .toList()
      ..sort((a, b) => b.modalPrice.compareTo(a.modalPrice));

    final bestPrice =
        comparisonRows.isNotEmpty ? comparisonRows.first.modalPrice : 0;
    final lowestPrice =
        comparisonRows.isNotEmpty ? comparisonRows.last.modalPrice : 0;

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'मंडी से मंडी भाव तुलना',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: ui.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'पहले फ़सल व किस्म चुनें, फिर दो ज़िलों या उप-मंडियों की तुलना करें',
                          style: TextStyle(
                            fontSize: 11,
                            color: ui.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppIcon(
                    lucideIcon: LucideIcons.barChart3,
                    fallbackIcon: Icons.bar_chart,
                    size: 20,
                    color: ui.accentPrice,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. फ़सल चुनें',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ThemedDropdown(
                          ui: ui,
                          value: activeCrop,
                          items: cropOptions,
                          onChanged: (nextCrop) {
                            FeedbackService.selection();
                            setState(() {
                              _selectedCrop = nextCrop;
                              _selectedVariety = '';
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2. किस्म चुनें',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ThemedDropdown(
                          ui: ui,
                          value: activeVariety,
                          items: varietyOptions.isEmpty ? [''] : varietyOptions,
                          onChanged: (nextVar) {
                            FeedbackService.selection();
                            setState(() => _selectedVariety = nextVar);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'दो ज़िलों या उप-मंडियों की तुलना ($activeCrop • ${activeVariety.isEmpty ? 'सभी' : activeVariety})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ui.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                              ? const Color(0xFF165B47)
                              : const Color(0xCCA7F3D0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'पहला स्थान (A)',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: ui.accentPrice,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ThemedDropdown(
                            ui: ui,
                            value: activeLeftDist,
                            items: districts,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            borderRadius: 8,
                            onChanged: (nextD) {
                              setState(() {
                                _leftDistrict = nextD;
                                final yards = kStateDistricts[c.selectedState]
                                        ?.subMandis[nextD] ??
                                    ['$nextD मुख्य मंडी'];
                                _leftMandi = yards.first;
                              });
                              c.setDistrictSelection(nextD, fetchRates: false);
                            },
                          ),
                          const SizedBox(height: 6),
                          ThemedDropdown(
                            ui: ui,
                            value: activeLeftMandi,
                            items: leftMandis,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            borderRadius: 8,
                            onChanged: (nextM) {
                              FeedbackService.selection();
                              setState(() => _leftMandi = nextM);
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            leftRecord?.market ?? 'भाव उपलब्ध नहीं',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: ui.textMuted),
                          ),
                          Text(
                            leftRecord != null
                                ? formatRateValue(
                                    leftRecord.modalPrice, c.priceUnit)
                                : '—',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: ui.accentPrice,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF083428)
                            : const Color(0xB3EEF2FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E6F57)
                              : const Color(0xCCC7D2FE),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'दूसरा स्थान (B)',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFF3730A3),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ThemedDropdown(
                            ui: ui,
                            value: activeRightDist,
                            items: districts,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            borderRadius: 8,
                            onChanged: (nextD) {
                              FeedbackService.selection();
                              setState(() {
                                _rightDistrict = nextD;
                                final yards = kStateDistricts[c.selectedState]
                                        ?.subMandis[nextD] ??
                                    ['$nextD मुख्य मंडी'];
                                _rightMandi = yards.first;
                              });
                            },
                          ),
                          const SizedBox(height: 6),
                          ThemedDropdown(
                            ui: ui,
                            value: activeRightMandi,
                            items: rightMandis,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            borderRadius: 8,
                            onChanged: (nextM) {
                              FeedbackService.selection();
                              setState(() => _rightMandi = nextM);
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            rightRecord?.market ?? 'भाव उपलब्ध नहीं',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: ui.textMuted),
                          ),
                          Text(
                            rightRecord != null
                                ? formatRateValue(
                                    rightRecord.modalPrice, c.priceUnit)
                                : '—',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFF3730A3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (sideDiff != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF083428)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0x80FBBF24)
                          : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'A और B का भाव अंतर:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        sideDiff == 0
                            ? 'दोनों स्थानों पर बराबर भाव'
                            : (sideDiff > 0
                                ? 'A में ${formatRateValue(sideDiff, c.priceUnit)} अधिक'
                                : 'B में ${formatRateValue(sideDiff.abs(), c.priceUnit)} अधिक'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ui.softSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ui.softBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'भाड़ा काटकर शुद्ध हाथ में रकम',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ui.textPrimary,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'भाड़ा ₹/Qtl:',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: ui.textMuted,
                              ),
                            ),
                            const SizedBox(width: 4),
                            SizedBox(
                              width: 54,
                              height: 24,
                              child: TextField(
                                controller: _freightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textAlign: TextAlign.right,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: ui.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: ui.inputBg,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide:
                                        BorderSide(color: ui.inputBorder),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Qtl:',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: ui.textMuted,
                              ),
                            ),
                            const SizedBox(width: 4),
                            SizedBox(
                              width: 46,
                              height: 24,
                              child: TextField(
                                controller: _qtlController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textAlign: TextAlign.right,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: ui.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: ui.inputBg,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide:
                                        BorderSide(color: ui.inputBorder),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (leftNetTotal != null && rightNetTotal != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: ui.cardBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ui.softBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'A शुद्ध (${_qtlController.text.isEmpty ? '0' : _qtlController.text} Qtl)',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: ui.textMuted,
                                    ),
                                  ),
                                  Text(
                                    formatINR(leftNetTotal),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: ui.accentPrice,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: ui.cardBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ui.softBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'B शुद्ध (${_qtlController.text.isEmpty ? '0' : _qtlController.text} Qtl)',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: ui.textMuted,
                                    ),
                                  ),
                                  Text(
                                    formatINR(rightNetTotal),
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
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (comparisonRows.length > 1) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ui.softSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ui.softBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'सभी मंडियों में अधिकतम-न्यूनतम अंतर:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ui.textSecondary,
                        ),
                      ),
                      Text(
                        formatRateValue(
                          math.max(0, bestPrice - lowestPrice),
                          c.priceUnit,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ui.accentPrice,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(comparisonRows.length, (idx) {
          final row = comparisonRows[idx];
          final isHighest = idx == 0 && comparisonRows.length > 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ThemedSurface(
              ui: ui,
              borderRadius: BorderRadius.circular(16),
              borderColor: isHighest ? ui.accentPillBorder : ui.cardBorder,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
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
                              row.market,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ui.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ui.softSurface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                row.district,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: ui.textMuted,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ui.indigoChipBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: ui.indigoChipBorder),
                              ),
                              child: Text(
                                row.mandiNo.isNotEmpty
                                    ? row.mandiNo
                                    : getDistrictMandiNo(row.district),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: ui.indigoChipText,
                                ),
                              ),
                            ),
                            if (isHighest)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ui.accentPillBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'सबसे अधिक भाव',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: ui.accentPillText,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'न्यूनतम ${formatRateValue(row.minPrice, c.priceUnit)} • अधिकतम ${formatRateValue(row.maxPrice, c.priceUnit)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: ui.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRateValue(row.modalPrice, c.priceUnit),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: ui.accentPrice,
                        ),
                      ),
                      const SizedBox(height: 2),
                      GestureDetector(
                        onTap: () => c.openWeighWithRate(row),
                        child: Text(
                          'तौल में भेजें →',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFFFCD34D)
                                : const Color(0xFF4338CA),
                          ),
                        ),
                      ),
                    ],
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
