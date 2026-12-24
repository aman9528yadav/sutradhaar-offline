import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mandi_seed_data.dart';
import '../models/mandi_models.dart';
import '../services/feedback_service.dart';
import '../state/mandi_app_controller.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/mandi_formatters.dart';
import '../widgets/app_icon.dart';
import '../widgets/mandi_date_picker.dart';
import '../widgets/motion_primitives.dart';
import '../widgets/themed_dropdown.dart';

class MandiRatesTabView extends StatefulWidget {
  final MandiAppController controller;

  const MandiRatesTabView({super.key, required this.controller});

  @override
  State<MandiRatesTabView> createState() => _MandiRatesTabViewState();
}

class _MandiRatesTabViewState extends State<MandiRatesTabView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _buyerNameController = TextEditingController();
  final TextEditingController _buyerPhoneController = TextEditingController();
  final TextEditingController _buyerCropController =
      TextEditingController(text: 'धान / आलू');
  final TextEditingController _alertDraftController = TextEditingController();

  String _searchTerm = '';
  String _selectedCategory = 'सभी';
  String _selectedCropFilter = 'सभी फ़सलें';
  String _selectedVarietyFilter = 'सभी किस्में';
  bool _onlyFavorites = false;
  String _sortOrder = 'high';
  String? _editingAlertKey;
  String? _expandedTipId;
  bool _showBuyerBox = false;

  late final AnimationController _refreshSpinController;

  static const List<String> _categories = [
    'सभी',
    'अनाज',
    'तिलहन',
    'सब्ज़ी',
    'मसाला',
  ];

  @override
  void initState() {
    super.initState();
    _refreshSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    if (widget.controller.isRefreshing) {
      _refreshSpinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant MandiRatesTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller.isRefreshing && !_refreshSpinController.isAnimating) {
      _refreshSpinController.repeat();
    } else if (!widget.controller.isRefreshing &&
        _refreshSpinController.isAnimating) {
      _refreshSpinController.stop();
      _refreshSpinController.reset();
    }
  }

  @override
  void dispose() {
    _refreshSpinController.dispose();
    _searchController.dispose();
    _buyerNameController.dispose();
    _buyerPhoneController.dispose();
    _buyerCropController.dispose();
    _alertDraftController.dispose();
    super.dispose();
  }

  Future<void> _launchPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (clean.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: clean));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('फ़ोन नंबर कॉपी किया गया: $clean')),
    );
  }

  void _clearAllFilters() {
    FeedbackService.lightTap();
    _searchController.clear();
    setState(() {
      _searchTerm = '';
      _selectedCategory = 'सभी';
      _selectedCropFilter = 'सभी फ़सलें';
      _selectedVarietyFilter = 'सभी किस्में';
      _onlyFavorites = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final ui = c.ui;
    final isDark = c.isDarkEmerald;

    final districtRecords = c.mandiRates
        .where((r) =>
            r.state == c.selectedState && r.district == c.selectedDistrict)
        .toList();

    final cropSet = <String>{};
    for (final r in districtRecords) {
      if (r.commodity.isNotEmpty) cropSet.add(r.commodity);
    }
    final cropOptions = ['सभी फ़सलें', ...cropSet];
    final activeCropFilter =
        cropOptions.contains(_selectedCropFilter) ? _selectedCropFilter : 'सभी फ़सलें';

    final varietySet = <String>{};
    for (final r in districtRecords) {
      if (activeCropFilter == 'सभी फ़सलें' || r.commodity == activeCropFilter) {
        if (r.variety.isNotEmpty) varietySet.add(r.variety);
      }
    }
    final varietyOptions = ['सभी किस्में', ...varietySet];
    final activeVarietyFilter = varietyOptions.contains(_selectedVarietyFilter)
        ? _selectedVarietyFilter
        : 'सभी किस्में';

    final weatherNote = kDistrictWeatherAdvisory[c.selectedDistrict] ??
        '${c.selectedDistrict} मंडी में ताज़ा आवक व मौसम अनुसार फ़सल सुखाकर लाएँ।';
    final officeContact = getDistrictOfficeContact(c.selectedDistrict);

    final matchingBuyers = c.localBuyers
        .where((b) =>
            b.district == c.selectedDistrict &&
            (c.selectedSubMandi == 'सभी मंडियाँ' ||
                b.subMandi == c.selectedSubMandi ||
                b.subMandi == 'सभी मंडियाँ'))
        .toList();

    final q = _searchTerm.trim().toLowerCase();
    final filteredRates = districtRecords.where((r) {
      if (c.selectedSubMandi != 'सभी मंडियाँ' &&
          r.market != c.selectedSubMandi) {
        return false;
      }
      if (_selectedCategory != 'सभी' && r.category != _selectedCategory) {
        return false;
      }
      if (activeCropFilter != 'सभी फ़सलें' &&
          r.commodity != activeCropFilter) {
        return false;
      }
      if (activeVarietyFilter != 'सभी किस्में' &&
          r.variety != activeVarietyFilter) {
        return false;
      }
      if (_onlyFavorites && !c.favoriteKeys.contains(r.pairKey)) {
        return false;
      }
      if (q.isEmpty) return true;
      return r.commodity.toLowerCase().contains(q) ||
          r.variety.toLowerCase().contains(q) ||
          r.market.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        if (_sortOrder == 'low') return a.modalPrice.compareTo(b.modalPrice);
        if (_sortOrder == 'name') {
          return '${a.commodity} ${a.variety}'
              .compareTo('${b.commodity} ${b.variety}');
        }
        return b.modalPrice.compareTo(a.modalPrice);
      });

    final hasActiveFilters = _searchTerm.trim().isNotEmpty ||
        _selectedCategory != 'सभी' ||
        activeCropFilter != 'सभी फ़सलें' ||
        activeVarietyFilter != 'सभी किस्में' ||
        _onlyFavorites;

    final todayIso = getCurrentLocalIsoDate(c.liveNow);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      physics: const BouncingScrollPhysics(),
      children: [
        if (c.statusBanner != null) ...[
          _buildStatusBanner(c.statusBanner!, ui, isDark, c.dismissBanner),
          const SizedBox(height: 12),
        ],
        ThemedSurface(
          ui: ui,
          padding: const EdgeInsets.all(14),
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
                        lucideIcon: LucideIcons.mapPin,
                        fallbackIcon: Icons.location_on,
                        size: 14,
                        color: ui.accentPrice,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'राज्य व ज़िला चुनें',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ui.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      PressScaleBox(
                        onTap: () => c.setActiveTab(MainNavTab.compare),
                        triggerHaptic: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ui.indigoChipBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: ui.indigoChipBorder),
                          ),
                          child: Text(
                            'मंडी तुलना',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: ui.indigoChipText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PressScaleBox(
                        onTap: c.isRefreshing ? null : c.refreshNow,
                        child: Opacity(
                          opacity: c.isRefreshing ? 0.5 : 1.0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ui.accentPillBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: ui.accentPillBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                RotationTransition(
                                  turns: _refreshSpinController,
                                  child: AppIcon(
                                    lucideIcon: LucideIcons.refreshCw,
                                    fallbackIcon: Icons.refresh,
                                    size: 12,
                                    color: ui.accentPillText,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  c.isRefreshing ? 'अपडेट...' : 'रीफ़्रेश',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: ui.accentPillText,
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'राज्य',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ThemedDropdown(
                          ui: ui,
                          value: c.selectedState,
                          items: kStateDistricts.keys.toList(),
                          onChanged: c.setStateSelection,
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
                          'ज़िला',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: ui.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ThemedDropdown(
                          ui: ui,
                          value: c.selectedDistrict,
                          items: c.availableDistricts,
                          onChanged: (d) => c.setDistrictSelection(d),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: PressScaleBox(
                      pressedScale: 0.98,
                      triggerHaptic: true,
                      onTap: () async {
                        final pickedIso = await showMandiDatePicker(
                          context: context,
                          ui: ui,
                          currentIsoDate: c.selectedDate,
                        );
                        if (pickedIso != null) {
                          c.setDateSelection(pickedIso);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: ui.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ui.inputBorder),
                        ),
                        child: Row(
                          children: [
                            AppIcon(
                              lucideIcon: LucideIcons.calendar,
                              fallbackIcon: Icons.calendar_today,
                              size: 14,
                              color: ui.accentPrice,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'तारीख:',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: ui.textMuted,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${formatIsoToDisplayDate(c.selectedDate)} (${c.selectedDate})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: ui.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressScaleBox(
                    triggerHaptic: true,
                    onTap: () => c.setDateSelection(todayIso),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: c.selectedDate == todayIso
                            ? ui.activeChipBg
                            : ui.softSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: c.selectedDate == todayIso
                              ? ui.activeChipBorder
                              : ui.softBorder,
                        ),
                      ),
                      child: Text(
                        'ताज़ा (${formatIsoToDisplayDate(todayIso).substring(0, 6)})',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: c.selectedDate == todayIso
                              ? ui.activeChipText
                              : ui.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'उप-मंडी / केंद्र (${c.selectedDistrict} • ${getDistrictMandiNo(c.selectedDistrict)})',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: ui.textMuted,
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: c.availableSubMandis.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, index) {
                    final yard = c.availableSubMandis[index];
                    final active = c.selectedSubMandi == yard;
                    return PressScaleBox(
                      triggerHaptic: true,
                      onTap: () => c.setSubMandiSelection(yard),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? ui.activeChipBg : ui.softSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active ? ui.activeChipBorder : ui.softBorder,
                          ),
                        ),
                        child: Text(
                          yard,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: active ? ui.activeChipText : ui.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: ui.softSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ui.softBorder),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 10),
                          AppIcon(
                            lucideIcon: LucideIcons.search,
                            fallbackIcon: Icons.search,
                            size: 14,
                            color: ui.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) =>
                                  setState(() => _searchTerm = val),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: ui.textPrimary,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                hintText:
                                    'फ़सल या किस्म खोजें (2652, 1692, New Holland)...',
                                hintStyle: TextStyle(
                                  fontSize: 11,
                                  color: ui.textMuted,
                                ),
                              ),
                            ),
                          ),
                          if (_searchTerm.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchTerm = '');
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: AppIcon(
                                  lucideIcon: LucideIcons.x,
                                  fallbackIcon: Icons.close,
                                  size: 14,
                                  color: ui.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PressScaleBox(
                    triggerHaptic: true,
                    onTap: () {
                      setState(() {
                        _sortOrder = _sortOrder == 'high'
                            ? 'low'
                            : (_sortOrder == 'low' ? 'name' : 'high');
                      });
                    },
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: ui.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ui.softBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            lucideIcon: LucideIcons.arrowUpDown,
                            fallbackIcon: Icons.swap_vert,
                            size: 12,
                            color: ui.accentPrice,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _sortOrder == 'high'
                                ? 'भाव ↑'
                                : (_sortOrder == 'low' ? 'भाव ↓' : 'नाम'),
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
                  const SizedBox(width: 6),
                  PressScaleBox(
                    triggerHaptic: true,
                    onTap: c.togglePriceUnit,
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ui.amberBadgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        c.priceUnit == 'Qtl' ? '₹ / Qtl' : '₹ / kg',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ui.amberBadgeText,
                        ),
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
                          value: activeCropFilter,
                          items: cropOptions,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          onChanged: (nextCrop) {
                            FeedbackService.selection();
                            setState(() {
                              _selectedCropFilter = nextCrop;
                              _selectedVarietyFilter = 'सभी किस्में';
                            });
                          },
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
                          value: activeVarietyFilter,
                          items: varietyOptions,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          onChanged: (nextVar) {
                            FeedbackService.selection();
                            setState(() => _selectedVarietyFilter = nextVar);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 28,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    PressScaleBox(
                      triggerHaptic: true,
                      onTap: () => setState(() => _onlyFavorites = !_onlyFavorites),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _onlyFavorites
                              ? const Color(0xFFFBBF24)
                              : ui.cardBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _onlyFavorites
                                ? const Color(0xFFFBBF24)
                                : ui.cardBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              lucideIcon: LucideIcons.star,
                              fallbackIcon: Icons.star,
                              size: 12,
                              color: _onlyFavorites
                                  ? const Color(0xFF020617)
                                  : ui.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'पसंदीदा (${c.favoriteKeys.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _onlyFavorites
                                    ? const Color(0xFF020617)
                                    : ui.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ..._categories.map((cat) {
                      final active = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: PressScaleBox(
                          triggerHaptic: true,
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? ui.activeChipBg : ui.cardBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active
                                    ? ui.activeChipBorder
                                    : ui.cardBorder,
                              ),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: active ? ui.activeChipText : ui.textMuted,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (hasActiveFilters) ...[
              PressScaleBox(
                onTap: _clearAllFilters,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: ui.roseSurfaceBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ui.roseSurfaceBorder),
                  ),
                  child: Text(
                    'फ़िल्टर साफ़ करें',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: ui.roseText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              '${filteredRates.length} भाव',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ui.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: ui.advisoryBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ui.advisoryBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: ui.advisoryText,
                    ),
                    children: [
                      TextSpan(
                        text: 'मौसम व मंडी सलाह (${c.selectedDistrict}): ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: weatherNote),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PressScaleBox(
                triggerHaptic: true,
                onTap: () => _launchPhone('18001801551'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? ui.inputBg : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ui.advisoryBorder),
                  ),
                  child: Text(
                    'किसान: 1800-180-1551',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isDark ? ui.accentPrice : const Color(0xFF042F2E),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ThemedSurface(
          ui: ui,
          padding: const EdgeInsets.all(12),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => _launchPhone(officeContact.phone),
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: ui.textPrimary,
                              ),
                              children: [
                                TextSpan(text: '${officeContact.officeLabel} • '),
                                TextSpan(
                                  text: officeContact.phone,
                                  style: TextStyle(
                                    color: ui.accentPrice,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          officeContact.note,
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.35,
                            color: ui.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressScaleBox(
                    triggerHaptic: true,
                    onTap: () => setState(() => _showBuyerBox = !_showBuyerBox),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ui.indigoChipBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: ui.indigoChipBorder),
                      ),
                      child: Text(
                        _showBuyerBox
                            ? 'बंद करें'
                            : '+ खरीदार (${matchingBuyers.length})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ui.indigoChipText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: !_showBuyerBox
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Divider(height: 1, color: ui.softBorder),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniInput(
                                    ui: ui,
                                    controller: _buyerNameController,
                                    hint: 'स्थानीय खरीदार का नाम',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _MiniInput(
                                    ui: ui,
                                    controller: _buyerPhoneController,
                                    hint: 'फ़ोन नंबर',
                                    keyboardType: TextInputType.phone,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniInput(
                                    ui: ui,
                                    controller: _buyerCropController,
                                    hint: 'खरीद फ़सल (जैसे धान 1692, आलू)',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                PressScaleBox(
                                  onTap: () {
                                    if (_buyerNameController.text
                                            .trim()
                                            .isEmpty ||
                                        _buyerPhoneController.text
                                            .trim()
                                            .isEmpty) {
                                      return;
                                    }
                                    c.addLocalBuyer(
                                      name: _buyerNameController.text,
                                      phone: _buyerPhoneController.text,
                                      cropFocus: _buyerCropController.text,
                                      district: c.selectedDistrict,
                                      subMandi: c.selectedSubMandi,
                                    );
                                    _buyerNameController.clear();
                                    _buyerPhoneController.clear();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF065F46),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'सहेजें',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (matchingBuyers.isEmpty)
                              Text(
                                '${c.selectedDistrict} (${c.selectedSubMandi}) के लिए अभी कोई व्यक्तिगत खरीदार नंबर सहेजा नहीं गया है।',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: ui.textMuted,
                                ),
                              )
                            else
                              ...matchingBuyers.map((buyer) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ui.softSurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: ui.softBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () =>
                                                  _launchPhone(buyer.phone),
                                              child: Text.rich(
                                                TextSpan(
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    color: ui.textPrimary,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text: '${buyer.name} • ',
                                                    ),
                                                    TextSpan(
                                                      text: buyer.phone,
                                                      style: TextStyle(
                                                        color: ui.accentPrice,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${buyer.cropFocus} • ${buyer.subMandi}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: ui.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => c.deleteLocalBuyer(buyer.id),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            'हटाएँ',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: ui.roseText,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filteredRates.isEmpty)
          ThemedSurface(
            ui: ui,
            padding: const EdgeInsets.all(28),
            borderRadius: BorderRadius.circular(16),
            child: Column(
              children: [
                AppIcon(
                  lucideIcon: LucideIcons.wheat,
                  fallbackIcon: Icons.grass,
                  size: 32,
                  color: ui.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'कोई भाव नहीं मिला',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ui.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'खोज शब्द या फ़िल्टर बदलकर पुनः देखें।',
                  style: TextStyle(
                    fontSize: 12,
                    color: ui.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredRates.map((item) => _buildRateCard(item, c, ui, isDark)),
      ],
    );
  }

  Widget _buildStatusBanner(
    StatusBannerMessage banner,
    AppThemeTokens ui,
    bool isDark,
    VoidCallback onDismiss,
  ) {
    Color bg;
    Color border;
    Color text;
    if (banner.type == 'live') {
      bg = isDark ? const Color(0xFF0D4233) : const Color(0xFFECFDF5);
      border = isDark ? const Color(0xFF1E6F57) : const Color(0xFFA7F3D0);
      text = isDark ? const Color(0xFFD1FAE5) : const Color(0xFF064E3B);
    } else if (banner.type == 'offline') {
      bg = isDark ? const Color(0xFF123A2E) : const Color(0xFFFFFBEB);
      border =
          isDark ? const Color(0x80FBBF24) : const Color(0xFFFDE68A);
      text = isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F);
    } else {
      bg = isDark ? const Color(0xFF0D4233) : const Color(0xFFF0F9FF);
      border = isDark ? const Color(0xFF1E6F57) : const Color(0xFFBAE6FD);
      text = isDark ? const Color(0xFFA7F3D0) : const Color(0xFF0C4A6E);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              banner.text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDismiss,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AppIcon(
                lucideIcon: LucideIcons.x,
                fallbackIcon: Icons.close,
                size: 14,
                color: text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRateCard(
    MandiRateRecord item,
    MandiAppController c,
    AppThemeTokens ui,
    bool isDark,
  ) {
    final isUp = item.trend == 'up';
    final isFav = c.favoriteKeys.contains(item.pairKey);
    final savedTargetQtl = c.targetAlerts[item.pairKey] ?? 0;
    final isTargetHit = savedTargetQtl > 0 && item.modalPrice >= savedTargetQtl;
    final isEditingAlert = _editingAlertKey == item.pairKey;
    final isTipOpen = _expandedTipId == item.id;
    final seasonTip = kCropSeasonTips[item.commodity] ??
        '${item.commodity} (${item.variety}) की ताज़ा मंडी आवक व बोली दर देखें।';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ThemedSurface(
        ui: ui,
        borderRadius: BorderRadius.circular(16),
        borderColor: isTargetHit ? const Color(0xFFFBBF24) : ui.cardBorder,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                            item.commodity,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: ui.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: ui.indigoChipBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: ui.indigoChipBorder),
                            ),
                            child: Text(
                              item.variety,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ui.indigoChipText,
                              ),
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
                              item.category,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: ui.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (isTargetHit) ...[
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: ui.amberBadgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'लक्ष्य पार! (≥ ${formatRateValue(savedTargetQtl, c.priceUnit)})',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: ui.amberBadgeText,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            item.market,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ui.accentPrice,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: ui.accentPillBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: ui.accentPillBorder),
                            ),
                            child: Text(
                              item.mandiNo.isNotEmpty
                                  ? item.mandiNo
                                  : getDistrictMandiNo(item.district),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: ui.accentPillText,
                              ),
                            ),
                          ),
                          Text(
                            '• आवक: ${item.arrivalQtl} Qtl',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: ui.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          AppIcon(
                            lucideIcon: LucideIcons.calendar,
                            fallbackIcon: Icons.calendar_today,
                            size: 12,
                            color: ui.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.arrivalDate,
                            style: TextStyle(
                              fontSize: 11,
                              color: ui.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PressScaleBox(
                      triggerHaptic: true,
                      onTap: () => c.toggleFavorite(item.commodity, item.variety),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isFav
                              ? const Color(0xFFFEF3C7)
                              : ui.softSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isFav
                                ? const Color(0xFFFCD34D)
                                : ui.softBorder,
                          ),
                        ),
                        child: AppIcon(
                          lucideIcon: LucideIcons.star,
                          fallbackIcon: Icons.star,
                          size: 14,
                          color: isFav
                              ? const Color(0xFFD97706)
                              : ui.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatRateValue(item.modalPrice, c.priceUnit),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ui.accentPrice,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              lucideIcon: isUp
                                  ? LucideIcons.trendingUp
                                  : LucideIcons.trendingDown,
                              fallbackIcon: isUp
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 12,
                              color: isUp ? ui.accentPrice : ui.roseText,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${isUp ? '+' : '-'}${item.changePct}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isUp ? ui.accentPrice : ui.roseText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: ui.softSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ui.softBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'न्यूनतम',
                            style: TextStyle(fontSize: 10, color: ui.textMuted),
                          ),
                          Text(
                            formatRateValue(item.minPrice, c.priceUnit),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ui.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'अधिकतम',
                            style: TextStyle(fontSize: 10, color: ui.textMuted),
                          ),
                          Text(
                            formatRateValue(item.maxPrice, c.priceUnit),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ui.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  PressScaleBox(
                    onTap: () => c.openWeighWithRate(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF125240)
                            : const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'तौल करें →',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFF34D399)
                              : const Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF083428)
                    : const Color(0xB3ECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF165B47)
                      : const Color(0xB3A7F3D0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() {
                              _expandedTipId =
                                  isTipOpen ? null : item.id;
                            });
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF125240)
                                      : const Color(0xCCA7F3D0),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'मौसम व मंडी सलाह',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFFFCD34D)
                                        : const Color(0xFF022C22),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  isTipOpen ? 'छुपाएँ' : seasonTip,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: ui.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressScaleBox(
                        triggerHaptic: true,
                        onTap: () {
                          if (isEditingAlert) {
                            setState(() => _editingAlertKey = null);
                          } else {
                            final currentDisplay = savedTargetQtl > 0
                                ? (c.priceUnit == 'kg'
                                    ? double.parse(
                                            (savedTargetQtl / 100.0)
                                                .toStringAsFixed(2))
                                        .toString()
                                    : savedTargetQtl.toString())
                                : '';
                            _alertDraftController.text = currentDisplay;
                            setState(() => _editingAlertKey = item.pairKey);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? ui.cardBg
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? ui.inputBorder
                                  : const Color(0xFFFDE68A),
                            ),
                          ),
                          child: Text(
                            savedTargetQtl > 0
                                ? 'लक्ष्य: ${formatRateValue(savedTargetQtl, c.priceUnit)}'
                                : '+ लक्ष्य भाव',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.weeklyTrend.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 22,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          Center(
                            child: Text(
                              '7-दिन रुझान: ',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: ui.textSecondary,
                              ),
                            ),
                          ),
                          ...item.weeklyTrend.map((pt) {
                            return Container(
                              margin: const EdgeInsets.only(right: 5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ui.cardBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: ui.softBorder),
                              ),
                              child: Text(
                                '${pt.day}: ₹${pt.price}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: ui.textSecondary,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: isTipOpen
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              seasonTip,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.35,
                                color: ui.textSecondary,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            if (isEditingAlert) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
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
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 30,
                        child: TextField(
                          controller: _alertDraftController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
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
                              vertical: 6,
                            ),
                            hintText: c.priceUnit == 'kg'
                                ? 'लक्ष्य ₹/kg'
                                : 'लक्ष्य ₹/Qtl',
                            hintStyle: TextStyle(
                              fontSize: 11,
                              color: ui.textMuted,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: ui.inputBorder),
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
                    ),
                    const SizedBox(width: 6),
                    PressScaleBox(
                      onTap: () {
                        final rawNum =
                            double.tryParse(_alertDraftController.text) ?? 0.0;
                        final qtlVal = c.priceUnit == 'kg'
                            ? (rawNum * 100).round()
                            : rawNum.round();
                        c.setTargetAlert(item.commodity, item.variety, qtlVal);
                        setState(() => _editingAlertKey = null);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF047857),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'सहेजें',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (savedTargetQtl > 0) ...[
                      const SizedBox(width: 6),
                      PressScaleBox(
                        onTap: () {
                          c.setTargetAlert(item.commodity, item.variety, 0);
                          setState(() => _editingAlertKey = null);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'हटाएँ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFBE123C),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniInput extends StatelessWidget {
  final AppThemeTokens ui;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _MiniInput({
    required this.ui,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: ui.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: ui.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        hintText: hint,
        hintStyle: TextStyle(fontSize: 10, color: ui.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ui.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF10B981)),
        ),
      ),
    );
  }
}
