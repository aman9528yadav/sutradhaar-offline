import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'engine/date_calc_engine.dart';
import 'models/date_calc_models.dart';
import 'state/date_calc_controller.dart';
import 'utils/date_calc_utils.dart';
import 'widgets/date_calc_widgets.dart';

export 'engine/date_calc_engine.dart';
export 'models/date_calc_models.dart';
export 'state/date_calc_controller.dart';
export 'utils/date_calc_utils.dart';
export 'widgets/date_calc_widgets.dart';











// --- Mobile Home Screen ---
class DateCalcHomeScreen extends StatefulWidget {
  final DateCalcController controller;

  const DateCalcHomeScreen({
    super.key,
    required this.controller,
  });

  @override
  State<DateCalcHomeScreen> createState() => _DateCalcHomeScreenState();
}

class _DateCalcHomeScreenState extends State<DateCalcHomeScreen> {
  final TextEditingController _nlController = TextEditingController();
  final FocusNode _nlFocusNode = FocusNode();

  final TextEditingController _holidayNameController = TextEditingController();
  final TextEditingController _presetLabelController = TextEditingController();
  final TextEditingController _milestoneTitleController = TextEditingController();
  final TextEditingController _milestoneOffsetController = TextEditingController(text: '28');
  final TextEditingController _eventTitleController = TextEditingController();
  final TextEditingController _targetAgeController = TextEditingController(text: '35');
  final TextEditingController _batchStepController = TextEditingController(text: '10');

  bool _nlFocused = false;

