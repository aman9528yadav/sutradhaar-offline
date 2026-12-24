import 'package:flutter/material.dart';
import '../models/date_calc_models.dart';
import '../state/date_calc_controller.dart';
import '../utils/date_calc_utils.dart';
import 'date_calc_widgets.dart';

class DateCalcAgeWidget extends StatelessWidget {
  final DateCalcController c;
  final DateCalcColorTokens t;
  final bool disableAnim;
  final TextEditingController targetAgeController;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final Widget Function(String text, Color bg, Color fg, Color border) metaBadge;
  final Widget Function({
    required AppIconName icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
    required VoidCallback onTap,
  }) actionPill;
  final Widget Function({
    required String label,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) buildSegmentOption;

  const DateCalcAgeWidget({
    super.key,
    required this.c,
    required this.t,
    required this.disableAnim,
    required this.targetAgeController,
    required this.onCopyText,
    required this.metaBadge,
    required this.actionPill,
    required this.buildSegmentOption,
  });

  @override
  Widget build(BuildContext context) {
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
                        metaBadge(badgeLabel, t.surface, t.accentText, t.resultBorder),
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
                                    controller: targetAgeController,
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
                          child: actionPill(
                            icon: AppIconName.copy,
                            label: 'COPY',
                            bg: t.surface,
                            fg: t.textPrimary,
                            border: t.resultBorder,
                            onTap: () => onCopyText(
                              c.compareAgeMode
                                  ? 'Age gap: ${a.gapBreakdown.years}y ${a.gapBreakdown.months}m ${a.gapBreakdown.days}d (${a.gapBreakdown.totalDays} days)'
                                  : 'Age: ${a.years}y ${a.months}m ${a.days}d (${a.totalDays} days)',
                              'Copied age breakdown',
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
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    buildSegmentOption(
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
                              const AppIcon(name: AppIconName.users, size: 14, color: Colors.grey),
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
}
