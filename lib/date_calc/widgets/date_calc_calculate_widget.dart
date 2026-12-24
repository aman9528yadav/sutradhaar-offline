import 'package:flutter/material.dart';
import '../engine/date_calc_engine.dart';
import '../models/date_calc_models.dart';
import '../state/date_calc_controller.dart';
import '../utils/date_calc_utils.dart';
import 'date_calc_widgets.dart';

class DateCalcCalculateWidget extends StatelessWidget {
  final DateCalcController c;
  final DateCalcColorTokens t;
  final bool disableAnim;
  final TextEditingController batchStepController;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final Widget Function(String text, Color bg, Color fg, Color border) metaBadge;
  final Widget Function({
    required String label,
    AppIconName? icon,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) miniToggleButton;
  final Widget Function({
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
    bool accent,
  }) jumpChip;
  final Widget Function({
    required AppIconName icon,
    required String label,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) overflowMenuItem;
  final Widget Function({
    required bool value,
    required ValueChanged<bool> onChanged,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) buildSwitch;
  final VoidCallback openSettingsSheet;

  const DateCalcCalculateWidget({
    super.key,
    required this.c,
    required this.t,
    required this.disableAnim,
    required this.batchStepController,
    required this.onCopyText,
    required this.metaBadge,
    required this.miniToggleButton,
    required this.jumpChip,
    required this.overflowMenuItem,
    required this.buildSwitch,
    required this.openSettingsSheet,
  });

  @override
  Widget build(BuildContext context) {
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
                        const SizedBox(width: 8),
                        Flexible(
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              metaBadge('ISO ${res.metadata.isoWeek}', t.surface, t.accentText, t.resultBorder),
                              metaBadge(res.metadata.quarter, t.surface, t.textSecondary, t.resultBorder),
                              if (res.metadata.isLeapYear)
                                metaBadge('LEAP YR', t.accentSoft, t.accentText, t.resultBorder),
                              metaBadge('Day ${res.metadata.dayOfYear}', t.surface, t.textSecondary, t.resultBorder),
                            ],
                          ),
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
                            miniToggleButton(
                              label: 'Grid',
                              icon: AppIconName.eye,
                              active: c.showCalendarPreview,
                              tokens: t,
                              onTap: c.toggleCalendarPreview,
                            ),
                            const SizedBox(width: 4),
                            miniToggleButton(
                              label: 'TZ',
                              active: c.showTzStrip,
                              tokens: t,
                              onTap: c.toggleTzStrip,
                            ),
                            const SizedBox(width: 4),
                            miniToggleButton(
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
                          jumpChip(
                            label: 'Snap Today',
                            tokens: t,
                            accent: true,
                            onTap: () => c.setStartDate(DateCalcController.todayIso),
                          ),
                          jumpChip(
                            label: 'Next Mon → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getNextWeekdayDate(res.date, DateTime.monday)),
                            ),
                          ),
                          jumpChip(
                            label: 'Last Fri → Start',
                            tokens: t,
                            onTap: () => c.setStartDate(
                              DateCalcEngine.toIsoDate(DateCalcEngine.getLastWeekdayOfMonth(res.date, DateTime.friday)),
                            ),
                          ),
                          jumpChip(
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
                                              controller: batchStepController,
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
                                onTap: () => onCopyText(res.numericFormatted, 'Copied ${res.numericFormatted}'),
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
                                      const AppIcon(name: AppIconName.copy, size: 15, color: Colors.black87),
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
                                      const AppIcon(name: AppIconName.bookmark, size: 15, color: Colors.white),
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
                                  overflowMenuItem(
                                    icon: AppIconName.plan,
                                    label: 'Copy Checklist / Summary',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      onCopyText(c.buildChecklistSummaryText(), 'Copied checklist summary');
                                    },
                                  ),
                                  overflowMenuItem(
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
                                      onCopyText(ics, 'Exported .ICS VCALENDAR');
                                    },
                                  ),
                                  overflowMenuItem(
                                    icon: AppIconName.chain,
                                    label: 'Chain to Start',
                                    tokens: t,
                                    onTap: c.chainResultToStart,
                                  ),
                                  overflowMenuItem(
                                    icon: AppIconName.share,
                                    label: 'Copy Share Link',
                                    tokens: t,
                                    onTap: () {
                                      c.closeMoreActions();
                                      onCopyText(c.buildShareLinkText(), 'Shareable link copied');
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
                                const AppIcon(name: AppIconName.reset, size: 12, color: Colors.grey),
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
                        Expanded(
                          child: Row(
                            children: [
                              const AppIcon(name: AppIconName.briefcase, size: 15, color: Colors.grey),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Exclude Weekends & Holidays',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: t.textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        buildSwitch(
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
                            onTap: openSettingsSheet,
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
}
