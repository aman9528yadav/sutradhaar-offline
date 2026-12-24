import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../calendar_core.dart';

// ============================================================================
// Sheet 1: Preferences Modal Sheet
// ============================================================================
class PreferencesSheet extends StatefulWidget {
  final CalendarController controller;

  const PreferencesSheet({super.key, required this.controller});

  @override
  State<PreferencesSheet> createState() => _PreferencesSheetState();
}

class _PreferencesSheetState extends State<PreferencesSheet> {
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  CalendarController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController(text: c.customLat);
    _lngController = TextEditingController(text: c.customLng);
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final sheet = c.activeTheme.sheet(c.darkMode);
        final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 430.0,
              maxHeight: maxSheetHeight,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheet.panelBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24.0)),
                border: Border.all(color: sheet.panelBorder, width: 2.0),
              ),
              child: SafeArea(
                top: false,
                bottom: true,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Preferences',
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w700,
                                    color: sheet.panelText,
                                  ),
                                ),
                                Text(
                                  'Theme palette, mode, Panchang location & search',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: sheet.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SpringPressable(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(6.0),
                              decoration: BoxDecoration(
                                color: sheet.cardBg,
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(
                                  color: sheet.cardBorder,
                                  width: 1.0,
                                ),
                              ),
                              child: Icon(
                                LucideIcons.x,
                                size: 16.0,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14.0),

                      // Search Jump Button
                      SpringPressable(
                        onTap: () {
                          Navigator.of(context).pop();
                          c.setActiveTabOnly('search');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 10.0,
                          ),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.search,
                                size: 16.0,
                                color: sheet.accentText,
                              ),
                              const SizedBox(width: 8.0),
                              Expanded(
                                child: Text(
                                  'Search Events & Festivals (2020${AppSymbols.enDash}2050)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 16.0,
                                color: sheet.mutedText,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Light / Dark Mode Switcher
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Appearance',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: sheet.panelText,
                                    ),
                                  ),
                                  Text(
                                    'Light or Dark mode',
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      color: sheet.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SpringPressable(
                                  onTap: () => c.setDarkMode(false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 5.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !c.darkMode
                                          ? sheet.ctaBg
                                          : sheet.fieldBg,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.sun,
                                          size: 12.0,
                                          color: !c.darkMode
                                              ? sheet.ctaText
                                              : sheet.mutedText,
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          'Light',
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: !c.darkMode
                                                ? sheet.ctaText
                                                : sheet.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4.0),
                                SpringPressable(
                                  onTap: () => c.setDarkMode(true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 5.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.darkMode
                                          ? sheet.ctaBg
                                          : sheet.fieldBg,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.moon,
                                          size: 12.0,
                                          color: c.darkMode
                                              ? sheet.ctaText
                                              : sheet.mutedText,
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          'Dark',
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: c.darkMode
                                                ? sheet.ctaText
                                                : sheet.mutedText,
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
                      ),
                      const SizedBox(height: 12.0),

                      // Color Theme Selector
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Color Theme',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: sheet.panelText,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            ...List.generate(
                              (kAppThemes.length / 2).ceil(),
                              (rowIdx) {
                                final themeList = kAppThemes.values.toList();
                                final first = themeList[rowIdx * 2];
                                final second = (rowIdx * 2 + 1 < themeList.length)
                                    ? themeList[rowIdx * 2 + 1]
                                    : null;

                                Widget themeBtn(AppThemeConfig t) {
                                  final selected = c.themeId == t.id;
                                  return SpringPressable(
                                    onTap: () => c.setThemeId(t.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                        vertical: 8.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? sheet.fieldBg
                                            : sheet.panelBg,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        border: Border.all(
                                          color: selected
                                              ? sheet.ctaBg
                                              : sheet.cardBorder,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 12.0,
                                                height: 12.0,
                                                decoration: BoxDecoration(
                                                  color: t.swatch,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8.0),
                                              Text(
                                                t.label,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  color: selected
                                                      ? sheet.panelText
                                                      : sheet.mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (selected)
                                            Icon(
                                              LucideIcons.check,
                                              size: 14.0,
                                              color: sheet.accentText,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: rowIdx < 2 ? 6.0 : 0.0,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(child: themeBtn(first)),
                                      const SizedBox(width: 6.0),
                                      Expanded(
                                        child: second != null
                                            ? themeBtn(second)
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Panchang City & Preference Checkboxes
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Panchang City',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                                AppFloatingDropdown<String>(
                                  value: c.cityId,
                                  items: kCities
                                      .map(
                                        (city) => AppDropdownItem(
                                          value: city.id,
                                          label:
                                              '${city.hi} ${AppSymbols.midDot} ${city.label}',
                                        ),
                                      )
                                      .toList(),
                                  onChanged: c.setCityId,
                                  fieldBg: sheet.fieldBg,
                                  fieldBorder: sheet.fieldBorder,
                                  fieldText: sheet.fieldText,
                                  menuBg: sheet.fieldBg,
                                  menuBorder: sheet.fieldBorder,
                                  activeItemBg: sheet.ctaBg,
                                  activeItemText: sheet.ctaText,
                                  mutedText: sheet.mutedText,
                                  minMenuWidth: 185.0,
                                ),
                              ],
                            ),
                            if (c.cityId == 'custom') ...[
                              const SizedBox(height: 10.0),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Latitude (${AppSymbols.degree}N)',
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: sheet.mutedText,
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 7.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: sheet.fieldBg,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            border: Border.all(
                                              color: sheet.fieldBorder,
                                              width: 1.0,
                                            ),
                                          ),
                                          child: TextField(
                                            controller: _latController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                              signed: true,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[-0-9.]'),
                                              ),
                                            ],
                                            onChanged: (v) =>
                                                c.setCustomCoords(lat: v),
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color: sheet.fieldText,
                                            ),
                                            decoration:
                                                const InputDecoration.collapsed(
                                              hintText: '28.6139',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Longitude (${AppSymbols.degree}E)',
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: sheet.mutedText,
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 7.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: sheet.fieldBg,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            border: Border.all(
                                              color: sheet.fieldBorder,
                                              width: 1.0,
                                            ),
                                          ),
                                          child: TextField(
                                            controller: _lngController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                              signed: true,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[-0-9.]'),
                                              ),
                                            ],
                                            onChanged: (v) =>
                                                c.setCustomCoords(lng: v),
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color: sheet.fieldText,
                                            ),
                                            decoration:
                                                const InputDecoration.collapsed(
                                              hintText: '77.2090',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Show Indian Panchang Card',
                              value: c.showPanchang,
                              onChanged: c.setShowPanchang,
                            ),
                            const SizedBox(height: 8.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Bilingual Panchang (हिंदी + English)',
                              value: c.bilingualPanchang,
                              onChanged: c.setBilingualPanchang,
                            ),
                            const SizedBox(height: 8.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Hide Completed Events',
                              value: c.hideCompleted,
                              onChanged: c.setHideCompleted,
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Default Category',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                                AppFloatingDropdown<String>(
                                  value: c.defaultCategory,
                                  items: kCategories.keys
                                      .map(
                                        (catKey) => AppDropdownItem(
                                          value: catKey,
                                          label: catKey,
                                        ),
                                      )
                                      .toList(),
                                  onChanged: c.setDefaultCategory,
                                  fieldBg: sheet.fieldBg,
                                  fieldBorder: sheet.fieldBorder,
                                  fieldText: sheet.fieldText,
                                  menuBg: sheet.fieldBg,
                                  menuBorder: sheet.fieldBorder,
                                  activeItemBg: sheet.ctaBg,
                                  activeItemText: sheet.ctaText,
                                  mutedText: sheet.mutedText,
                                  minMenuWidth: 130.0,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Reset Preferences Button
                      SpringPressable(
                        onTap: () {
                          c.resetPreferences();
                          _latController.text = c.customLat;
                          _lngController.text = c.customLng;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9.0),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.rotateCcw,
                                size: 14.0,
                                color: sheet.panelText,
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                'Reset Preferences',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: sheet.panelText,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomCheckboxRow({
    required HardSheetPalette sheet,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SpringPressable(
      pressedScale: 0.98,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: sheet.panelText,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 18.0,
            height: 18.0,
            decoration: BoxDecoration(
              color: value ? sheet.ctaBg : sheet.fieldBg,
              borderRadius: BorderRadius.circular(5.0),
              border: Border.all(
                color: value ? sheet.ctaBg : sheet.fieldBorder,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: value
                ? Icon(LucideIcons.check, size: 12.0, color: sheet.ctaText)
                : null,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Sheet 2: Read-Only Indian Festival Details Bottom Sheet
// ============================================================================
class FestivalInfoSheet extends StatelessWidget {
  final CalendarController controller;
  final CalendarEvent festival;

  const FestivalInfoSheet({
    super.key,
    required this.controller,
    required this.festival,
  });

  @override
  Widget build(BuildContext context) {
    final sheet = controller.activeTheme.sheet(controller.darkMode);
    final panchang = controller.panchang;

    Widget infoLine(String keyLabel, String valText) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 12.0, color: sheet.panelText),
            children: [
              TextSpan(
                text: '$keyLabel: ',
                style: TextStyle(color: sheet.mutedText),
              ),
              TextSpan(
                text: valText,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 430.0,
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: sheet.panelBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
          border: Border.all(color: sheet.panelBorder, width: 2.0),
        ),
        child: SafeArea(
          top: false,
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 3.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.sparkles,
                                  size: 12.0,
                                  color: sheet.accentText,
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  'Indian Festival (Read-Only)',
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w700,
                                    color: sheet.accentText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            festival.title,
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: sheet.panelText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SpringPressable(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(12.0),
                          border:
                              Border.all(color: sheet.cardBorder, width: 1.0),
                        ),
                        child: Icon(
                          LucideIcons.x,
                          size: 16.0,
                          color: sheet.panelText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: sheet.cardBg,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: sheet.cardBorder, width: 1.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoLine('Date', festival.date),
                      infoLine(
                        'Region',
                        festival.location.isNotEmpty
                            ? festival.location
                            : 'India',
                      ),
                      if (festival.holidayType.isNotEmpty)
                        infoLine(
                          'Observance / Muhurat',
                          festival.holidayType,
                        ),
                      infoLine(
                        'पंचांग',
                        '${panchang.lunarMonth} (${panchang.paksha}) ${AppSymbols.midDot} ${panchang.tithi} ${AppSymbols.midDot} वि.सं. ${panchang.vikramSamvat}',
                      ),
                      Padding(
                        padding: EdgeInsets.zero,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12.0,
                              color: sheet.panelText,
                            ),
                            children: [
                              TextSpan(
                                text: 'Details: ',
                                style: TextStyle(color: sheet.mutedText),
                              ),
                              TextSpan(
                                text: festival.notes.isNotEmpty
                                    ? festival.notes
                                    : 'Indian Festival',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),
                SpringPressable(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sheet.ctaBg,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: sheet.ctaText,
                      ),
                    ),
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
// Sheet 3: Create / Edit Event Bottom Sheet (with Date/Time Pickers & Weekday Checkboxes)
// ============================================================================
class EventEditorSheet extends StatefulWidget {
  final CalendarController controller;
  final CalendarEvent? existingEvent;
  final String initialDateKey;

  const EventEditorSheet({
    super.key,
    required this.controller,
    this.existingEvent,
    required this.initialDateKey,
  });

  @override
  State<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<EventEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late String _dateInput;
  late String _startInput;
  late String _endInput;
  late String _categoryInput;
  late String _colorInput;
  late String _recurrenceInput;
  late List<int> _repeatWeekdays;
  late String _reminderInput;
  String _formError = '';

  CalendarController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final evt = widget.existingEvent;
    final baseDateKey = evt?.date ?? widget.initialDateKey;
    final targetDate = parseDateKey(baseDateKey);

    _titleController = TextEditingController(text: evt?.title ?? '');
    _locationController = TextEditingController(text: evt?.location ?? '');
    _notesController = TextEditingController(text: evt?.notes ?? '');

    _dateInput = baseDateKey;
    _startInput = evt?.startTime ?? '09:00';
    _endInput = evt?.endTime ?? '10:00';
    _categoryInput = evt?.category ??
        (c.selectedCategory != 'All' ? c.selectedCategory : c.defaultCategory);
    _colorInput = evt?.colorId ?? 'indigo';
    _recurrenceInput = evt?.recurrence ?? 'none';
    _repeatWeekdays =
        (evt != null && evt.repeatWeekdays.isNotEmpty)
            ? List<int>.from(evt.repeatWeekdays)
            : [jsWeekday(targetDate)];
    _reminderInput = evt?.reminder ?? '15m';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<CalendarEvent> get _overlappingEvents {
    final sStart = timeToMinutes(_startInput);
    final sEnd = timeToMinutes(_endInput);
    if (sEnd <= sStart) return const [];
    return c.events.where((evt) {
      if (evt.id == widget.existingEvent?.id ||
          evt.date != _dateInput ||
          evt.category == 'Festival') {
        return false;
      }
      final eStart = timeToMinutes(evt.startTime);
      final eEnd = timeToMinutes(evt.endTime);
      return sStart < eEnd && sEnd > eStart;
    }).toList();
  }

  List<String> get _upcomingRepeatDatesPreview {
    if (_recurrenceInput == 'none') return const [];
    final baseDate = parseDateKey(_dateInput);
    final activeWeekdays =
        _repeatWeekdays.isNotEmpty ? _repeatWeekdays : [jsWeekday(baseDate)];
    final List<String> matched = [];

    for (int offset = 1; offset <= 28 && matched.length < 4; offset++) {
      final candidate = addDaysSafe(baseDate, offset);
      if (candidate.year > 2050) break;
      final dow = jsWeekday(candidate);
      bool matches = false;
      if (_recurrenceInput == 'daily') {
        matches = true;
      } else if (_recurrenceInput == 'weekdays') {
        matches = dow >= 1 && dow <= 5;
      } else if (_recurrenceInput == 'weekly') {
        matches = activeWeekdays.contains(dow);
      } else if (_recurrenceInput == 'monthly') {
        matches = candidate.day == baseDate.day;
      } else if (_recurrenceInput == 'yearly') {
        matches = candidate.month == baseDate.month &&
            candidate.day == baseDate.day;
      }
      if (matches) {
        matched.add(DateFormat('E, MMM d').format(candidate));
      }
    }
    return matched;
  }

  Future<void> _pickDate() async {
    final initial = parseDateKey(_dateInput);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2050, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _dateInput = toDateKey(picked);
      });
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final raw = isStart ? _startInput : _endInput;
    final parts = raw.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isStart) {
          _startInput = formatted;
        } else {
          _endInput = formatted;
        }
        _formError = '';
      });
    }
  }

  void _applyTemplate(QuickTemplate tpl) {
    setState(() {
      _titleController.text = tpl.title;
      _startInput = tpl.start;
      _endInput = tpl.end;
      _categoryInput = tpl.category;
      _colorInput = tpl.colorId;
      _formError = '';
    });
  }

  void _toggleRepeatWeekday(int dow) {
    setState(() {
      if (_repeatWeekdays.contains(dow)) {
        _repeatWeekdays = _repeatWeekdays.where((d) => d != dow).toList();
      } else {
        _repeatWeekdays = [..._repeatWeekdays, dow]..sort();
      }
    });
  }

  void _handleSave() {
    final cleanTitle = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Scheduled Event';
    if (timeToMinutes(_endInput) <= timeToMinutes(_startInput)) {
      setState(() {
        _formError = 'End time must be later than start time.';
      });
      return;
    }

    c.saveEvent(
      editingId: widget.existingEvent?.id,
      title: cleanTitle,
      date: _dateInput,
      startTime: _startInput,
      endTime: _endInput,
      category: _categoryInput,
      colorId: _colorInput,
      recurrence: _recurrenceInput,
      repeatWeekdays: _repeatWeekdays,
      reminder: _reminderInput,
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = c.activeTheme.sheet(c.darkMode);
    final editingId = widget.existingEvent?.id;
    final recurrenceOptions =
        buildRecurrenceOptionsForDate(_dateInput, _repeatWeekdays);
    final selectedRecurrenceMeta = recurrenceOptions.firstWhere(
      (opt) => opt.id == _recurrenceInput,
      orElse: () => recurrenceOptions.first,
    );
    final overlaps = _overlappingEvents;
    final previewDates = _upcomingRepeatDatesPreview;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 430.0,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: sheet.panelBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(color: sheet.panelBorder, width: 2.0),
          ),
          child: SafeArea(
            top: false,
            bottom: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        editingId != null ? 'Edit Event' : 'New Event',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: sheet.panelText,
                        ),
                      ),
                      SpringPressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(6.0),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            LucideIcons.x,
                            size: 16.0,
                            color: sheet.panelText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Quick Templates (only when creating new event)
                  if (editingId == null) ...[
                    Text(
                      'Quick Templates',
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                        color: sheet.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Wrap(
                      spacing: 6.0,
                      runSpacing: 6.0,
                      children: kQuickTemplates.map((tpl) {
                        return SpringPressable(
                          onTap: () => _applyTemplate(tpl),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 5.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                color: sheet.cardBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              tpl.label,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  if (_formError.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.red800,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        _formError,
                        style: const TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.red50,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  if (overlaps.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amber800,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        'Overlap warning: clashes with "${overlaps.first.title}" (${formatTime12h(overlaps.first.startTime)} ${AppSymbols.enDash} ${formatTime12h(overlaps.first.endTime)}).',
                        style: const TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.amber50,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  // Title
                  Text(
                    'Title',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _titleController,
                      autofocus: true,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Event title',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Date, Start Time, End Time Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: _pickDate,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  _dateInput,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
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
                              'Start',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: () => _pickTime(isStart: true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  formatTime12h(_startInput),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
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
                              'End',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: () => _pickTime(isStart: false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  formatTime12h(_endInput),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Repeat & Reminder Floating Dropdowns
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Repeat',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            AppFloatingDropdown<String>(
                              value: _recurrenceInput,
                              items: recurrenceOptions
                                  .map(
                                    (opt) => AppDropdownItem(
                                      value: opt.id,
                                      label: opt.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (nextMode) {
                                setState(() {
                                  _recurrenceInput = nextMode;
                                  if (nextMode == 'weekly' &&
                                      _repeatWeekdays.isEmpty) {
                                    _repeatWeekdays = [
                                      jsWeekday(parseDateKey(_dateInput)),
                                    ];
                                  }
                                });
                              },
                              fieldBg: sheet.fieldBg,
                              fieldBorder: sheet.fieldBorder,
                              fieldText: sheet.fieldText,
                              menuBg: sheet.fieldBg,
                              menuBorder: sheet.fieldBorder,
                              activeItemBg: sheet.ctaBg,
                              activeItemText: sheet.ctaText,
                              mutedText: sheet.mutedText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 8.5,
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
                              'Reminder',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            AppFloatingDropdown<String>(
                              value: _reminderInput,
                              items: kReminderOptions
                                  .map(
                                    (opt) => AppDropdownItem(
                                      value: opt.id,
                                      label: opt.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _reminderInput = val;
                                });
                              },
                              fieldBg: sheet.fieldBg,
                              fieldBorder: sheet.fieldBorder,
                              fieldText: sheet.fieldText,
                              menuBg: sheet.fieldBg,
                              menuBorder: sheet.fieldBorder,
                              activeItemBg: sheet.ctaBg,
                              activeItemText: sheet.ctaText,
                              mutedText: sheet.mutedText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 8.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Weekly Check / Uncheck Days of Week Panel
                  if (_recurrenceInput == 'weekly') ...[
                    const SizedBox(height: 10.0),
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: sheet.cardBg,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: sheet.cardBorder, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6.0,
                            runSpacing: 6.0,
                            children: [
                              Text(
                                'Check / Uncheck Days of Week',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                  color: sheet.panelText,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _presetDayChip(
                                    sheet,
                                    'Mon${AppSymbols.enDash}Fri',
                                    () => setState(
                                      () => _repeatWeekdays = [1, 2, 3, 4, 5],
                                    ),
                                  ),
                                  const SizedBox(width: 4.0),
                                  _presetDayChip(
                                    sheet,
                                    'Weekends',
                                    () => setState(
                                      () => _repeatWeekdays = [0, 6],
                                    ),
                                  ),
                                  const SizedBox(width: 4.0),
                                  _presetDayChip(
                                    sheet,
                                    'All',
                                    () => setState(
                                      () => _repeatWeekdays = [
                                        0,
                                        1,
                                        2,
                                        3,
                                        4,
                                        5,
                                        6,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            children: List.generate(kWeekdayItems.length, (i) {
                              final dayItem = kWeekdayItems[i];
                              final isChecked =
                                  _repeatWeekdays.contains(dayItem.dow);
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i < kWeekdayItems.length - 1
                                        ? 4.0
                                        : 0.0,
                                  ),
                                  child: SpringPressable(
                                    onTap: () =>
                                        _toggleRepeatWeekday(dayItem.dow),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6.0,
                                        horizontal: 2.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isChecked
                                            ? sheet.ctaBg
                                            : sheet.fieldBg,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        border: Border.all(
                                          color: isChecked
                                              ? sheet.ctaBg
                                              : sheet.cardBorder,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 14.0,
                                            height: 14.0,
                                            decoration: BoxDecoration(
                                              color: isChecked
                                                  ? sheet.ctaText
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(3.5),
                                              border: Border.all(
                                                color: isChecked
                                                    ? sheet.ctaText
                                                    : sheet.fieldBorder,
                                                width: 1.2,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: isChecked
                                                ? Icon(
                                                    LucideIcons.check,
                                                    size: 10.0,
                                                    color: sheet.ctaBg,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(height: 3.0),
                                          Text(
                                            dayItem.short,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w700,
                                              color: isChecked
                                                  ? sheet.ctaText
                                                  : sheet.panelText,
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
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 6.0),
                  Text(
                    selectedRecurrenceMeta.detail,
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w500,
                      color: sheet.mutedText,
                    ),
                  ),
                  if (previewDates.isNotEmpty) ...[
                    const SizedBox(height: 2.0),
                    Text(
                      'Next: ${previewDates.join(' ${AppSymbols.midDot} ')}',
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w500,
                        color: sheet.mutedText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12.0),

                  // Category Selector
                  Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Wrap(
                    spacing: 6.0,
                    runSpacing: 6.0,
                    children: kCategories.keys.map((catKey) {
                      final isSelectedCat = _categoryInput == catKey;
                      return SpringPressable(
                        onTap: () => setState(() => _categoryInput = catKey),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 5.0,
                          ),
                          decoration: BoxDecoration(
                            color: isSelectedCat ? sheet.ctaBg : sheet.cardBg,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: isSelectedCat
                                  ? sheet.ctaBg
                                  : sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            catKey,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: isSelectedCat
                                  ? sheet.ctaText
                                  : sheet.panelText,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12.0),

                  // Color Tag Swatches
                  Text(
                    'Color Tag',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Row(
                    children: kColorTags.map((tag) {
                      final active = _colorInput == tag.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: SpringPressable(
                          onTap: () => setState(() => _colorInput = tag.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: active ? 28.0 : 24.0,
                            height: active ? 28.0 : 24.0,
                            decoration: BoxDecoration(
                              color: tag.bar,
                              shape: BoxShape.circle,
                              border: active
                                  ? Border.all(
                                      color: AppColors.emerald500,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12.0),

                  // Location
                  Text(
                    'Location',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _locationController,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Optional location',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Notes
                  Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _notesController,
                      maxLines: 2,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Optional notes',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Action Buttons Row (Delete, Duplicate, Save/Create)
                  Row(
                    children: [
                      if (editingId != null) ...[
                        SpringPressable(
                          onTap: () {
                            c.deleteEvent(editingId);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 9.0,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.red800,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.trash2,
                                  size: 14.0,
                                  color: AppColors.red50,
                                ),
                                SizedBox(width: 4.0),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.red50,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        SpringPressable(
                          onTap: () {
                            c.duplicateEvent(
                              CalendarEvent(
                                id: editingId,
                                title: _titleController.text.trim().isNotEmpty
                                    ? _titleController.text.trim()
                                    : 'Event',
                                date: _dateInput,
                                startTime: _startInput,
                                endTime: _endInput,
                                category: _categoryInput,
                                colorId: _colorInput,
                                recurrence: _recurrenceInput,
                                repeatWeekdays: _repeatWeekdays,
                                reminder: _reminderInput,
                                location: _locationController.text.trim(),
                                notes: _notesController.text.trim(),
                              ),
                            );
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 9.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: sheet.cardBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              'Duplicate',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                      ],
                      Expanded(
                        child: SpringPressable(
                          onTap: _handleSave,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9.5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sheet.ctaBg,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Text(
                              editingId != null
                                  ? 'Save Changes'
                                  : 'Create Event',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: sheet.ctaText,
                              ),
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
        ),
      ),
    );
  }

  Widget _presetDayChip(
    HardSheetPalette sheet,
    String label,
    VoidCallback onTap,
  ) {
    return SpringPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
        decoration: BoxDecoration(
          color: sheet.fieldBg,
          borderRadius: BorderRadius.circular(6.0),
          border: Border.all(color: sheet.cardBorder, width: 1.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w600,
            color: sheet.panelText,
          ),
        ),
      ),
    );
  }
}