  DateCalcController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.addListener(_handleControllerUpdate);
    _nlFocusNode.addListener(_onNlFocusChanged);
  }

  void _onNlFocusChanged() {
    if (mounted) {
      setState(() {
        _nlFocused = _nlFocusNode.hasFocus;
      });
    }
  }

  void _handleControllerUpdate() {
    if (!mounted) return;
    if (_nlController.text != c.nlQuery) {
      _nlController.value = TextEditingValue(
        text: c.nlQuery,
        selection: TextSelection.collapsed(offset: c.nlQuery.length),
      );
    }
    if (_holidayNameController.text != c.newHolidayName) {
      _holidayNameController.text = c.newHolidayName;
    }
    if (_presetLabelController.text != c.newPresetLabel) {
      _presetLabelController.text = c.newPresetLabel;
    }
    if (_milestoneTitleController.text != c.newMilestoneTitle) {
      _milestoneTitleController.text = c.newMilestoneTitle;
    }
    if (_milestoneOffsetController.text != '${c.newMilestoneOffset}') {
      _milestoneOffsetController.text = '${c.newMilestoneOffset}';
    }
    if (_eventTitleController.text != c.newEventTitle) {
      _eventTitleController.text = c.newEventTitle;
    }
    if (_targetAgeController.text != '${c.targetAgeYears}') {
      _targetAgeController.text = '${c.targetAgeYears}';
    }
    if (_batchStepController.text != '${c.batchStepInterval}') {
      _batchStepController.text = '${c.batchStepInterval}';
    }
    setState(() {});
  }

  Future<void> _copyText(String text, String toastMessage) async {
    FeedbackService.actionConfirm();
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}
    c.showToast(toastMessage);
  }

  Future<void> _pickDateField({
    required String label,
    required String currentIso,
    required ValueChanged<String> onPicked,
  }) async {
    FeedbackService.selection();
    final picked = await PrecisionCalendarDialog.show(
      context: context,
      label: label,
      initialIso: currentIso,
      dateFormat: c.dateFormat,
      tokens: c.tokens,
    );
    if (picked != null && picked.isNotEmpty) {
      onPicked(picked);
    }
  }

  void _openSettingsSheet() {
    FeedbackService.selection();
    c.closeMoreActions();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return AnimatedBuilder(
          animation: c,
          builder: (ctx, _) {
            final t = c.tokens;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.86,
                ),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border.all(color: t.border),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: t.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Settings & Theme',
                              style: TextStyle(fontSize: 15, color: t.textPrimary),
                            ),
                            Text(
                              'Theme palette, light/dark, format & working rules',
                              style: TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            Navigator.of(sheetCtx).pop();
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AppIcon(name: AppIconName.close, size: 16, color: t.textSecondary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(color: t.borderSoft, height: 18),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'APPEARANCE MODE',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => c.setAppearanceMode(AppearanceMode.light),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: c.appearanceMode == AppearanceMode.light
                                              ? t.surface
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Light',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.appearanceMode == AppearanceMode.light
                                                  ? t.accentText
                                                  : t.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => c.setAppearanceMode(AppearanceMode.dark),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: c.appearanceMode == AppearanceMode.dark
                                              ? t.surface
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Dark',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.appearanceMode == AppearanceMode.dark
                                                  ? t.accentText
                                                  : t.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'COLOR THEME',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: DateCalcTheme.palettes.entries.map((entry) {
                                final palette = entry.value;
                                final isSelected = c.colorTheme == palette.key;
                                final isStealth = palette.key == ColorThemeKey.stealth;
                                return SizedBox(
                                  width: isStealth
                                      ? double.infinity
                                      : (MediaQuery.of(ctx).size.width - 38) / 2,
                                  child: InkWell(
                                    onTap: () => c.setColorTheme(palette.key),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 40,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected ? t.accentSoft : t.surfaceAlt,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: isSelected ? t.accent : t.border),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: palette.swatch,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              palette.label,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isSelected ? t.accentText : t.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'DATE DISPLAY FORMAT',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  _buildSegmentOption(
                                    label: 'DD-MM-YYYY',
                                    active: c.dateFormat == DateDisplayFormat.dmy,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.dmy),
                                  ),
                                  _buildSegmentOption(
                                    label: 'MM-DD-YYYY',
                                    active: c.dateFormat == DateDisplayFormat.mdy,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.mdy),
                                  ),
                                  _buildSegmentOption(
                                    label: 'YYYY-MM-DD',
                                    active: c.dateFormat == DateDisplayFormat.ymd,
                                    tokens: t,
                                    onTap: () => c.setDateFormat(DateDisplayFormat.ymd),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'WEEKEND DEFINITION (FOR WORK DAYS)',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                children: [
                                  _buildSegmentOption(
                                    label: 'Sat & Sun (5-Day)',
                                    active: c.weekendRule == WeekendRule.satSun,
                                    tokens: t,
                                    onTap: () => c.setWeekendRule(WeekendRule.satSun),
                                  ),
                                  _buildSegmentOption(
                                    label: 'Sunday Only (6-Day)',
                                    active: c.weekendRule == WeekendRule.sunOnly,
                                    tokens: t,
                                    onTap: () => c.setWeekendRule(WeekendRule.sunOnly),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'WORKING CALENDARS & BLACKOUTS',
                                  style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                                ),
                                Text(
                                  '${c.enabledHolidayCount} active',
                                  style: TextStyle(fontSize: 10, color: t.accentText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 3.3,
                              children: c.savedPresetMap.keys.map((key) {
                                final label = DateCalcEngine.holidayPacks[key]?.label ??
                                    key.replaceFirst(RegExp(r'^custom-\d+'), 'Custom Set');
                                final isSelected = c.activePresetKey == key;
                                return InkWell(
                                  onTap: () => c.selectHolidayPack(key),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected ? t.accent : t.accentSoft,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: isSelected ? t.accent : t.border),
                                    ),
                                    child: Center(
                                      child: Text(
                                        label,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isSelected ? t.surface : t.accentText,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: t.surfaceAlt,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: t.border),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: TextField(
                                      controller: _presetLabelController,
                                      onChanged: c.setNewPresetLabel,
                                      style: TextStyle(fontSize: 11, color: t.textPrimary),
                                      decoration: InputDecoration(
                                        hintText: 'Save current set as name...',
                                        hintStyle: TextStyle(fontSize: 11, color: t.textMuted),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: c.saveNamedPreset,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: t.textSecondary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'SAVE SET',
                                        style: TextStyle(fontSize: 10, color: t.surface),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...c.holidays.map((h) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: t.appBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.borderSoft),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => c.toggleHolidayEnabled(h.id),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 20,
                                              height: 20,
                                              decoration: BoxDecoration(
                                                color: h.enabled ? t.accent : t.surface,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: h.enabled ? t.accent : t.border),
                                              ),
                                              child: h.enabled
                                                  ? Center(
                                                      child: AppIcon(
                                                        name: AppIconName.check,
                                                        size: 13,
                                                        color: t.surface,
                                                      ),
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    h.name,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: h.enabled ? t.textPrimary : t.textMuted,
                                                      decoration: h.enabled
                                                          ? TextDecoration.none
                                                          : TextDecoration.lineThrough,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${DateCalcEngine.formatDateByPref(h.date, c.dateFormat)} · ${h.region}',
                                                    style: TextStyle(fontSize: 10, color: t.textMuted),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => c.removeHoliday(h.id),
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 34,
                                        height: 34,
                                        child: Center(
                                          child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            Divider(color: t.borderSoft, height: 14),
                            Text(
                              'TOOLS HUB QUICK SWITCH',
                              style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 3.3,
                              children: [
                                ('Date Calc', 'ACTIVE', true),
                                ('Time Zone Delta', 'UTC/IST', false),
                                ('Unit Converter', 'SI', false),
                                ('Percentage Calc', '%', false),
                              ].map((tool) {
                                final isAct = tool.$3;
                                return InkWell(
                                  onTap: () {
                                    FeedbackService.selection();
                                    Navigator.of(sheetCtx).pop();
                                    if (!isAct) {
                                      c.showToast('Opening ${tool.$1} in Hub');
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: isAct ? t.accentSoft : t.appBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: isAct ? t.accent : t.borderSoft),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            tool.$1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isAct ? t.accentText : t.textSecondary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: t.borderSoft),
                                          ),
                                          child: Text(
                                            tool.$2,
                                            style: TextStyle(fontSize: 9, color: t.textMuted),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Divider(color: t.borderSoft, height: 16),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _pickDateField(
                            label: 'Holiday Date',
                            currentIso: c.newHolidayDate,
                            onPicked: c.setNewHolidayDate,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: t.border),
                            ),
                            child: Center(
                              child: Text(
                                DateCalcEngine.formatDateByPref(c.newHolidayDate, c.dateFormat),
                                style: TextStyle(fontSize: 11, color: t.textPrimary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: t.border),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: TextField(
                              controller: _holidayNameController,
                              onChanged: c.setNewHolidayName,
                              onSubmitted: (_) => c.addCustomHoliday(),
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Custom holiday...',
                                hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: c.addCustomHoliday,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('Add', style: TextStyle(fontSize: 12, color: t.surface)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openHistorySheet() {
    FeedbackService.selection();
    c.closeMoreActions();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return AnimatedBuilder(
          animation: c,
          builder: (ctx, _) {
            final t = c.tokens;
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.82,
              ),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border.all(color: t.border),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calculation Tape',
                            style: TextStyle(fontSize: 15, color: t.textPrimary),
                          ),
                          Text(
                            'Tap any logged calculation to reload its inputs',
                            style: TextStyle(fontSize: 11, color: t.textMuted),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (c.recentHistory.isNotEmpty)
                            InkWell(
                              onTap: c.clearHistory,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                child: Text('Clear', style: TextStyle(fontSize: 12, color: t.accentText)),
                              ),
                            ),
                          InkWell(
                            onTap: () {
                              FeedbackService.selection();
                              Navigator.of(sheetCtx).pop();
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: t.surfaceAlt,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIcon(name: AppIconName.close, size: 16, color: t.textSecondary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Divider(color: t.borderSoft, height: 18),
                  Expanded(
                    child: c.recentHistory.isEmpty
                        ? Center(
                            child: Text(
                              'No saved calculations on tape yet.',
                              style: TextStyle(fontSize: 12, color: t.textMuted),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: c.recentHistory.length,
                            itemBuilder: (_, idx) {
                              final item = c.recentHistory[idx];
                              final modeTag = item.mode == AppMode.addsub
                                  ? 'Calc'
                                  : item.mode == AppMode.difference
                                      ? 'Between'
                                      : 'Age';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  onTap: () {
                                    c.restoreHistoryEntry(item);
                                    Navigator.of(sheetCtx).pop();
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    constraints: const BoxConstraints(minHeight: 56),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: t.appBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: t.borderSoft),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 13, color: t.textPrimary),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.subtitle,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 11, color: t.textMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: t.borderSoft),
                                          ),
                                          child: Text(
                                            modeTag.toUpperCase(),
                                            style: TextStyle(fontSize: 10, color: t.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSegmentOption({
    required String label,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? tokens.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: active ? tokens.accentText : tokens.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? tokens.accent : tokens.border,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: tokens.surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    c.removeListener(_handleControllerUpdate);
    _nlFocusNode.removeListener(_onNlFocusChanged);
    _nlController.dispose();
    _nlFocusNode.dispose();
    _holidayNameController.dispose();
    _presetLabelController.dispose();
    _milestoneTitleController.dispose();
    _milestoneOffsetController.dispose();
    _eventTitleController.dispose();
    _targetAgeController.dispose();
    _batchStepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = c.tokens;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 350) {
          FeedbackService.selection();
          Navigator.of(context, rootNavigator: true).maybePop();
        }
      },
      child: Scaffold(
      backgroundColor: t.outerBg,
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 412),
            decoration: BoxDecoration(
              color: t.appBg,
              border: Border.symmetric(vertical: BorderSide(color: t.borderSoft)),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    // 1. Mobile Top Bar with Icon-Only Back Button (No Star Icon)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(bottom: BorderSide(color: t.borderSoft)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  FeedbackService.selection();
                                  Navigator.of(context, rootNavigator: true).maybePop();
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: Center(
                                    child: AppIcon(
                                      name: AppIconName.arrowLeft,
                                      size: 16,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date Calc',
                                    style: TextStyle(fontSize: 17, color: t.textPrimary, letterSpacing: -0.3),
                                  ),
                                  const SizedBox(height: 2),
                                  InkWell(
                                    onTap: () => _copyText(
                                      DateCalcEngine.formatDateByPref(DateCalcController.todayIso, c.dateFormat),
                                      'Copied Today Date',
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: t.accent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          DateCalcEngine.todayHeaderBadge,
                                          style: TextStyle(fontSize: 11, color: t.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: _openHistorySheet,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 40,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: Row(
                                    children: [
                                      AppIcon(name: AppIconName.history, size: 15, color: t.textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${c.recentHistory.length}',
                                        style: TextStyle(fontSize: 12, color: t.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _openSettingsSheet,
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: t.surfaceAlt,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: t.border),
                                      ),
                                      child: Center(
                                        child: AppIcon(name: AppIconName.sliders, size: 16, color: t.textSecondary),
                                      ),
                                    ),
                                    if (c.excludeNonWorking)
                                      Positioned(
                                        top: -3,
                                        right: -3,
                                        child: Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: t.accent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // 2. Persistent Inline Natural Language Command Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(bottom: BorderSide(color: t.borderSoft)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedContainer(
                                  duration: disableAnim ? Duration.zero : const Duration(milliseconds: 150),
                                  height: 38,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: _nlFocused ? t.surface : t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _nlFocused ? t.accent : t.border),
                                  ),
                                  child: Row(
                                    children: [
                                      AppIcon(name: AppIconName.sparkles, size: 14, color: t.accent),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: _nlController,
                                          focusNode: _nlFocusNode,
                                          onChanged: c.setNlQuery,
                                          onSubmitted: (_) => c.submitNaturalQuery(),
                                          style: TextStyle(fontSize: 12, color: t.textPrimary),
                                          decoration: InputDecoration(
                                            hintText: 'Type e.g. "45 work days from today"...',
                                            hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                                            border: InputBorder.none,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      if (c.nlQuery.isNotEmpty)
                                        InkWell(
                                          onTap: () => c.setNlQuery(''),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: AppIcon(name: AppIconName.close, size: 14, color: t.textMuted),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (c.nlQuery.trim().isNotEmpty || _nlFocused) ...[
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: c.submitNaturalQuery,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 38,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: t.accent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text('RUN', style: TextStyle(fontSize: 11, color: t.surface)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          AnimatedSize(
                            duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: _nlFocused
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      child: Row(
                                        children: [
                                          '45 business days from today',
                                          'days until 15 aug 2027',
                                          'age from 14 may 1998',
                                        ].map((sample) {
                                          return Padding(
                                            padding: const EdgeInsets.only(right: 6),
                                            child: InkWell(
                                              onTap: () {
                                                FeedbackService.selection();
                                                c.setNlQuery(sample);
                                              },
                                              borderRadius: BorderRadius.circular(8),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: t.accentSoft,
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: t.border),
                                                ),
                                                child: Text(
                                                  sample,
                                                  style: TextStyle(fontSize: 10, color: t.accentText),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),

                    // 3. Main Scrollable Mode Workbench
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: AnimatedSwitcher(
                          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _buildActiveModeBody(t, disableAnim),
                        ),
                      ),
                    ),

                    // 4. Thumb-Zone Quick Preset Chips Strip (Calculate Mode)
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.activeMode == AppMode.addsub
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: t.surface,
                                border: Border(top: BorderSide(color: t.borderSoft)),
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 4, right: 8),
                                      child: Text(
                                        'QUICK',
                                        style: TextStyle(fontSize: 9, color: t.textMuted, letterSpacing: 0.8),
                                      ),
                                    ),
                                    ...DateCalcEngine.quickPresets.map((preset) {
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: InkWell(
                                          onTap: () => c.applyPreset(preset),
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            constraints: const BoxConstraints(minHeight: 34),
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: t.surfaceAlt,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: t.border),
                                            ),
                                            child: Center(
                                              child: Text(
                                                preset.label,
                                                style: TextStyle(fontSize: 11, color: t.textPrimary),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // 5. Roomy 4-Tab Sticky Bottom Navigation Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                      decoration: BoxDecoration(
                        color: t.surface,
                        border: Border(top: BorderSide(color: t.borderSoft)),
                      ),
                      child: Row(
                        children: [
                          _buildBottomNavTab(
                            label: 'Calculate',
                            icon: AppIconName.plusMinus,
                            mode: AppMode.addsub,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Between',
                            icon: AppIconName.diff,
                            mode: AppMode.difference,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Age',
                            icon: AppIconName.cake,
                            mode: AppMode.age,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                          _buildBottomNavTab(
                            label: 'Schedules',
                            icon: AppIconName.plan,
                            mode: AppMode.schedules,
                            tokens: t,
                            disableAnim: disableAnim,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (c.toastState != null)
                  Positioned(
                    top: 64,
                    left: 16,
                    right: 16,
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: c.toastState != null ? 1.0 : 0.0,
                        duration: disableAnim ? Duration.zero : const Duration(milliseconds: 160),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: t.toastBg,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x2E000000),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                c.toastState!.message,
                                style: TextStyle(fontSize: 11, color: t.toastText),
                              ),
                              if (c.toastState!.undoAction != null) ...[
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: c.triggerUndo,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: t.accent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'UNDO',
                                      style: TextStyle(fontSize: 10, color: t.surface),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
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

  Widget _buildBottomNavTab({
    required String label,
    required AppIconName icon,
    required AppMode mode,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) {
    final isActive = c.activeMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => c.setActiveMode(mode),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                width: 56,
                height: 28,
                decoration: BoxDecoration(
                  color: isActive ? tokens.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Center(
                  child: AppIcon(
                    name: icon,
                    size: 16,
                    color: isActive ? tokens.surface : tokens.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isActive ? tokens.accentText : tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveModeBody(DateCalcColorTokens t, bool disableAnim) {
    switch (c.activeMode) {
      case AppMode.addsub:
        return _buildCalculateMode(t, disableAnim);
      case AppMode.difference:
        return _buildDifferenceMode(t, disableAnim);
      case AppMode.age:
        return _buildAgeMode(t, disableAnim);
      case AppMode.schedules:
        return _buildSchedulesMode(t, disableAnim);
    }
  }

  Widget _buildCalculateMode(DateCalcColorTokens t, bool disableAnim) {
    final res = c.addSubResult;

    return Column(
      key: const ValueKey('mode-addsub'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'RESULT DATE',
                          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0),
                        ),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            _metaBadge('ISO ${res.metadata.isoWeek}', t.surface, t.accentText, t.resultBorder),
                            _metaBadge(res.metadata.quarter, t.surface, t.textSecondary, t.resultBorder),
                            if (res.metadata.isLeapYear)
                              _metaBadge('LEAP YR', t.accentSoft, t.accentText, t.resultBorder),
                            _metaBadge('Day ${res.metadata.dayOfYear}', t.surface, t.textSecondary, t.resultBorder),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            res.formatted,
                            style: TextStyle(fontSize: 25, color: t.textPrimary, letterSpacing: -0.4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: t.resultBorder),
                          ),
                          child: Text(
                            res.weekday,
                            style: TextStyle(fontSize: 11, color: t.accentText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            res.summaryLine,
                            style: TextStyle(fontSize: 11, color: t.textMuted),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _miniToggleButton(
                              label: 'Grid',
                              icon: AppIconName.eye,
                              active: c.showCalendarPreview,
                              tokens: t,
                              onTap: c.toggleCalendarPreview,
                            ),
                            const SizedBox(width: 4),
                            _miniToggleButton(
                              label: 'TZ',
                              active: c.showTzStrip,
                              tokens: t,
                              onTap: c.toggleTzStrip,
                            ),
                            const SizedBox(width: 4),
                            _miniToggleButton(
                              label: 'Steps',
                              active: c.showBatchGenerator,
                              tokens: t,
                              onTap: c.toggleBatchGenerator,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _jumpChip(
                            label: 'Snap Today',
                            tokens: t,
                            accent: true,
                            onTap: () => c.setStartDate(DateCalcController.todayIso),
                          ),
                          _jumpChip(
                            label: 'Next Mon → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getNextWeekdayDate(res.date, DateTime.monday)),
                            ),
                          ),
                          _jumpChip(
                            label: 'Last Fri → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getLastWeekdayOfMonth(res.date, DateTime.friday)),
                            ),
                          ),
                          _jumpChip(
                            label: 'Month End → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getMonthEndDate(res.date)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.showTzStrip
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Divider(color: t.resultBorder, height: 1),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'LAUNCH / DEADLINE TIME ZONES',
                                        style: TextStyle(fontSize: 9, color: t.textMuted, letterSpacing: 0.7),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ('09:00 IST', 9 * 60),
                                          ('17:00 IST', 17 * 60),
                                          ('20:21 IST', 20 * 60 + 21),
                                        ].map((slot) {
                                          final isAct = c.tzAnchorMinutesIST == slot.$2;
                                          return Padding(
                                            padding: const EdgeInsets.only(left: 4),
                                            child: InkWell(
                                              onTap: () => c.setTzAnchorMinutesIST(slot.$2),
                                              borderRadius: BorderRadius.circular(4),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: isAct ? t.accent : t.surface,
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: t.resultBorder),
                                                ),
                                                child: Text(
                                                  slot.$1,
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: isAct ? t.surface : t.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: DateCalcEngine.timeZoneOffsets.map((tz) {
                                      return Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 2),
                                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                                          decoration: BoxDecoration(
                                            color: t.surface,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: t.resultBorder),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(tz.label, style: TextStyle(fontSize: 9, color: t.textMuted)),
                                              const SizedBox(height: 2),
                                              Text(
                                                DateCalcEngine.formatConvertedClock(
                                                  c.tzAnchorMinutesIST,
                                                  tz.offsetMinutes,
                                                ),
                                                style: TextStyle(fontSize: 10, color: t.textPrimary),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: c.showBatchGenerator
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Divider(color: t.resultBorder, height: 1),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'BATCH STEP SERIES',
                                        style: TextStyle(fontSize: 9, color: t.accentText, letterSpacing: 0.7),
                                      ),
                                      Row(
                                        children: [
                                          Text('Every', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                          const SizedBox(width: 4),
                                          Container(
                                            width: 44,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: t.surface,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: t.resultBorder),
                                            ),
                                            child: TextField(
                                              controller: _batchStepController,
                                              onChanged: c.setBatchStepInterval,
                                              textAlign: TextAlign.center,
                                              keyboardType: TextInputType.number,
                                              style: TextStyle(fontSize: 10, color: t.accentText),
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 5),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: c.toggleBatchUseWorkDays,
                                            borderRadius: BorderRadius.circular(4),
                                            child: Container(
                                              height: 24,
                                              padding: const EdgeInsets.symmetric(horizontal: 6),
                                              decoration: BoxDecoration(
                                                color: c.batchUseWorkDays ? t.accent : t.surface,
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: t.resultBorder),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  c.batchUseWorkDays ? 'Work' : 'Cal',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: c.batchUseWorkDays ? t.surface : t.textSecondary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ...c.batchSchedule.map((b) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: t.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: t.resultBorder),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(b.deltaLabel, style: TextStyle(fontSize: 10, color: t.accentText)),
                                          Text(b.numeric, style: TextStyle(fontSize: 10, color: t.textPrimary)),
                                          Text('${b.weekday} · ${b.isoWeek}', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    AnimatedSize(
                      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: c.showCalendarPreview
                          ? MiniCalendarPreview(
                              startIso: c.startDate,
                              endIso: res.iso,
                              weekendRule: c.weekendRule,
                              activeHolidaySet: c.activeHolidaySet,
                              excludeNonWorking: c.excludeNonWorking,
                              dateFormat: c.dateFormat,
                              tokens: t,
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _copyText(res.numericFormatted, 'Copied ${res.numericFormatted}'),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: t.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: t.resultBorder),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppIcon(name: AppIconName.copy, size: 15, color: t.textPrimary),
                                      const SizedBox(width: 6),
                                      Text('Copy Date', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: c.saveCurrentCalculationToTape,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: t.accent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppIcon(name: AppIconName.bookmark, size: 15, color: t.surface),
                                      const SizedBox(width: 6),
                                      Text('Save', style: TextStyle(fontSize: 12, color: t.surface)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: c.toggleMoreActions,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: c.moreActionsOpen ? t.textSecondary : t.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: c.moreActionsOpen ? t.textSecondary : t.resultBorder,
                                  ),
                                ),
                                child: Center(
                                  child: AppIcon(
                                    name: AppIconName.moreHorizontal,
                                    size: 16,
                                    color: c.moreActionsOpen ? t.surface : t.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (c.moreActionsOpen)
                          Positioned(
                            right: 0,
                            bottom: 50,
                            child: Container(
                              width: 210,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: t.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: t.border),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x28000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _overflowMenuItem(
                                    icon: AppIconName.plan,
                                    label: 'Copy Checklist / Summary',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      _copyText(c.buildChecklistSummaryText(), 'Copied checklist summary');
                                    },
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.download,
                                    label: 'Export .ICS Event',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      final ics = DateCalcEngine.buildIcsContent(
                                        title: 'Date Calc: ${res.formatted}',
                                        dateObj: res.date,
                                        description: res.summaryLine,
                                      );
                                      _copyText(ics, 'Exported .ICS VCALENDAR');
                                    },
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.chain,
                                    label: 'Chain to Start',
                                    tokens: t,
                                    onTap: c.chainResultToStart,
                                  ),
                                  _overflowMenuItem(
                                    icon: AppIconName.share,
                                    label: 'Copy Share Link',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      _copyText(c.buildShareLinkText(), 'Shareable link copied');
                                    },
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
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrecisionDateField(
                label: 'Start Date',
                value: c.startDate,
                onChange: c.setStartDate,
                onToday: () => c.setStartDate(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => c.setOperation(OperationType.add),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: c.operation == OperationType.add ? t.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.plus,
                                size: 14,
                                color: c.operation == OperationType.add ? t.surface : t.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.operation == OperationType.add ? t.surface : t.textSecondary,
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
                        onTap: () => c.setOperation(OperationType.sub),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: c.operation == OperationType.sub ? t.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.minus,
                                size: 14,
                                color: c.operation == OperationType.sub ? t.surface : t.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Subtract',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.operation == OperationType.sub ? t.surface : t.textSecondary,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DURATION OFFSET',
                    style: TextStyle(fontSize: 11, color: t.textMuted, letterSpacing: 0.7),
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: c.toggleYearsDial,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.showYearsDial ? t.accentSoft : t.surfaceAlt,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: c.showYearsDial ? t.accent : t.border),
                          ),
                          child: Text(
                            c.showYearsDial ? '− Years' : '+ Years',
                            style: TextStyle(
                              fontSize: 10,
                              color: c.showYearsDial ? t.accentText : t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      if (c.hasNonZeroOffset) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: c.resetOffsets,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            child: Row(
                              children: [
                                AppIcon(name: AppIconName.reset, size: 12, color: t.textMuted),
                                const SizedBox(width: 4),
                                Text('ZERO', style: TextStyle(fontSize: 10, color: t.textMuted)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (c.showYearsDial) ...[
                    Expanded(
                      child: PrecisionDialBox(
                        label: 'Years',
                        value: c.years,
                        onChange: c.setYears,
                        tokens: t,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Months',
                      value: c.months,
                      onChange: c.setMonths,
                      tokens: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Weeks',
                      value: c.weeks,
                      onChange: c.setWeeks,
                      tokens: t,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrecisionDialBox(
                      label: 'Days',
                      value: c.days,
                      onChange: c.setDays,
                      tokens: t,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppIcon(name: AppIconName.briefcase, size: 15, color: t.textSecondary),
                            const SizedBox(width: 8),
                            Text(
                              'Exclude Weekends & Holidays',
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                          ],
                        ),
                        _buildSwitch(
                          value: c.excludeNonWorking,
                          onChanged: (_) => c.toggleExcludeNonWorking(),
                          tokens: t,
                          disableAnim: disableAnim,
                        ),
                      ],
                    ),
                    if (c.excludeNonWorking) ...[
                      const SizedBox(height: 10),
                      Divider(color: t.border, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () => c.setWeekendRule(WeekendRule.satSun),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: c.weekendRule == WeekendRule.satSun ? t.surface : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: c.weekendRule == WeekendRule.satSun ? t.accent : Colors.transparent,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sat–Sun',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: c.weekendRule == WeekendRule.satSun ? t.accentText : t.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => c.setWeekendRule(WeekendRule.sunOnly),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: c.weekendRule == WeekendRule.sunOnly ? t.surface : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: c.weekendRule == WeekendRule.sunOnly ? t.accent : Colors.transparent,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sun Only',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: c.weekendRule == WeekendRule.sunOnly ? t.accentText : t.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: _openSettingsSheet,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              child: Text(
                                '${c.enabledHolidayCount} Holidays →',
                                style: TextStyle(fontSize: 11, color: t.accentText),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (c.months > 0 || c.years > 0) ...[
                      const SizedBox(height: 10),
                      Divider(color: t.border, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MONTH-END RULE',
                            style: TextStyle(fontSize: 10, color: t.textMuted),
                          ),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: t.border),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => c.setMonthEndRule(MonthEndRule.clamp),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 28,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: c.monthEndRule == MonthEndRule.clamp ? t.accent : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Clamp',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: c.monthEndRule == MonthEndRule.clamp ? t.surface : t.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => c.setMonthEndRule(MonthEndRule.overflow),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 28,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: c.monthEndRule == MonthEndRule.overflow ? t.accent : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Overflow',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: c.monthEndRule == MonthEndRule.overflow ? t.surface : t.textSecondary,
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
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDifferenceMode(DateCalcColorTokens t, bool disableAnim) {
    final d = c.diffResult;
    final yPart = d.years > 0 ? '${d.years}y ' : '';
    final mPart = d.months > 0 ? '${d.months}m ' : '';
    final revPart = d.isReverse ? ' · reverse' : '';

    return Column(
      key: const ValueKey('mode-difference'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ELAPSED SPAN',
                          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0),
                        ),
                        _metaBadge(
                          'TARGET ${d.endMeta.isoWeek} · ${d.endMeta.quarter}',
                          t.surface,
                          t.accentText,
                          t.resultBorder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${d.totalDays}',
                          style: TextStyle(fontSize: 32, color: t.textPrimary),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'CALENDAR ${d.totalDays == 1 ? 'DAY' : 'DAYS'}',
                          style: TextStyle(fontSize: 14, color: t.accentText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$yPart$mPart${d.days}d (${d.totalWeeks}w ${d.remWeekDays}d)$revPart',
                      style: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox('WORK DAYS', '${d.businessDays}', t.accentText, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        _statBox('OFF / HOL', '${d.nonWorkingDays}', t.textSecondary, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        _statBox('TOTAL HRS', '${d.totalDays * 24}', t.textPrimary, t.surface, t.resultBorder),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ('MON', DateTime.monday),
                        ('FRI', DateTime.friday),
                        ('SAT', DateTime.saturday),
                        ('SUN', DateTime.sunday),
                      ].map((w) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: t.resultBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(w.$1, style: TextStyle(fontSize: 9, color: t.textMuted)),
                                Text('${d.weekdayCounts[w.$2] ?? 0}', style: TextStyle(fontSize: 11, color: t.accentText)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(
                              '${d.totalDays} days (${d.businessDays} work days)',
                              'Copied span summary',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.share,
                            label: 'SHARE',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(c.buildShareLinkText(), 'Shareable link copied'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.bookmark,
                            label: 'SAVE',
                            bg: t.accent,
                            fg: t.surface,
                            border: t.accent,
                            onTap: c.saveCurrentCalculationToTape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SPAN ENDPOINTS',
                    style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                  ),
                  InkWell(
                    onTap: () {
                      c.setDiffStart(DateCalcController.todayIso);
                      c.showToast('Anchored start to Today');
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('From Today', style: TextStyle(fontSize: 10, color: t.accentText)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PrecisionDateField(
                label: 'Start Date',
                value: c.diffStart,
                onChange: c.setDiffStart,
                onToday: () => c.setDiffStart(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 10),
              Center(
                child: InkWell(
                  onTap: c.swapDiffDates,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: t.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(name: AppIconName.swap, size: 14, color: t.textPrimary),
                        const SizedBox(width: 6),
                        Text('SWAP DATES', style: TextStyle(fontSize: 11, color: t.textPrimary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              PrecisionDateField(
                label: 'End Date',
                value: c.diffEnd,
                onChange: c.setDiffEnd,
                onToday: () => c.setDiffEnd(DateCalcController.todayIso),
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Include end date (+1 day)', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                    _buildSwitch(
                      value: c.includeEndDate,
                      onChanged: (_) => c.toggleIncludeEndDate(),
                      tokens: t,
                      disableAnim: disableAnim,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgeMode(DateCalcColorTokens t, bool disableAnim) {
    final a = c.ageResult;
    final headerTitle = c.compareAgeMode
        ? 'AGE GAP COMPARISON'
        : a.isFutureBirth
            ? 'TIME UNTIL BIRTH'
            : 'CHRONOLOGICAL AGE';
    final badgeLabel = c.compareAgeMode
        ? a.olderLabel
        : '${a.zodiac} · ${a.bornWeekday.substring(0, 3).toUpperCase()}';

    return Column(
      key: const ValueKey('mode-age'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.resultFrom, t.resultTo],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.resultBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(headerTitle, style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 1.0)),
                        _metaBadge(badgeLabel, t.surface, t.accentText, t.resultBorder),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!c.compareAgeMode) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('${a.years}', style: TextStyle(fontSize: 32, color: t.textPrimary)),
                          const SizedBox(width: 4),
                          Text('YRS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.months}', style: TextStyle(fontSize: 22, color: t.accentText)),
                          const SizedBox(width: 4),
                          Text('MOS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.days}', style: TextStyle(fontSize: 22, color: t.textSecondary)),
                          const SizedBox(width: 4),
                          Text('DAYS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total lived: ${a.totalDays} days (${a.totalWeeks} weeks)',
                        style: TextStyle(fontSize: 11, color: t.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.resultBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    AppIcon(name: AppIconName.cake, size: 16, color: t.accent),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(a.nextBdayFormatted, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                                        Text(
                                          'Next Birthday · ${a.nextBdayWeekday}',
                                          style: TextStyle(fontSize: 10, color: t.textMuted),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: t.accentSoft,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: t.resultBorder),
                                  ),
                                  child: Text(
                                    a.daysUntilNextBday == 0 ? 'TODAY' : 'IN ${a.daysUntilNextBday}D',
                                    style: TextStyle(fontSize: 11, color: t.accentText),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: a.yearProgressPct / 100.0,
                                minHeight: 6,
                                backgroundColor: t.surfaceAlt,
                                valueColor: AlwaysStoppedAnimation<Color>(t.accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.resultBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text('TURN AGE', style: TextStyle(fontSize: 10, color: t.textMuted)),
                                const SizedBox(width: 8),
                                Container(
                                  width: 56,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: t.surfaceAlt,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: t.border),
                                  ),
                                  child: TextField(
                                    controller: _targetAgeController,
                                    onChanged: c.setTargetAgeYears,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    style: TextStyle(fontSize: 12, color: t.accentText),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${a.milestoneNumeric} (${a.milestoneWeekday})',
                                  style: TextStyle(fontSize: 11, color: t.textPrimary),
                                ),
                                Text(
                                  a.milestoneDiffDays >= 0
                                      ? 'in ${a.milestoneDiffDays} days'
                                      : '${a.milestoneDiffDays.abs()} days ago',
                                  style: TextStyle(fontSize: 10, color: t.textMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('${a.gapBreakdown.years}', style: TextStyle(fontSize: 32, color: t.textPrimary)),
                          const SizedBox(width: 4),
                          Text('YRS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.gapBreakdown.months}', style: TextStyle(fontSize: 22, color: t.accentText)),
                          const SizedBox(width: 4),
                          Text('MOS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                          const SizedBox(width: 10),
                          Text('${a.gapBreakdown.days}', style: TextStyle(fontSize: 22, color: t.textSecondary)),
                          const SizedBox(width: 4),
                          Text('DAYS', style: TextStyle(fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Exact age difference: ${a.gapBreakdown.totalDays} days (${a.gapBreakdown.totalWeeks} weeks)',
                        style: TextStyle(fontSize: 11, color: t.textMuted),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Divider(color: t.resultBorder, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(
                              c.compareAgeMode
                                  ? 'Age gap: ${a.gapBreakdown.years}y ${a.gapBreakdown.months}m ${a.gapBreakdown.days}d (${a.gapBreakdown.totalDays} days)'
                                  : 'Age: ${a.years}y ${a.months}m ${a.days}d (${a.totalDays} days)',
                              'Copied age breakdown',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.share,
                            label: 'SHARE',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => _copyText(c.buildShareLinkText(), 'Shareable link copied'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _actionPill(
                            icon: AppIconName.bookmark,
                            label: 'SAVE',
                            bg: t.accent,
                            fg: t.surface,
                            border: t.accent,
                            onTap: c.saveCurrentCalculationToTape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    _buildSegmentOption(
                      label: 'SINGLE AGE',
                      active: !c.compareAgeMode,
                      tokens: t,
                      onTap: () => c.setCompareAgeMode(false),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => c.setCompareAgeMode(true),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.compareAgeMode ? t.surface : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                name: AppIconName.users,
                                size: 14,
                                color: c.compareAgeMode ? t.accentText : t.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'COMPARE GAP',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.compareAgeMode ? t.accentText : t.textMuted,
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
              PrecisionDateField(
                label: c.compareAgeMode ? 'Person A Birth Date' : 'Date of Birth',
                value: c.birthDate,
                onChange: c.setBirthDate,
                dateFormat: c.dateFormat,
                tokens: t,
              ),
              const SizedBox(height: 12),
              if (!c.compareAgeMode)
                PrecisionDateField(
                  label: 'Reference / As-Of Date',
                  value: c.asOfDate,
                  onChange: c.setAsOfDate,
                  onToday: () => c.setAsOfDate(DateCalcController.todayIso),
                  dateFormat: c.dateFormat,
                  tokens: t,
                )
              else
                PrecisionDateField(
                  label: 'Person B Birth Date',
                  value: c.secondBirthDate,
                  onChange: c.setSecondBirthDate,
                  dateFormat: c.dateFormat,
                  tokens: t,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedulesMode(DateCalcColorTokens t, bool disableAnim) {
    return Column(
      key: const ValueKey('mode-schedules'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.milestones),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Milestone Plan',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.recurring),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Events & Series',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (c.schedulesSubTab == SchedulesSubTab.milestones)
          _buildMilestonesCard(t, disableAnim)
        else
          _buildEventsAndSeriesCard(t),
      ],
    );
  }

  Widget _buildMilestonesCard(DateCalcColorTokens t, bool disableAnim) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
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
                  Text('MILESTONE SCHEDULE', style: TextStyle(fontSize: 12, color: t.textPrimary, letterSpacing: 0.6)),
                  Text('Auto-computed dates from anchor', style: TextStyle(fontSize: 11, color: t.textMuted)),
                ],
              ),
              InkWell(
                onTap: () => _copyText(c.buildMilestonesChecklistText(), 'Copied milestone checklist'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      AppIcon(name: AppIconName.copy, size: 14, color: t.surface),
                      const SizedBox(width: 6),
                      Text('COPY LIST', style: TextStyle(fontSize: 11, color: t.surface)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                Text('TEMPLATES', style: TextStyle(fontSize: 9, color: t.textMuted)),
                const SizedBox(width: 6),
                ...DateCalcEngine.milestoneTemplates.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => c.applyMilestoneTemplate(entry.key),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: t.border),
                        ),
                        child: Text(entry.value.label, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrecisionDateField(
            label: 'Anchor / Kickoff Date',
            value: c.projectStart,
            onChange: c.setProjectStart,
            onToday: () => c.setProjectStart(DateCalcController.todayIso),
            dateFormat: c.dateFormat,
            tokens: t,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Count working days only', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                _buildSwitch(
                  value: c.milestonesUseBizDays,
                  onChanged: (_) => c.toggleMilestonesUseBizDays(),
                  tokens: t,
                  disableAnim: disableAnim,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...c.computedMilestones.map((cm) {
            final item = cm.item;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.appBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSoft),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => c.toggleMilestoneCompleted(item.id),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: item.completed ? t.accent : t.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: item.completed ? t.accent : t.border),
                            ),
                            child: item.completed
                                ? Center(child: AppIcon(name: AppIconName.check, size: 13, color: t.surface))
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: item.completed ? t.textMuted : t.textPrimary,
                                    decoration:
                                        item.completed ? TextDecoration.lineThrough : TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  '+${item.offsetDays} ${c.milestonesUseBizDays ? 'work' : 'cal'} days',
                                  style: TextStyle(fontSize: 10, color: t.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(cm.formatted, style: TextStyle(fontSize: 11, color: t.accentText)),
                          Text(cm.weekdayShort, style: TextStyle(fontSize: 9, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => c.deleteMilestone(item),
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Center(
                            child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Divider(color: t.borderSoft, height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.border),
                  ),
                  child: TextField(
                    controller: _milestoneTitleController,
                    onChanged: c.setNewMilestoneTitle,
                    onSubmitted: (_) => c.addMilestone(),
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Milestone label...',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    Text('+', style: TextStyle(fontSize: 11, color: t.textMuted)),
                    SizedBox(
                      width: 36,
                      child: TextField(
                        controller: _milestoneOffsetController,
                        onChanged: c.setNewMilestoneOffset,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: TextStyle(fontSize: 12, color: t.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    Text('d', style: TextStyle(fontSize: 10, color: t.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: c.addMilestone,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text('Add', style: TextStyle(fontSize: 12, color: t.surface)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventsAndSeriesCard(DateCalcColorTokens t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                _buildSegmentOption(
                  label: 'RECURRING SERIES',
                  active: c.recurSubTab == RecurSubTab.recurring,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.recurring),
                ),
                _buildSegmentOption(
                  label: 'COUNTDOWNS (${c.pinnedEvents.length})',
                  active: c.recurSubTab == RecurSubTab.countdown,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.countdown),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (c.recurSubTab == RecurSubTab.recurring) ...[
            PrecisionDateField(
              label: 'Series Start Date',
              value: c.recurStart,
              onChange: c.setRecurStart,
              onToday: () => c.setRecurStart(DateCalcController.todayIso),
              dateFormat: c.dateFormat,
              tokens: t,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INTERVAL RULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<RecurringRuleType>(
                            value: c.recurRule,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurRule(val);
                            },
                            items: const [
                              DropdownMenuItem(value: RecurringRuleType.weekly, child: Text('Every Week')),
                              DropdownMenuItem(value: RecurringRuleType.biweekly, child: Text('Every 2 Weeks (Sprint)')),
                              DropdownMenuItem(value: RecurringRuleType.monthly, child: Text('Monthly (Same Date)')),
                              DropdownMenuItem(value: RecurringRuleType.monthEnd, child: Text('Last Day of Month')),
                              DropdownMenuItem(value: RecurringRuleType.firstMonday, child: Text('1st Monday of Month')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('COUNT', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: c.recurCount,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurCount(val);
                            },
                            items: [4, 5, 6, 8, 10, 12]
                                .map((n) => DropdownMenuItem<int>(value: n, child: Text('${n}x')))
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GENERATED SCHEDULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                InkWell(
                  onTap: () {
                    final txt = c.recurringSchedule
                        .map((r) => '#${r.index}: ${r.numeric} (${r.weekday})')
                        .join('\n');
                    _copyText(txt, 'Copied recurring schedule');
                  },
                  child: Text('COPY ALL', style: TextStyle(fontSize: 10, color: t.accentText)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...c.recurringSchedule.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: t.appBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSoft),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: t.accentSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('${item.index}', style: TextStyle(fontSize: 10, color: t.accentText)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(item.numeric, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                      ],
                    ),
                    Row(
                      children: [
                        Text(item.weekday, style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: t.borderSoft),
                          ),
                          child: Text(item.isoWeek, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            ...c.pinnedEvents.map((ev) {
              final diff = DateCalcEngine.getCalendarDiff(
                DateCalcEngine.parseIsoDate(DateCalcController.todayIso),
                DateCalcEngine.parseIsoDate(ev.date),
                inclusive: false,
              );
              final isPast = diff.isReverse && diff.totalDays > 0;
              final daysLabel = diff.totalDays == 0 ? 'TODAY' : '${diff.totalDays}D';
              final subLabel = diff.totalDays == 0
                  ? 'NOW'
                  : isPast
                      ? 'AGO'
                      : 'LEFT';
              final evDate = DateCalcEngine.parseIsoDate(ev.date);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [t.resultFrom, t.resultTo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.resultBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            '${DateCalcEngine.formatDateByPref(ev.date, c.dateFormat)} · ${DateCalcEngine.weekdayShort(evDate).toUpperCase()}',
                            style: TextStyle(fontSize: 10, color: t.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(daysLabel, style: TextStyle(fontSize: 16, color: t.accentText)),
                            Text(subLabel, style: TextStyle(fontSize: 9, color: t.textMuted)),
                          ],
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => c.deletePinnedEvent(ev.id),
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: AppIcon(name: AppIconName.trash, size: 15, color: t.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            Divider(color: t.borderSoft, height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: TextField(
                      controller: _eventTitleController,
                      onChanged: c.setNewEventTitle,
                      onSubmitted: (_) => c.addPinnedEvent(),
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Target event label...',
                        hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _pickDateField(
                    label: 'Countdown Event Date',
                    currentIso: c.newEventDate,
                    onPicked: c.setNewEventDate,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: Center(
                      child: Text(
                        DateCalcEngine.formatDateByPref(c.newEventDate, c.dateFormat),
                        style: TextStyle(fontSize: 11, color: t.textPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: c.addPinnedEvent,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('Pin Countdown Event', style: TextStyle(fontSize: 12, color: t.surface)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaBadge(String text, Color bg, Color fg, Color border) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, color: fg)),
    );
  }

  Widget _miniToggleButton({
    required String label,
    AppIconName? icon,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? tokens.accent : tokens.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? tokens.accent : tokens.resultBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AppIcon(name: icon, size: 12, color: active ? tokens.surface : tokens.accentText),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: active ? tokens.surface : tokens.accentText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jumpChip({
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
    bool accent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: tokens.resultBorder),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 9, color: accent ? tokens.accentText : tokens.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _overflowMenuItem({
    required AppIconName icon,
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            AppIcon(name: icon, size: 15, color: tokens.accentText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 12, color: tokens.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color valColor, Color bg, Color border) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 9, color: valColor.withOpacity(0.75))),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 14, color: valColor)),
          ],
        ),
      ),
    );
  }

  Widget _actionPill({
    required AppIconName icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(name: icon, size: 14, color: fg),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 11, color: fg)),
          ],
        ),
      ),
    );
  }
}

// --- Root Application ---
class DateCalcScreen extends StatefulWidget {
  final bool darkMode;
  const DateCalcScreen({super.key, this.darkMode = false});

  @override
  State<DateCalcScreen> createState() => _DateCalcScreenState();
}

class _DateCalcScreenState extends State<DateCalcScreen> {
  late final DateCalcController _controller = DateCalcController()
    ..setAppearanceMode(widget.darkMode ? AppearanceMode.dark : AppearanceMode.light);

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final tokens = _controller.tokens;
        final mode = _controller.appearanceMode;
        return MaterialApp(
          title: 'Date Calc',
          debugShowCheckedModeBanner: false,
          theme: DateCalcTheme.buildMaterialTheme(tokens, mode),
          home: DateCalcHomeScreen(controller: _controller),
        );
      },
    );
  }
}