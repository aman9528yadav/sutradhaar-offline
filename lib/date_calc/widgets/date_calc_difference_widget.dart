import 'package:flutter/material.dart';
import '../engine/date_calc_engine.dart';
import '../models/date_calc_models.dart';
import '../state/date_calc_controller.dart';
import '../utils/date_calc_utils.dart';
import 'date_calc_widgets.dart';

class DateCalcDifferenceWidget extends StatelessWidget {
  final DateCalcController c;
  final DateCalcColorTokens t;
  final bool disableAnim;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final Widget Function(String text, Color bg, Color fg, Color border) metaBadge;
  final Widget Function(String label, String val, Color fg, Color bg, Color border) statBox;
  final Widget Function({
    required AppIconName icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
    required VoidCallback onTap,
  }) actionPill;
  final Widget Function({
    required bool value,
    required ValueChanged<bool> onChanged,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) buildSwitch;

  const DateCalcDifferenceWidget({
    super.key,
    required this.c,
    required this.t,
    required this.disableAnim,
    required this.onCopyText,
    required this.metaBadge,
    required this.statBox,
    required this.actionPill,
    required this.buildSwitch,
  });

  @override
  Widget build(BuildContext context) {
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
                        metaBadge(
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
                        statBox('WORK DAYS', '${d.businessDays}', t.accentText, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        statBox('OFF / HOL', '${d.nonWorkingDays}', t.textSecondary, t.surface, t.resultBorder),
                        const SizedBox(width: 8),
                        statBox('TOTAL HRS', '${d.totalDays * 24}', t.textPrimary, t.surface, t.resultBorder),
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
                          child: actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => onCopyText(
                              '${d.totalDays} days (${d.businessDays} work days)',
                              'Copied span summary',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: actionPill(
                            icon: AppIconName.share,
                            label: 'SHARE',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => onCopyText(c.buildShareLinkText(), 'Shareable link copied'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: actionPill(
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
                        const AppIcon(name: AppIconName.swap, size: 14, color: Colors.black87),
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
                    buildSwitch(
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
}
