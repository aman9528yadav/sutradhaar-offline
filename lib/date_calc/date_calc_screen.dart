import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'engine/date_calc_engine.dart';
import 'models/date_calc_models.dart';
import 'state/date_calc_controller.dart';
import 'utils/date_calc_utils.dart';
import 'widgets/date_calc_widgets.dart';
import 'widgets/date_calc_calculate_widget.dart';
import 'widgets/date_calc_difference_widget.dart';
import 'widgets/date_calc_age_widget.dart';
import 'widgets/date_calc_schedules_widget.dart';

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
                          Expanded(
                            child: Row(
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Date Calc',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                                            Flexible(
                                              child: Text(
                                                DateCalcEngine.todayHeaderBadge,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 11, color: t.textMuted),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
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
        return DateCalcCalculateWidget(
          c: c,
          t: t,
          disableAnim: disableAnim,
          batchStepController: _batchStepController,
          onCopyText: _copyText,
          metaBadge: _metaBadge,
          miniToggleButton: _miniToggleButton,
          jumpChip: _jumpChip,
          overflowMenuItem: _overflowMenuItem,
          buildSwitch: _buildSwitch,
          openSettingsSheet: _openSettingsSheet,
        );
      case AppMode.difference:
        return DateCalcDifferenceWidget(
          c: c,
          t: t,
          disableAnim: disableAnim,
          onCopyText: _copyText,
          metaBadge: _metaBadge,
          statBox: _statBox,
          actionPill: _actionPill,
          buildSwitch: _buildSwitch,
        );
      case AppMode.age:
        return DateCalcAgeWidget(
          c: c,
          t: t,
          disableAnim: disableAnim,
          targetAgeController: _targetAgeController,
          onCopyText: _copyText,
          metaBadge: _metaBadge,
          actionPill: _actionPill,
          buildSegmentOption: _buildSegmentOption,
        );
      case AppMode.schedules:
        return DateCalcSchedulesWidget(
          c: c,
          t: t,
          disableAnim: disableAnim,
          milestoneTitleController: _milestoneTitleController,
          milestoneOffsetController: _milestoneOffsetController,
          eventTitleController: _eventTitleController,
          onCopyText: _copyText,
          pickDateField: _pickDateField,
          buildSegmentOption: _buildSegmentOption,
          buildSwitch: _buildSwitch,
        );
    }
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
        return Theme(
          data: DateCalcTheme.buildMaterialTheme(tokens, mode),
          child: DateCalcHomeScreen(controller: _controller),
        );
      },
    );
  }
}