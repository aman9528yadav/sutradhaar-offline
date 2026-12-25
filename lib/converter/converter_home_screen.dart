// Part 3/6: converter_home_screen.dart
import 'package:flutter/material.dart';
import 'theme_and_primitives.dart';
import 'units_data_and_state.dart';
import 'converter_cards_and_drawers.dart';
import 'sheets_and_modals.dart';

class ConverterHomeScreen extends StatefulWidget {
  final ConverterController controller;

  const ConverterHomeScreen({
    super.key,
    required this.controller,
  });

  @override
  State<ConverterHomeScreen> createState() => _ConverterHomeScreenState();
}

class _ConverterHomeScreenState extends State<ConverterHomeScreen> {
  late final TextEditingController _quickQueryController;
  late final TextEditingController _goldRateController;
  late final TextEditingController _tripDistController;
  late final TextEditingController _fuelPriceController;

  double? _dragStartX;
  double? _dragStartY;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _quickQueryController = TextEditingController(text: c.quickQuery);
    _goldRateController = TextEditingController(text: c.goldRate24kPer10g);
    _tripDistController = TextEditingController(text: c.tripDistanceKm);
    _fuelPriceController = TextEditingController(text: c.fuelPricePerLiter);
  }

  @override
  void dispose() {
    _quickQueryController.dispose();
    _goldRateController.dispose();
    _tripDistController.dispose();
    _fuelPriceController.dispose();
    super.dispose();
  }

  void _openSystemSheet(BuildContext context, AppThemeTokens ui) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: ui.backdrop,
      builder: (_) => SystemSelectorSheet(controller: widget.controller),
    );
  }

  void _openCategorySheet(BuildContext context, AppThemeTokens ui) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: ui.backdrop,
      builder: (_) => CategorySelectorSheet(controller: widget.controller),
    );
  }

  void _openUnitModal(BuildContext context, AppThemeTokens ui, String target) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: ui.backdrop,
      builder: (_) => UnitSelectorModal(
        controller: widget.controller,
        target: target,
      ),
    );
  }

  void _openCompareModal(BuildContext context, AppThemeTokens ui) {
    showAppCustomDialog<void>(
      context: context,
      ui: ui,
      barrierLabel: 'Conversion Comparison',
      builder: (dialogCtx) => ConversionComparisonModal(
        controller: widget.controller,
        onClose: () => Navigator.of(dialogCtx).pop(),
      ),
    );
  }

  void _openThemePickerPopover(BuildContext anchorCtx) {
    showAnchoredPopover(
      anchorContext: anchorCtx,
      width: 256.0,
      alignment: Alignment.topRight,
      builder: (popCtx) => AnimatedBuilder(
        animation: widget.controller,
        builder: (_, __) {
          final c = widget.controller;
          final ui = c.ui;
          return Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: ui.card,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: ui.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: ui.isDark ? 0.45 : 0.14),
                  blurRadius: 24.0,
                  offset: const Offset(0, 10),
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
                        'Theme Palette',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: ui.headingText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    if (false)
                      SpringPressable(
                        onTap: () => c.toggleDarkTheme(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: ui.accentSoftBg,
                          borderRadius: BorderRadius.circular(999.0),
                          border: Border.all(color: ui.accentSoftBorder),
                        ),
                        child: Text(
                          c.darkTheme ? 'Dark Mode' : 'Light Mode',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: ui.accentSoftText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                ...kThemePalettes.map((pal) {
                  final bool selected = c.palette == pal.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: SpringPressable(
                      onTap: () {
                        c.setPalette(pal.id);
                        c.triggerToast('Switched to ${pal.name} ${c.darkTheme ? 'Dark' : 'Light'}');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: selected ? ui.accentSoftBg : ui.softSurface,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: selected ? ui.accentSoftBorder : ui.softSurfaceBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 16.0,
                                  height: 16.0,
                                  decoration: BoxDecoration(
                                    color: pal.swatch,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10.0),
                                Text(
                                  pal.name,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? ui.accentSoftText : ui.bodyText,
                                  ),
                                ),
                              ],
                            ),
                            if (selected)
                              AppSvgIcon(name: 'check', size: 14.0, color: ui.accentText),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openSettingsPopover(BuildContext anchorCtx) {
    showAnchoredPopover(
      anchorContext: anchorCtx,
      width: 292.0,
      alignment: Alignment.topRight,
      builder: (popCtx) => AnimatedBuilder(
        animation: widget.controller,
        builder: (_, __) {
          final c = widget.controller;
          final ui = c.ui;
          return Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: ui.card,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: ui.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: ui.isDark ? 0.45 : 0.14),
                  blurRadius: 24.0,
                  offset: const Offset(0, 10),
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
                        'Theme & Formatting',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: ui.headingText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    SpringPressable(
                      onTap: () => c.resetThemeAndFormatting(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(name: 'rotateCcw', size: 12.0, color: ui.accentText),
                          const SizedBox(width: 4.0),
                          Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: ui.accentText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Text(
                  'Color Theme (${c.darkTheme ? 'Dark' : 'Light'})',
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: ui.faintText,
                  ),
                ),
                const SizedBox(height: 6.0),
                Row(
                  children: kThemePalettes.map((pal) {
                    final bool active = c.palette == pal.id;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.0),
                        child: SpringPressable(
                          onTap: () => c.setPalette(pal.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 2.0),
                            decoration: BoxDecoration(
                              color: active ? ui.accentSoftBg : ui.softSurface,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: active ? ui.accentSoftBorder : ui.softSurfaceBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 16.0,
                                  height: 16.0,
                                  decoration: BoxDecoration(
                                    color: pal.swatch,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  pal.id == 'royal' ? 'Royal' : pal.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: active ? ui.accentSoftText : ui.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12.0),
                Text(
                  'Comma Grouping',
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: ui.faintText,
                  ),
                ),
                const SizedBox(height: 6.0),
                Row(
                  children: [
                    Expanded(
                      child: SpringPressable(
                        onTap: () => c.setNumberLocale('en-IN'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 6.0),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.numberLocale == 'en-IN' ? ui.accentSoftBg : ui.softSurface,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: c.numberLocale == 'en-IN'
                                  ? ui.accentSoftBorder
                                  : ui.softSurfaceBorder,
                            ),
                          ),
                          child: Text(
                            'Indian (1,00,000)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: c.numberLocale == 'en-IN' ? ui.accentSoftText : ui.mutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Expanded(
                      child: SpringPressable(
                        onTap: () => c.setNumberLocale('en-US'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 6.0),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.numberLocale == 'en-US' ? ui.accentSoftBg : ui.softSurface,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: c.numberLocale == 'en-US'
                                  ? ui.accentSoftBorder
                                  : ui.softSurfaceBorder,
                            ),
                          ),
                          child: Text(
                            'Intl (100,000)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: c.numberLocale == 'en-US' ? ui.accentSoftText : ui.mutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Container(
                  padding: const EdgeInsets.only(top: 8.0),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: ui.divider)),
                  ),
                  child: Column(
                    children: [
                      _SettingsToggleRow(
                        label: 'Scientific Notation (10${AppSymbols.supN})',
                        value: c.scientificMode,
                        ui: ui,
                        onToggle: () => c.setScientificMode(!c.scientificMode),
                      ),
                      const SizedBox(height: 8.0),
                      _SettingsToggleRow(
                        label: 'Haptic Vibration Feedback',
                        value: c.hapticsEnabled,
                        ui: ui,
                        onToggle: () => c.setHapticsEnabled(!c.hapticsEnabled),
                      ),
                      const SizedBox(height: 8.0),
                      _SettingsToggleRow(
                        label: 'UI Tap Sound Effects',
                        value: c.soundEnabled,
                        ui: ui,
                        onToggle: () => c.setSoundEnabled(!c.soundEnabled),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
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

        if (_quickQueryController.text != c.quickQuery) {
          _quickQueryController.value = TextEditingValue(
            text: c.quickQuery,
            selection: TextSelection.collapsed(offset: c.quickQuery.length),
          );
        }

        return Scaffold(
          backgroundColor: ui.pageBg,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 448.0),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        16.0,
                        12.0,
                        16.0,
                        96.0 + MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTopHeader(context, c, ui),
                          const SizedBox(height: 14.0),
                          _buildQuickParseBar(c, ui),
                          if (c.favorites.isNotEmpty) ...[
                            const SizedBox(height: 10.0),
                            _buildPinnedFavoritesBar(c, ui),
                          ],
                          const SizedBox(height: 10.0),
                          _buildSystemAndCategoryRow(context, c, ui),
                          if (c.system == 'indian' && c.category == 'area') ...[
                            const SizedBox(height: 10.0),
                            _buildIndianStateLandBar(c, ui),
                          ],
                          if (c.category == 'cooking') ...[
                            const SizedBox(height: 10.0),
                            _buildCookingDensityBar(c, ui),
                          ],
                          if (c.category == 'currency') ...[
                            const SizedBox(height: 10.0),
                            _buildCurrencyLiveBar(c, ui),
                          ],
                          if (c.category == 'weight') ...[
                            const SizedBox(height: 10.0),
                            _buildGoldPurityCard(c, ui),
                          ],
                          if (c.category == 'fuel') ...[
                            const SizedBox(height: 10.0),
                            _buildFuelTripEstimatorCard(c, ui),
                          ],
                          const SizedBox(height: 12.0),
                          _buildModeSwitcher(c, ui),
                          const SizedBox(height: 14.0),
                          if (c.mode == 'single')
                            GestureDetector(
                              onHorizontalDragStart: (details) {
                                _dragStartX = details.globalPosition.dx;
                                _dragStartY = details.globalPosition.dy;
                              },
                              onHorizontalDragEnd: (details) {
                                if (_dragStartX == null || _dragStartY == null) return;
                                final double vx = details.primaryVelocity ?? 0.0;
                                if (vx.abs() > 260) {
                                  c.cycleCategoryBySwipe(vx < 0 ? 1 : -1);
                                }
                                _dragStartX = null;
                                _dragStartY = null;
                              },
                              child: SingleConverterSection(
                                controller: c,
                                onOpenUnitModal: (target) => _openUnitModal(context, ui, target),
                              ),
                            )
                          else
                            BulkConverterSection(
                              controller: c,
                              onOpenUnitModal: (target) => _openUnitModal(context, ui, target),
                            ),
                          const SizedBox(height: 14.0),
                          Builder(
                            builder: (actionSliderCtx) => ActionBarRow(
                              controller: c,
                              onOpenCompare: () => _openCompareModal(context, ui),
                              onOpenSettings: () => _openSettingsPopover(actionSliderCtx),
                            ),
                          ),
                          if (c.showFormula) ...[
                            const SizedBox(height: 14.0),
                            FormulaDrawerCard(controller: c),
                          ],
                          if (c.showAllConversions) ...[
                            const SizedBox(height: 14.0),
                            AllConversionsGridDrawer(controller: c),
                          ],
                          if (c.history.isNotEmpty) ...[
                            const SizedBox(height: 12.0),
                            RecentHistorySection(controller: c),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: BottomThumbZoneDock(
                  controller: c,
                  onOpenCategorySheet: () => _openCategorySheet(context, ui),
                ),
              ),
              if (c.toastMessage != null)
                Positioned(
                  left: 16.0,
                  right: 16.0,
                  bottom: 68.0,
                  child: Center(
                    child: FloatingToastBanner(
                      message: c.toastMessage!,
                      ui: ui,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopHeader(BuildContext context, ConverterController c, AppThemeTokens ui) {
    final activePal = kThemePalettes.firstWhere(
      (p) => p.id == c.palette,
      orElse: () => kThemePalettes.first,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SpringPressable(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: ui.pillIdle,
              borderRadius: BorderRadius.circular(999.0),
              border: Border.all(color: ui.pillIdleBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSvgIcon(name: 'arrowLeft', size: 14.0, color: ui.mutedText),
                const SizedBox(width: 6.0),
                Text(
                  'Hub',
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24.0,
              height: 24.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ui.accentSoftBg,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: ui.accentSoftBorder),
              ),
              child: AppSvgIcon(name: 'swap', size: 14.0, color: ui.accentSoftText),
            ),
            const SizedBox(width: 8.0),
            Text(
              'Converter',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: ui.headingText,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpringPressable(
              onTap: () => c.toggleDarkTheme(),
              child: Container(
                padding: const EdgeInsets.all(8.0),
                child: AppSvgIcon(
                  name: c.darkTheme ? 'sun' : 'moon',
                  size: 16.0,
                  color: ui.mutedText,
                ),
              ),
            ),
            Builder(
              builder: (paletteBtnCtx) => SpringPressable(
                onTap: () => _openThemePickerPopover(paletteBtnCtx),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: 14.0,
                    height: 14.0,
                    decoration: BoxDecoration(
                      color: activePal.swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ui.headingText.withValues(alpha: 0.25),
                        width: 2.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Builder(
              builder: (settingsBtnCtx) => SpringPressable(
                onTap: () => _openSettingsPopover(settingsBtnCtx),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  child: AppSvgIcon(
                    name: 'sliders',
                    size: 16.0,
                    color: ui.faintText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickParseBar(ConverterController c, AppThemeTokens ui) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: ui.card,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: ui.cardBorder),
      ),
      child: Row(
        children: [
          AppSvgIcon(name: 'sparkles', size: 14.0, color: ui.accentText),
          const SizedBox(width: 6.0),
          Expanded(
            child: TextField(
              controller: _quickQueryController,
              onChanged: (val) => c.setQuickQuery(val),
              onSubmitted: (_) => c.handleQuickParseSubmit(),
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w500,
                color: ui.headingText,
              ),
              decoration: InputDecoration.collapsed(
                hintText: 'Quick parse: "5ft 10in to cm" or "250 usd in inr"',
                hintStyle: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                  color: ui.faintText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          if (c.quickQuery.isNotEmpty)
            SpringPressable(
              feedback: FeedbackIntensity.medium,
              onTap: () => c.handleQuickParseSubmit(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: ui.accentSolidBtn,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: const Text(
                  'Go',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _QuickExampleChip(
                  label: '5ft 10in${AppSymbols.arrowRight}cm',
                  ui: ui,
                  onTap: () => c.handleQuickParseSubmit('5ft 10in to cm'),
                ),
                const SizedBox(width: 4.0),
                _QuickExampleChip(
                  label: '100 usd${AppSymbols.arrowRight}inr',
                  ui: ui,
                  onTap: () => c.handleQuickParseSubmit('100 usd in inr'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPinnedFavoritesBar(ConverterController c, AppThemeTokens ui) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: Text(
              'PINNED:',
              style: TextStyle(
                fontSize: 10.0,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: ui.faintText,
              ),
            ),
          ),
          ...c.favorites.map((fav) {
            final bool isActive =
                fav.category == c.category && fav.from == c.fromUnitId && fav.to == c.toUnitId;
            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Container(
                padding: const EdgeInsets.only(left: 10.0, right: 6.0, top: 4.0, bottom: 4.0),
                decoration: BoxDecoration(
                  color: isActive ? ui.accentSolidBtn : ui.pillIdle,
                  borderRadius: BorderRadius.circular(999.0),
                  border: isActive ? null : Border.all(color: ui.pillIdleBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SpringPressable(
                      onTap: () => c.applyFavorite(fav),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(
                            name: 'star',
                            size: 10.0,
                            filled: true,
                            color: isActive ? Colors.white : ui.accentText,
                          ),
                          const SizedBox(width: 4.0),
                          Text(
                            fav.label,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: isActive ? Colors.white : ui.pillIdleText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    SpringPressable(
                      onTap: () => c.removeFavorite(fav.id, fav.label),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: AppSvgIcon(
                          name: 'x',
                          size: 10.0,
                          color: isActive ? Colors.white : ui.faintText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSystemAndCategoryRow(
    BuildContext context,
    ConverterController c,
    AppThemeTokens ui,
  ) {
    return Row(
      children: [
        Expanded(
          child: SpringPressable(
            onTap: () => _openSystemSheet(context, ui),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: ui.card,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: ui.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      c.activeSystemObj.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: ui.bodyText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  AppSvgIcon(name: 'chevronDown', size: 16.0, color: ui.faintText),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: SpringPressable(
            onTap: () => _openCategorySheet(context, ui),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: ui.card,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: ui.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20.0,
                          height: 20.0,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ui.accentSoftBg,
                            borderRadius: BorderRadius.circular(6.0),
                            border: Border.all(color: ui.accentSoftBorder),
                          ),
                          child: AppSvgIcon(
                            name: c.activeCategoryObj.icon,
                            size: 13.0,
                            color: ui.accentSoftText,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Flexible(
                          child: Text(
                            c.activeCategoryObj.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: ui.bodyText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  AppSvgIcon(name: 'chevronDown', size: 16.0, color: ui.faintText),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIndianStateLandBar(ConverterController c, AppThemeTokens ui) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFBEB),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xCCFDE68A)),
      ),
      child: Row(
        children: [
          const AppSvgIcon(name: 'mapPin', size: 14.0, color: Color(0xFFD97706)),
          const SizedBox(width: 6.0),
          const Text(
            'State:',
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w700,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: kIndianStates.map((st) {
                  final bool selected = c.indianState == st.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4.0),
                    child: SpringPressable(
                      onTap: () => c.setIndianState(st.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: selected ? ui.accentSolidBtn : Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          st.id.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCookingDensityBar(ConverterController c, AppThemeTokens ui) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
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
                'Ingredient Density:',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  color: ui.headingText,
                ),
              ),
              Flexible(
                child: Text(
                  c.activeIngredient.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: ui.accentText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kCookingIngredients.map((ing) {
                final bool active = c.ingredientId == ing.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: SpringPressable(
                    onTap: () => c.setIngredientId(ing.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: active ? ui.accentSolidBtn : ui.softSurface,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        ing.name.split('/').first.trim(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : ui.mutedText,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyLiveBar(ConverterController c, AppThemeTokens ui) {
    final bool isLive = c.isOnline && c.lastRateSync != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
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
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: isLive ? ui.accentSoftBg : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(999.0),
                        border: Border.all(
                          color: isLive ? ui.accentSoftBorder : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppSvgIcon(
                            name: 'wifi',
                            size: 11.0,
                            color: isLive ? ui.accentSoftText : const Color(0xFF92400E),
                          ),
                          const SizedBox(width: 4.0),
                          Text(
                            isLive ? 'Live Online' : 'Offline Cached',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.w700,
                              color: isLive ? ui.accentSoftText : const Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Flexible(
                      child: Text(
                        c.lastRateSync != null
                            ? '${c.rateProviderName.isNotEmpty ? c.rateProviderName : 'Synced'} ${AppSymbols.middleDot} ${formatSyncTime(c.lastRateSync)}'
                            : 'Built-in offline rates',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: ui.faintText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6.0),
              SpringPressable(
                enabled: !c.isFetchingRates,
                onTap: () => c.syncLiveCurrencyRates(silent: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: ui.softSurface,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSvgIcon(name: 'refreshCw', size: 11.0, color: ui.bodyText),
                      const SizedBox(width: 4.0),
                      Text(
                        c.isFetchingRates ? 'Syncing...' : 'Refresh',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: ui.bodyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  'Base:',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: ui.faintText,
                  ),
                ),
                const SizedBox(width: 6.0),
                ...['inr', 'usd', 'eur', 'gbp', 'aed'].map((b) {
                  final bool selected = c.currencyBase == b;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4.0),
                    child: SpringPressable(
                      onTap: () => c.setCurrencyBase(b),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: selected ? ui.accentSolidBtn : ui.softSurface,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          '1 ${b.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : ui.mutedText,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (c.customCurrencyRates.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 4.0),
                    child: SpringPressable(
                      onTap: () => c.resetCustomCurrencyRates(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoldPurityCard(ConverterController c, AppThemeTokens ui) {
    final stats = c.goldPurityStats;
    if (_goldRateController.text != c.goldRate24kPer10g) {
      _goldRateController.text = c.goldRate24kPer10g;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppSvgIcon(name: 'gem', size: 14.0, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 6.0),
                  Text(
                    'Gold Karat Purity',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w700,
                      color: ui.headingText,
                    ),
                  ),
                ],
              ),
              SpringPressable(
                onTap: () => c.toggleGoldCalculator(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
                  decoration: BoxDecoration(
                    color: c.showGoldCalculator ? ui.accentSolidBtn : ui.softSurface,
                    borderRadius: BorderRadius.circular(999.0),
                  ),
                  child: Text(
                    c.showGoldCalculator ? 'Hide Karat' : '24K / 22K / 18K',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: c.showGoldCalculator ? Colors.white : ui.mutedText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (c.showGoldCalculator && stats != null) ...[
            const SizedBox(height: 8.0),
            Row(
              children: kGoldKarats.map((k) {
                final bool active = c.goldKarat == k.id;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: SpringPressable(
                      onTap: () => c.setGoldKarat(k.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 5.0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? ui.accentSolidBtn : ui.softSurface,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          k.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : ui.mutedText,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8.0),
            Container(
              padding: const EdgeInsets.all(10.0),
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
                          'Pure 24K Fine Weight (${stats.karatObj.note})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: ui.faintText,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          '${stats.fineGrams.toStringAsFixed(3)} g ${AppSymbols.middleDot} ${stats.fineTolas.toStringAsFixed(3)} tola',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w800,
                            color: ui.headingText,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          'Est. Value: ${AppSymbols.rupee}${formatConvertedNumber(stats.estimatedInr.roundToDouble(), precision: '0', locale: 'en-IN')}',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w700,
                            color: ui.accentText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '24K Rate (${AppSymbols.rupee}/10g)',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: ui.faintText,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Container(
                        width: 80.0,
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
                        decoration: BoxDecoration(
                          color: ui.inputField,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: ui.inputFieldBorder),
                        ),
                        child: TextField(
                          controller: _goldRateController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.right,
                          onChanged: (v) => c.setGoldRate24k(v),
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w700,
                            color: ui.headingText,
                          ),
                          decoration: const InputDecoration.collapsed(hintText: '78500'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFuelTripEstimatorCard(ConverterController c, AppThemeTokens ui) {
    final stats = c.fuelTripStats;
    if (stats == null) return const SizedBox.shrink();
    if (_tripDistController.text != c.tripDistanceKm) {
      _tripDistController.text = c.tripDistanceKm;
    }
    if (_fuelPriceController.text != c.fuelPricePerLiter) {
      _fuelPriceController.text = c.fuelPricePerLiter;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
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
                'Trip Fuel & Cost Estimator',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  color: ui.headingText,
                ),
              ),
              Text(
                '@ ${stats.kmlVal > 0 ? '${stats.kmlVal.toStringAsFixed(2)} km/L' : AppSymbols.emDash}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: ui.accentText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distance (km)',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: ui.faintText,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: ui.inputField,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: ui.inputFieldBorder),
                        ),
                        child: TextField(
                          controller: _tripDistController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => c.setTripDistanceKm(v),
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: ui.headingText,
                          ),
                          decoration: const InputDecoration.collapsed(hintText: '120'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fuel (${AppSymbols.rupee}/L)',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: ui.faintText,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: ui.inputField,
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(color: ui.inputFieldBorder),
                        ),
                        child: TextField(
                          controller: _fuelPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => c.setFuelPricePerLiter(v),
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: ui.headingText,
                          ),
                          decoration: const InputDecoration.collapsed(hintText: '96.5'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: ui.softSurface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: ui.softSurfaceBorder),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${stats.litersNeeded.toStringAsFixed(2)} L',
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: ui.mutedText,
                          ),
                        ),
                        Text(
                          '${AppSymbols.rupee}${formatConvertedNumber(stats.totalCost.roundToDouble(), precision: '0', locale: 'en-IN')}',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w800,
                            color: ui.accentText,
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
      ),
    );
  }

  Widget _buildModeSwitcher(ConverterController c, AppThemeTokens ui) {
    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: ui.softSurface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: ui.softSurfaceBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: SpringPressable(
              onTap: () => c.setMode('single'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: c.mode == 'single' ? ui.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.0),
                  boxShadow: c.mode == 'single'
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4.0,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppSvgIcon(
                      name: 'calculator',
                      size: 14.0,
                      color: c.mode == 'single' ? ui.headingText : ui.mutedText,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      'Single',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: c.mode == 'single' ? ui.headingText : ui.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SpringPressable(
              onTap: () => c.setMode('bulk'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: c.mode == 'bulk' ? ui.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.0),
                  boxShadow: c.mode == 'bulk'
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4.0,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppSvgIcon(
                      name: 'table',
                      size: 14.0,
                      color: c.mode == 'bulk' ? ui.headingText : ui.mutedText,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      'Bulk',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: c.mode == 'bulk' ? ui.headingText : ui.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickExampleChip extends StatelessWidget {
  final String label;
  final AppThemeTokens ui;
  final VoidCallback onTap;

  const _QuickExampleChip({
    required this.label,
    required this.ui,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
        decoration: BoxDecoration(
          color: ui.softSurface,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w600,
            color: ui.mutedText,
          ),
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final AppThemeTokens ui;
  final VoidCallback onToggle;

  const _SettingsToggleRow({
    required this.label,
    required this.value,
    required this.ui,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SpringPressable(
      onTap: onToggle,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w500,
                color: ui.bodyText,
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36.0,
            height: 20.0,
            padding: const EdgeInsets.all(2.0),
            decoration: BoxDecoration(
              color: value ? ui.accentSolidBtn : ui.softSurface,
              borderRadius: BorderRadius.circular(999.0),
              border: Border.all(
                color: value ? ui.accentSolidBtn : ui.softSurfaceBorder,
              ),
            ),
            child: Align(
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 14.0,
                height: 14.0,
                decoration: BoxDecoration(
                  color: value ? Colors.white : ui.mutedText,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
